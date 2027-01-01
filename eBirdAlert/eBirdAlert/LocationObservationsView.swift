// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2025 Colin Rafferty <colin@rafferty.net>

import MapKit
import Schema
import SwiftUI

struct LocationObservationsView: View {
    @Environment(SwiftDataService.self) var swiftDataService
    @State var now = TimeDataSource<Date>.currentDate

    let l: LocationObservations

    init(_ l: LocationObservations) {
        self.l = l
    }

    var body: some View {
        VStack {
            LocationButton(location: l)
            List(l.observations) { e in
                let c = swiftDataService.load(obs: e)
                if let observation = c.observation(for: e.speciesCode),
                   let comments = observation.comments
                {
                    NavigationLink {
                        eBirdObservationView(e, in: c)
                    } label: {
                        Text(e.obsDt, relativeTo: now)
                        Text(comments.unicodify)
                        if observation.hasPhotos {
                            Text("📸")
                        }
                        if observation.hasVideos {
                            Text("📹")
                        }
                    }
                }
            }
        }
    }
}
