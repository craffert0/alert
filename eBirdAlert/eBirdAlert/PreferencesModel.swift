// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2025 Colin Rafferty <colin@rafferty.net>

import Combine
import Schema
import SwiftUI
import URLNetwork

class PreferencesModel: ObservableObject {
    static let global = PreferencesModel()

    @AppStorage("settings.daysBack") var daysBack: Int = 2
    @AppStorage("settings.rangeOption") var rangeOption: RangeOption = .radius
    @AppStorage("settings.distValue") var distValue: Double = 3
    @AppStorage("settings.distUnits") var distUnits: DistanceUnits = .miles
    @AppStorage("settings.regionCode") var regionCode: String?

    @Published var locationPreference: LocationPreference = .init()
    var location: Coordinate {
        get {
            .init(latitude: locationPreference.latitude,
                  longitude: locationPreference.longitude)
        }
        set {
            locationPreference.latitude = newValue.latitude
            locationPreference.longitude = newValue.longitude
        }
    }

    @AppStorage("settings.mapType") var mapType: MapOption = .apple
    @AppStorage("settings.mapDirectionsType")
    var directionsType: MapDirectionsOption = .none
    @AppStorage("settings.notifyNotable") var notifyNotable: Bool = false
    @AppStorage("settings.userToken") var userToken: String?
    @AppStorage("settings.notable.sort")
    var notableSort: ObservationSortOption = .byTime
    @AppStorage("settings.locals.sort")
    var localsSort: ObservationSortOption = .byTaxon
    @Published var debugMode: Bool = false
    var deviceToken: Data?

    class LocationPreference: ObservableObject {
        @AppStorage("settings.location.latitude") var latitude: Double = Coordinate.null.latitude
        @AppStorage("settings.location.longitude") var longitude: Double = Coordinate.null.longitude
    }
}

extension PreferencesModel {
    func range(for location: Coordinate?,
               with service: eBirdRegionService) async throws -> RangeType
    {
        try await lookupOption.range(for: location, with: service)
    }

    var notificationType: NotificationType {
        if !notifyNotable {
            .none
        } else if let userToken,
                  userToken != "",
                  let deviceToken
        {
            .server(userToken, deviceToken)
        } else {
            .local
        }
    }
}

extension PreferencesModel {
    var lookupOption: LookupOption {
        get {
            .init(range: rangeValue, daysBack: daysBack)
        }
        set {
            rangeValue = newValue.range
            daysBack = newValue.daysBack
        }
    }

    private var rangeValue: LookupOption.RangeValue {
        get {
            switch rangeOption {
            case .radius: .radius(distValue, distUnits)
            case .region: .region(regionCode)
            case .location: .location(location, distValue, distUnits)
            }
        }
        set {
            switch newValue {
            case let .radius(distance, units):
                rangeOption = .radius
                distValue = distance
                distUnits = units
            case let .region(code):
                rangeOption = .region
                regionCode = code
            case let .location(center, distance, units):
                rangeOption = .location
                location = center
                distValue = distance
                distUnits = units
            }
        }
    }

    func mapURL(lat: Double,
                lng: Double,
                locName: String? = nil)
        -> String
    {
        let latlng = "\(lat),\(lng)"

        return switch mapType {
        case .apple:
            if let key = directionsType.appleDirectionsKey {
                "https://maps.apple.com/directions?destination=\(latlng)&mode=\(key)"
            } else if let name = locName?.encoded, !name.isEmpty {
                "https://maps.apple.com/place?coordinate=\(latlng)&name=\(name)"
            } else {
                "https://maps.apple.com/place?coordinate=\(latlng)"
            }
        case .google:
            // https://developers.google.com/maps/documentation/urls/ios-urlscheme
            if let key = directionsType.googleDirectionsKey {
                "comgooglemaps://?daddr=\(latlng)&directionsmode=\(key)"
            } else {
                "https://www.google.com/maps/place/\(latlng)/@\(latlng),17z"
            }
        }
    }
}
