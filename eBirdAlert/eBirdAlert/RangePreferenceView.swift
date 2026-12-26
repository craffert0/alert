// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2026 Colin Rafferty <colin@rafferty.net>

import MapKit
import SwiftUI

private let kMaxRegions = 384

struct RangePreferenceView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(LocationService.self) var locationService
    @Environment(\.poiService) private var poiService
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
                                   locationService: locationService,
                                   poiService: poiService)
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
                Text(model.locationName)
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
            MapUserLocationButton()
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
                .foregroundColor(model.annotationColor)
        }
    }

    private var centerStringView: some MapContent {
        Annotation("", coordinate: model.center, anchor: .top) {
            Text(model.centerString)
                .font(.footnote)
                .foregroundColor(model.annotationColor)
        }
    }

    private var circumferenceView: some MapContent {
        MapCircle(center: model.center, radius: model.radius)
            .foregroundStyle(.clear)
            .stroke(model.annotationColor, lineWidth: 5)
    }

    @MapContentBuilder
    private var regionsView: some MapContent {
        // Simplifying the code makes it too simple for SwiftUI's layout
        // manager to realize it needs to have fancy boxes.
        if let selectedRegion = model.selectedRegion {
            if model.regions.count < kMaxRegions {
                ForEach(model.regions) { info in
                    info.mapContent(fancy: info == selectedRegion)
                }
            } else {
                selectedRegion.mapContent(fancy: true)
            }
        } else if model.regions.count < kMaxRegions {
            ForEach(model.regions) { info in
                info.mapContent(fancy: false)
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
    .environment(\.poiService, MockPointOfInterestService())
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
    .environment(\.poiService, MockPointOfInterestService(result: "Smitty's"))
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
    .environment(\.poiService, MockPointOfInterestService())
    .environment(dublin)
}
