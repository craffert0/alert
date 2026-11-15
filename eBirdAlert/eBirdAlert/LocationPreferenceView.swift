// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2026 Colin Rafferty <colin@rafferty.net>

import MapKit
import Schema
import SwiftUI

struct LocationPreferenceView: View {
    @Environment(LocationService.self) var locationService
    @Environment(\.poiService) private var poiService
    @State var model: LocationPreferencesModel

    var body: some View {
        VStack {
            textView
            mapView
        }
        .task {
            await model.fixup(locationService: locationService,
                              poiService: poiService)
        }
    }

    @ViewBuilder
    private var textView: some View {
        Text(model.distanceString)
        Text(model.locationName)
    }

    private var mapView: some View {
        Map(position: $model.position) {
            UserAnnotation()
            Annotation("", coordinate: model.center) {
                Image(systemName: "dot.crosshair")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 25, height: 25)
                    .foregroundColor(model.annotationColor)
            }
            if model.moving {
                Annotation("", coordinate: model.center, anchor: .top) {
                    Text(model.centerString)
                        .font(.footnote)
                        .foregroundColor(model.annotationColor)
                }
            }
            MapCircle(center: model.center, radius: model.radius)
                .foregroundStyle(.clear)
                .stroke(model.annotationColor, lineWidth: 5)
        }
        .mapControls {
            MapScaleView()
            MapUserLocationButton()
        }
        .onMapCameraChange(frequency: .continuous) { updateContext in
            model.updateMoving(updateContext)
        }
        .onMapCameraChange(frequency: .onEnd) { updateContext in
            model.updateDone(updateContext)
        }
    }
}

#Preview("nearby") {
    @Previewable @State var noLocation = LocationService()
    VStack {
        LocationPreferenceView(
            model: .init(slice: .init(rangeOption: .location,
                                      distValue: 1.3,
                                      location: .init(latitude: 40.65,
                                                      longitude: -74)))
        )
    }
    .environment(\.poiService, MockPointOfInterestService())
    .environment(noLocation)
}

#Preview("named") {
    @Previewable @State var noLocation = LocationService()
    VStack {
        LocationPreferenceView(
            model: .init(slice: .init(rangeOption: .location,
                                      distValue: 1.3,
                                      location: .init(latitude: 40.65,
                                                      longitude: -74)))
        )
    }
    .environment(\.poiService, MockPointOfInterestService(result: "Smitty's"))
    .environment(noLocation)
}

#Preview("null") {
    @Previewable @State var dublin: LocationService =
        FixedLocationService(latitude: 53.35, longitude: -6.26)

    VStack {
        LocationPreferenceView(
            model: .init(slice: .init(rangeOption: .location,
                                      distValue: 1.3))
        )
    }
    .environment(\.poiService, MockPointOfInterestService())
    .environment(dublin)
}
