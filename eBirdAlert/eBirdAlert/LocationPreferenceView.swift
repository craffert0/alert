// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2026 Colin Rafferty <colin@rafferty.net>

import MapKit
import Schema
import SwiftUI

struct LocationPreferenceView: View {
    @Environment(LocationService.self) var locationService
    @Environment(\.poiService) private var poiService
    @State var slice: RangePreferenceSlice
    @State private var position: MapCameraPosition = .automatic
    @State private var locationName: String? = nil
    @State private var everPositionedByUser = false
    @State private var moving: Bool = false
    @State private var userCenter: CLLocationCoordinate2D?
    @State private var userRadius: Double?

    private var center: CLLocationCoordinate2D {
        userCenter ?? slice.location.location
    }

    private var radius: Double {
        userRadius ?? 1000 * slice.distUnits.asKilometers(slice.distValue)
    }

    var body: some View {
        VStack {
            textView
            mapView
        }
        .task {
            await fixupProperties()
        }
    }

    @ViewBuilder
    private var textView: some View {
        Text(slice.distValue.formatted(.eBirdFormat)
            + " "
            + slice.distUnits.rawValue)
        Text(locationName ?? slice.location.prettyString)
    }

    private var mapView: some View {
        Map(position: $position) {
            Annotation("", coordinate: center) {
                Image(systemName: "dot.crosshair")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 25, height: 25)
                    .foregroundColor(annotationColor)
            }
            MapCircle(center: center, radius: radius)
                .foregroundStyle(.clear)
                .stroke(annotationColor, lineWidth: 5)
        }
        .mapControls {
            MapScaleView()
            MapUserLocationButton()
        }
        .onMapCameraChange(frequency: .continuous) { updateContext in
            updateMoving(updateContext)
        }
        .onMapCameraChange(frequency: .onEnd) { updateContext in
            updateDone(updateContext)
        }
    }

    private func updateMoving(_ updateContext: MapCameraUpdateContext) {
        if position.positionedByUser {
            everPositionedByUser = true
        }
        if everPositionedByUser {
            locationName = nil
            userCenter = updateContext.region.center
            userRadius = 0.4 * width(updateContext: updateContext)
        }
        moving = true
    }

    private func updateDone(_ updateContext: MapCameraUpdateContext) {
        if everPositionedByUser, moving {
            slice.location = .init(from: updateContext.region.center)
            slice.distValue = slice.distUnits.fromKilometers(0.4 * width(updateContext: updateContext) / 1000)
            Task { @MainActor in
                do {
                    locationName = try await poiService.getBestName(coordinate: slice.location)
                } catch {}
            }
        }
        moving = false
        userCenter = nil
        userRadius = nil
    }

    private var annotationColor: Color {
        moving ? .secondary : .primary
    }

    private func fixupProperties() async {
        if slice.location.longitude == 0,
           slice.location.latitude == 0,
           let location = locationService.location
        {
            slice.location = location
        }

        do {
            locationName = try await poiService.getBestName(coordinate: slice.location)
        } catch {}
    }
}

private func width(updateContext: MapCameraUpdateContext) -> Double {
    let width = updateContext.region.width
    let height = updateContext.region.height
    return height == 0.0 ? width : min(width, height)
}

#Preview("nearby") {
    @Previewable @State var noLocation = LocationService()
    VStack {
        LocationPreferenceView(slice: .init(rangeOption: .location,
                                            distValue: 1.3,
                                            location: .init(latitude: 40.65,
                                                            longitude: -74)))
    }
    .environment(\.poiService, MockPointOfInterestService())
    .environment(noLocation)
}

#Preview("named") {
    @Previewable @State var noLocation = LocationService()
    VStack {
        LocationPreferenceView(
            slice: .init(rangeOption: .location,
                         distValue: 1.3,
                         location: .init(latitude: 40.65,
                                         longitude: -74))
        )
    }
    .environment(\.poiService, MockPointOfInterestService(result: "Smitty's"))
    .environment(noLocation)
}

#Preview("null") {
    @Previewable @State var dublin: LocationService =
        FixedLocationService(latitude: 53.35, longitude: -6.26)

    VStack {
        LocationPreferenceView(slice: .init(rangeOption: .location,
                                            distValue: 1.3))
    }
    .environment(\.poiService, MockPointOfInterestService())
    .environment(dublin)
}
