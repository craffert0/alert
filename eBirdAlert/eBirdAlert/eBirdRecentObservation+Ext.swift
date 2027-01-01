// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2025 Colin Rafferty <colin@rafferty.net>

import Schema

extension eBirdRecentObservation: @retroactive Identifiable {
    public var id: String {
        "\(speciesCode).\(locId)"
    }
}

extension eBirdRecentObservation: @retroactive Equatable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.id == rhs.id
    }
}

extension eBirdRecentObservation: @retroactive ObservationSortable {
    var taxon: Taxon? {
        Taxonomy.global.find(for: speciesCode)
    }

    public var taxonOrder: Double {
        taxon?.taxonOrder ?? 9_999_999
    }

    public var family: eBirdFamily {
        taxon?.familyCode ?? .unknown
    }
}

extension eBirdRecentObservation: @retroactive Matchable {
    public var matchText: String {
        comName
    }
}

extension eBirdRecentObservation: ChecklistDataServiceObservation {}

extension eBirdRecentObservation: eBirdObservationProtocol {
    var hotspotId: String? {
        locationPrivate ? nil : locId
    }
}

extension eBirdRecentObservation: MergedContentProtocol {}
