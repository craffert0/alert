// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2026 Colin Rafferty <colin@rafferty.net>

import CoreLocation
import MapKit
import Schema

public extension Coordinate {
    init(from location: CLLocationCoordinate2D) {
        self.init(latitude: location.latitude,
                  longitude: location.longitude)
    }

    var location: CLLocationCoordinate2D {
        CLLocationCoordinate2DMake(latitude, longitude)
    }

    var prettyString: String {
        "\(latitude.view("N", "S")), \(longitude.view("E", "W"))"
    }

    func bestName() async throws -> String? {
        try await
            MKLocalSearch(
                request: MKLocalPointsOfInterestRequest(
                    center: location,
                    radius: 40 // meters
                )
            ).start()
            .mapItems
            .compactMap(\.name)
            .first
    }
}

public extension [Coordinate] {
    var locations: [CLLocationCoordinate2D] {
        map(\.location)
    }
}

private extension CLLocationDegrees {
    func view(_ positive: String, _ negative: String) -> String {
        let v = abs(self)
        let degrees = Int(v)
        let minutes = Int(v * 60) % 60
        let seconds = Int(v * 60 * 60) % 60
        let decimal = Int(v * 60 * 60 * 10) % 10
        return String(format: "%lld°%02lld\"%02lld.%lld'%@",
                      degrees, minutes, seconds, decimal,
                      self < 0 ? negative : positive)
    }
}
