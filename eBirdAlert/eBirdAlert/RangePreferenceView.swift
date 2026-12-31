// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2026 Colin Rafferty <colin@rafferty.net>

import MapKit
import SwiftUI

private let kMaxRegions = 384

struct RangePreferenceView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(LocationService.self) var locationService
    @State var model: RangePreferenceViewModel

    var body: some View {
        VStack {
            HStack {
                Button("Done") { dismiss() }
            }.padding()
            textView
            mapView
        }
        .task {
            await model.finishInit(regionService: FixedRegionService.global,
                                   locationService: locationService)
        }
    }

    @ViewBuilder
    private var textView: some View {
        switch model.rangeOption {
        case .region:
            if let info = model.regionInfo {
                info.nameView
            } else {
                Text("loading regions...")
            }
        case .radius:
            VStack {
                Text(model.distanceString)
                Text("around me")
            }
        case .location:
            VStack {
                Text(model.distanceString)
                Text(model.center.longLatLongString)
            }
        }
    }

    private var mapView: some View {
        Map(position: $model.position,
            interactionModes: .pan.union(.zoom),
            selection: $model.regionCode)
        {
            UserAnnotation()
            crosshairView
            if model.moving {
                centerStringView
            }
            circumferenceView

            regionsView
        }
        .mapStyle(.standard(pointsOfInterest: [])) // too expensive!
        .mapControls {
            MapScaleView()
            if model.everPositionedByUser {
                MapUserLocationButton()
            }
        }
        .onMapCameraChange(frequency: .continuous) { updateContext in
            model.updateMoving(updateContext)
        }
        .onMapCameraChange(frequency: .onEnd) { updateContext in
            model.updateDone(updateContext)
        }
    }

    private var crosshairView: some MapContent {
        Annotation("", coordinate: model.center) {
            Image(systemName: "dot.crosshair")
                .resizable()
                .scaledToFit()
                .frame(width: 25, height: 25)
                .foregroundColor(model.circleAnnotationColor)
        }
    }

    private var centerStringView: some MapContent {
        Annotation("", coordinate: model.center, anchor: .top) {
            Text(model.center.wrappedLatLongString)
                .font(.footnote)
                .foregroundColor(model.circleAnnotationColor)
        }
    }

    private var circumferenceView: some MapContent {
        MapCircle(center: model.center, radius: model.radiusMeters)
            .foregroundStyle(.clear)
            .stroke(model.circleAnnotationColor,
                    lineWidth: model.circleLineWidth)
    }

    @MapContentBuilder
    private var regionsView: some MapContent {
        // The selected region is fancy.
        let selectedRegion = model.selectedRegion
        selectedRegion?.mapContent(fancy: true)

        // And all the other regions are ugly.
        if model.regions.count < kMaxRegions {
            ForEach(model.regions) { info in
                if info != selectedRegion {
                    info.mapContent(fancy: false)
                }
            }
        }
    }
}

#Preview("nearby") {
    @Previewable @State var noLocation = LocationService()
    VStack {
        RangePreferenceView(
            model: .init(slice: .init(rangeOption: .location,
                                      distValue: 1.3,
                                      location: .init(latitude: 40.65,
                                                      longitude: -74)))
        )
    }
    .environment(noLocation)
}

#Preview("named") {
    @Previewable @State var noLocation = LocationService()
    VStack {
        RangePreferenceView(
            model: .init(slice: .init(rangeOption: .location,
                                      distValue: 1.3,
                                      location: .init(latitude: 40.65,
                                                      longitude: -74)))
        )
    }
    .environment(noLocation)
}

#Preview("null") {
    @Previewable @State var dublin: LocationService =
        FixedLocationService(latitude: 53.35, longitude: -6.26)

    VStack {
        RangePreferenceView(
            model: .init(slice: .init(rangeOption: .location,
                                      distValue: 1.3))
        )
    }
    .environment(dublin)
}
