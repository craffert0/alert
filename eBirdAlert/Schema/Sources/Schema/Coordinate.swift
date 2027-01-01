// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2026 Colin Rafferty <colin@rafferty.net>

public struct Coordinate: CoordinateProtocol, Codable, Equatable {
    public let latitude: Double
    public let longitude: Double

    public init(latitude: Double, longitude: Double) {
        self.latitude = latitude
        self.longitude = longitude
    }
}

public extension Coordinate {
    init(from info: eBirdRegionInfo) {
        self.init(latitude: info.latitude,
                  longitude: info.longitude)
    }
}
