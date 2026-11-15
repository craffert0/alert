// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2026 Colin Rafferty <colin@rafferty.net>

import MapKit
import Schema
import SwiftUI

struct LocationPreferenceView: View {
    @Environment(LocationService.self) var locationService
    @Environment(\.poiService) private var poiService
    @State var slice: RangePreferenceSlice
    @State private var locationName: String? = nil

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
        Map {
            Annotation("", coordinate: slice.location.location) {
                Image(systemName: "dot.crosshair")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 25, height: 25)
                    .foregroundColor(annotationColor)
            }
            MapCircle(center: slice.location.location,
                      radius: 1000 * slice.distUnits.asKilometers(slice.distValue))
                .foregroundStyle(.clear)
                .stroke(annotationColor, lineWidth: 5)
        }
    }

    private var annotationColor: Color {
        // moving ? .secondary : .primary
        .primary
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
