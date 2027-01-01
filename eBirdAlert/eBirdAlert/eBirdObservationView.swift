// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2025 Colin Rafferty <colin@rafferty.net>

import Schema
import SwiftUI

struct eBirdObservationView: View {
    let e: eBirdObservationProtocol
    let checklist: Checklist
    @State private var showChecklist: Bool = false
    @State private var showSpecies: Bool = false
    @State private var showVideos: Bool = false
    @State private var showPhotos: Bool = false

    init(_ e: eBirdObservationProtocol,
         in checklist: Checklist)
    {
        self.e = e
        self.checklist = checklist
    }

    var obs: eBirdChecklist.Obs? {
        checklist.observation(for: e.speciesCode)
    }

    var body: some View {
        VStack {
            userView
            LocationButton(location: e)
            speciesView
            if obs?.hasVideos ?? false {
                videosView
            }
            if obs?.hasPhotos ?? false {
                photosView
            }
            if case let .value(actual) = checklist.status {
                listView(actual)
            } else {
                topCommentsView
            }
        }
        .navigationTitle(checklist.formattedDates)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private var topCommentsView: some View {
        if let comments = obs?.comments {
            Text(eBird: comments.unicodify)
                .textSelection(.enabled)
                .padding(.horizontal)
        }
    }

    private var userView: some View {
        Button(checklist.userDisplayName ?? "Checklist") {
            showChecklist = true
        }.sheet(isPresented: $showChecklist) {
            SafariView(site: .checklist(checklist.id))
        }
    }

    private var speciesView: some View {
        Button("\(e.howMany ?? 1) \(e.comName)") {
            showSpecies = true
        }.sheet(isPresented: $showSpecies) {
            SafariView(site: .ebird(e.speciesCode))
        }
    }

    private var photosView: some View {
        Button("📸 photos 📸") {
            showPhotos = true
        }.sheet(isPresented: $showPhotos) {
            SafariView(site: .photos(checklist.id,
                                     species: e.speciesCode))
        }
    }

    private var videosView: some View {
        Button("📹 videos 📹") {
            showVideos = true
        }.sheet(isPresented: $showVideos) {
            SafariView(site: .videos(checklist.id,
                                     species: e.speciesCode))
        }
    }

    private func listView(_ actual: eBirdChecklist) -> some View {
        List {
            topCommentsView
            HStack {
                Image(systemName: "globe.americas")
                Text("Checklist")
                Image(systemName: "globe.europe.africa")
            }.frame(maxWidth: .infinity, alignment: .center)

            if let comments = actual.comments {
                Text(eBird: comments.unicodify)
                    .textSelection(.enabled)
                    .padding(.horizontal)
            }
            ForEach(
                actual.obs.compactMap {
                    $0.speciesCode != e.speciesCode ? $0 : nil
                }
            ) {
                ObsView(obs: $0)
            }
        }
        .refreshable {
            await checklist.refresh(timeZone: e.timeZone)
        }
    }

    struct ObsView: View {
        @State var obs: eBirdChecklist.Obs
        @State var showSpecies: Bool = false

        var body: some View {
            VStack {
                Button("\(obs.howManyStr ?? "1") \(obs.printableName)") {
                    showSpecies = true
                }.sheet(isPresented: $showSpecies) {
                    SafariView(site: .ebird(obs.speciesCode))
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, alignment: .center)
                if let c = obs.comments {
                    Text(eBird: c.unicodify)
                        .textSelection(.enabled)
                        .padding([.horizontal])
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        eBirdObservationView(
            eBirdObservation(fake: "maghum1"),
            in: Checklist(for: "fake",
                          date: Date.now,
                          status: .value(checklist: .fake))
        )
    }
}
