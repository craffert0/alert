// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2026 Colin Rafferty <colin@rafferty.net>

import CoreLocation
import Schema

extension CoordinateProtocol {
    var wrappedLatLongString: String {
        "\(latitude.view("N", "S"))\n\(longitude.view("E", "W"))"
    }

    var longLatLongString: String {
        "\(latitude.view("N", "S")), \(longitude.view("E", "W"))"
    }

    var shortLatLongString: String {
        "\(latitude.shortView("N", "S")),\(longitude.shortView("E", "W"))"
    }
}

extension CLLocationCoordinate2D: @retroactive CoordinateProtocol {}

extension CLLocation: @retroactive CoordinateProtocol {
    public var latitude: Double {
        coordinate.latitude
    }

    public var longitude: Double {
        coordinate.longitude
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

    func shortView(_ positive: String, _ negative: String) -> String {
        let v = abs(self)
        let degrees = Int(v)
        let minutes = Int(v * 60) % 60
        let decimal = Int(v * 60 * 10) % 10
        return String(format: "%lld°%02lld.%lld\"%@",
                      degrees, minutes, decimal,
                      self < 0 ? negative : positive)
    }
}
