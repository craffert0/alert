// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2026 Colin Rafferty <colin@rafferty.net>

import Schema
import SwiftUI

struct LocationView: View {
    @Environment(LocationService.self) var locationService
    @ObservedObject var preferences = PreferencesModel.global
    @State var showRange: Bool = false
    @State var range: RangeType? = nil
    @State var slice = RangePreferenceSlice(from: PreferencesModel.global)
    private let service: eBirdRegionService = FixedRegionService.global

    var body: some View {
        Button {
            showRange = true
        } label: {
            if let range {
                range.view
            } else {
                Text("Select a county.")
            }
        }
        .task {
            await reloadRange()
        }
        .onChange(of: preferences.lookupOption) {
            Task { @MainActor in
                await reloadRange()
            }
        }
        .sheet(isPresented: $showRange) {
            slice.replace(into: PreferencesModel.global)
        } content: {
            RangePreferenceView(model: .init(slice: slice))
        }
    }

    private func reloadRange() async {
        range = try? await preferences.range(for: locationService.location,
                                             with: service)
    }
}

private extension RangeType {
    @ViewBuilder
    var view: some View {
        switch self {
        case let .region(regionInfo):
            regionInfo.nameView
        case let .radius(circle):
            Text(circle.radiusString + " of me")
        case let .location(circle):
            Text(circle.radiusString + " of " + circle.location.shortLatLongString)
        }
    }
}

private extension CircleModel {
    var radiusString: String {
        radius.formatted(.eBirdFormat) + " " + units.rawValue
    }
}

#Preview {
    let locationService: LocationService =
        FixedLocationService(latitude: 41, longitude: -74)
    VStack {
        LocationView()
    }.environment(locationService)
}

#Preview("ranges") {
    let model = CircleModel(location: .init(latitude: 40.67123,
                                            longitude: -73.97123),
                            radius: 2.36,
                            units: .miles)
    VStack {
        RangeType.region(.kings).view
        RangeType.radius(model).view
        RangeType.location(model).view
    }
}
