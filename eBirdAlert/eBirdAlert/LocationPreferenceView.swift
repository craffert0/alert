// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2026 Colin Rafferty <colin@rafferty.net>

import MapKit
import SwiftUI

struct LocationPreferenceView: View {
    @Environment(\.poiService) private var poiService
    @State var slice: RangePreferenceSlice
    @State private var locationName: String? = nil

    var body: some View {
        VStack {
            textView
            mapView
        }
    }

    @ViewBuilder
    private var textView: some View {
        Text(slice.distValue.formatted(.eBirdFormat)
            + " "
            + slice.distUnits.rawValue)
        Text(locationName ?? slice.location.prettyString)
            .task {
                do {
                    locationName = try await poiService.getBestName(coordinate: slice.location)
                } catch {}
            }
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
}

#Preview("nearby") {
    VStack {
        LocationPreferenceView(slice: .init(rangeOption: .location,
                                            distValue: 1.3,
                                            location: .init(latitude: 40.67,
                                                            longitude: -73.97)))
    }
    .environment(\.poiService, MockPointOfInterestService())
}

#Preview("named") {
    VStack {
        LocationPreferenceView(
            slice: .init(rangeOption: .location,
                         distValue: 1.3,
                         location: .init(latitude: 40.67,
                                         longitude: -73.97))
        )
    }
    .environment(\.poiService, MockPointOfInterestService(result: "Smitty's"))
}

#Preview("null") {
    VStack {
        LocationPreferenceView(slice: .init(rangeOption: .location,
                                            distValue: 1.3))
    }
    .environment(\.poiService, MockPointOfInterestService())
}
