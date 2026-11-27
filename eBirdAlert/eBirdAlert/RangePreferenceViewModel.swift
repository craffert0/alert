// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2026 Colin Rafferty <colin@rafferty.net>

import MapKit
import Observation
import Schema
import SwiftUI

@Observable
@MainActor
final class RangePreferenceViewModel {
    var position: MapCameraPosition = .automatic
    private(set) var moving: Bool = false
    private(set) var regions: [eBirdRegionInfo] = []

    private var slice: RangePreferenceSlice
    private var regionService: any eBirdRegionService?
    private var poiService: PointOfInterestService?
    private var locationService: LocationService?
    private var foundLocationName: String?
    private var everPositionedByUser = false
    private var userCenter: CLLocationCoordinate2D?
    private var userRadius: Double?

    init(slice: RangePreferenceSlice) {
        slice.update(from: PreferencesModel.global)
        self.slice = slice
    }

    func finishInit(regionService: eBirdRegionService,
                    locationService: LocationService,
                    poiService: PointOfInterestService) async
    {
        self.regionService = regionService
        self.locationService = locationService
        self.poiService = poiService
        if slice.location.longitude == 0,
           slice.location.latitude == 0,
           let location = locationService.location
        {
            slice.location = location
        }
        if case .region = slice.rangeOption,
           let regionCode = slice.regionCode,
           let region = await regionService.getInfo(for: regionCode),
           let bounds = region.bounds
        {
            regions = await loadRegions(
                at: region.coordinate,
                around: .init(latitudeDelta: latitudeDelta(bounds.maxY - bounds.minY),
                              longitudeDelta: longitudeDelta(bounds.maxX - bounds.minX)),
                with: regionCode
            )
        }

        await findLocationName()
    }

    var regionCode: String? {
        get {
            slice.regionCode
        }
        set {
            slice.regionCode = newValue
            if newValue != nil {
                slice.rangeOption = .region
            } else if locationService?.location?.isNear(slice.location) ?? false {
                slice.rangeOption = .radius
            } else {
                slice.rangeOption = .location
            }
        }
    }

    var rangeOption: RangeOption {
        slice.rangeOption
    }

    var selectedRegion: eBirdRegionInfo? {
        regions.first { $0.code == slice.regionCode }
    }

    var center: CLLocationCoordinate2D {
        if let userCenter {
            userCenter
        } else if rangeOption == .radius,
                  let location = locationService?.location
        {
            location.location
        } else {
            slice.location.location
        }
    }

    var radius: Double {
        userRadius ?? slice.distUnits.asMeters(slice.distValue)
    }

    var distanceString: String {
        slice.distValue.formatted(.eBirdFormat)
            + " "
            + slice.distUnits.rawValue
    }

    var locationName: String {
        foundLocationName ?? Coordinate(from: center).prettyString
    }

    var centerString: String {
        Coordinate(from: center).latLongString
    }

    var regionInfo: eBirdRegionInfo? {
        if let regionCode = slice.regionCode {
            regions.first(where: { $0.code == regionCode })
        } else {
            nil
        }
    }

    var annotationColor: Color {
        if case .region = slice.rangeOption {
            .secondary
        } else {
            .primary
        }
    }

    func isSelectedRegion(_ info: eBirdRegionInfo) -> Bool {
        info.code == slice.regionCode // TODO: && case .region = slice.rangeOption
    }

    func updateMoving(_ updateContext: MapCameraUpdateContext) {
        if position.positionedByUser {
            everPositionedByUser = true
        }
        if everPositionedByUser {
            foundLocationName = nil
            userCenter = updateContext.region.center
            userRadius = 0.4 * updateContext.width
        }
        moving = true
    }

    func updateDone(_ updateContext: MapCameraUpdateContext) {
        if everPositionedByUser, moving {
            slice.location = .init(from: updateContext.region.center)
            slice.distValue = slice.distUnits.fromMeters(0.4 * updateContext.width)
            if case .region = slice.rangeOption {
                slice.rangeOption = .region
            } else if locationService?.location?.isNear(slice.location) ?? false {
                slice.rangeOption = .radius
            } else {
                slice.rangeOption = .location
            }
        }

        moving = false
        userCenter = nil
        userRadius = nil

        if everPositionedByUser {
            Task { @MainActor in
                await updateRegions(updateContext)
                await findLocationName()
            }
        }
    }

    private func findLocationName() async {
        foundLocationName =
            try? await poiService?.getBestName(coordinate: slice.location)
    }

    private func updateRegions(_ context: MapCameraUpdateContext) async {
        regions = await loadRegions(
            at: .init(from: context.region.center),
            around: .init(from: context.region.span),
            with: slice.regionCode
        )
    }

    @concurrent
    private func loadRegions(at location: Coordinate,
                             around span: CoordinateSpan,
                             with regionCode: String?) async -> [eBirdRegionInfo]
    {
        let regions =
            await regionService?.getRegions(at: location, around: span) ?? []
        if let code = regionCode,
           !regions.contains(where: { $0.code == code }),
           let region = await regionService?.getInfo(for: code)
        {
            return regions + [region]
        } else {
            return regions
        }
    }
}

private func latitudeDelta(_ min: Double = 0.0) -> Double {
    max(0.4, min)
}

private func longitudeDelta(_ min: Double = 0.0) -> Double {
    max(0.3, min)
}
