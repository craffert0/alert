// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2025 Colin Rafferty <colin@rafferty.net>

import Schema
import SwiftUI

struct EmptyResultsView: View {
    @Environment(LocationService.self) var locationService
    @Environment(\.poiService) private var poiService
    @ObservedObject var preferences = PreferencesModel.global
    @State var range: RangeType?
    @State var locationName: String?

    let name: String

    var body: some View {
        VStack {
            if let range {
                switch range {
                case let .region(info):
                    infoView(info)
                case let .radius(circle):
                    circleView(circle)
                case let .location(circle):
                    locationView(circle)
                }
            } else {
                noRegionView
            }
        }.task {
            range = try? await preferences.range(for: locationService.location,
                                                 with: FixedRegionService.global)
        }
    }

    private func infoView(_ info: eBirdRegionInfo) -> some View {
        Form {
            daysBack("in " + info.shortName)
            bigText("Consider looking back further.")
        }
    }

    private func circleView(_ circle: CircleModel) -> some View {
        Form {
            daysBack("within " + circle.radius.formatted(.eBirdFormat)
                + " "
                + circle.units.rawValue)
            bigText("Consider expanding your range in your Settings.")
        }
    }

    private func locationView(_ circle: CircleModel) -> some View {
        Form {
            daysBack("within " + circle.radius.formatted(.eBirdFormat)
                + " "
                + circle.units.rawValue
                + " of " + (locationName ?? circle.location.prettyString))
            bigText("Consider expanding your range in your Settings.")
        }
        .task {
            do {
                locationName = try await poiService.getBestName(coordinate: circle.location)
            } catch {}
        }
    }

    private var noRegionView: some View {
        VStack {
            bigText("loading...")
            ProgressView()
        }
    }

    private func bigText(_ text: String) -> some View {
        Text(text)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, alignment: .center)
            .font(.largeTitle)
    }

    private func daysBack(_ text: String) -> some View {
        let daysBack = Int(preferences.daysBack)
        let days = daysBack == 1 ? "day" : "\(daysBack) days"
        let have = daysBack == 1 ? "has" : "have"
        let sighting = daysBack == 1 ? "sighting" : "sightings"

        return bigText("In the past \(days), there \(have) been no" +
            " \(name) bird \(sighting) \(text).")
    }
}
