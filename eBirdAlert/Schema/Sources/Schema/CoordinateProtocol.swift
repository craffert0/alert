// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2026 Colin Rafferty <colin@rafferty.net>

public protocol CoordinateProtocol: Sendable {
    var latitude: Double { get }
    var longitude: Double { get }
}

public extension CoordinateProtocol {
    /** return square of the distance from c to self */
    func distance2(_ c: Coordinate) -> Double {
        let dx = c.longitude - longitude
        let dy = c.latitude - latitude
        return dx * dx + dy * dy
    }
}
