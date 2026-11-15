// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2026 Colin Rafferty <colin@rafferty.net>

import MapKit
import Observation
import Schema
import SwiftUI

@Observable
@MainActor
final class LocationPreferencesModel {
    var position: MapCameraPosition = .automatic
    var moving: Bool = false

    private var poiService: PointOfInterestService?
    private var slice: RangePreferenceSlice
    private var foundLocationName: String?
    private var everPositionedByUser = false
    private var userCenter: CLLocationCoordinate2D?
    private var userRadius: Double?

    init(slice: RangePreferenceSlice) {
        self.slice = slice
    }

    var center: CLLocationCoordinate2D {
        userCenter ?? slice.location.location
    }

    var radius: Double {
        userRadius ?? 1000 * slice.distUnits.asKilometers(slice.distValue)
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

    var annotationColor: Color {
        moving ? .secondary : .primary
    }

    func fixup(locationService: LocationService,
               poiService: PointOfInterestService) async
    {
        self.poiService = poiService
        if slice.location.longitude == 0,
           slice.location.latitude == 0,
           let location = locationService.location
        {
            slice.location = location
        }
        await findLocationName()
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
            Task { @MainActor in
                await findLocationName()
            }
        }
        moving = false
        userCenter = nil
        userRadius = nil
    }

    private func findLocationName() async {
        do {
            foundLocationName = try await poiService?.getBestName(coordinate: slice.location)
        } catch {}
    }
}
