// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2025 Colin Rafferty <colin@rafferty.net>

import MapKit
import Schema
import SwiftUI

extension eBirdRegionInfo {
    var marker: some MapContent {
        Marker(regionalName, coordinate: coordinate.location).tag(code)
    }

    var coordinate: Coordinate {
        Coordinate(latitude: latitude, longitude: longitude)
    }

    @MapContentBuilder
    func mapContent(fancy: Bool = true) -> some MapContent {
        marker
        bounds?.box(fancy: fancy)
    }
}

extension eBirdRegionInfo.Bounds {
    func box(fancy: Bool) -> some MapContent {
        MapPolyline(coordinates: diamond.locations)
            .stroke(fancy ? .primary : .secondary,
                    lineWidth: fancy ? 5 : 2)
    }

    var diamond: [Coordinate] {
        let dX = maxX - minX
        let lX = minX + dX / 4
        let rX = minX + 3 * dX / 4
        let dY = maxY - minY
        let lY = minY + dY / 4
        let hY = minY + 3 * dY / 4
        return [
            Coordinate(latitude: maxY, longitude: lX),
            Coordinate(latitude: maxY, longitude: rX),
            Coordinate(latitude: hY, longitude: maxX),
            Coordinate(latitude: lY, longitude: maxX),
            Coordinate(latitude: minY, longitude: rX),
            Coordinate(latitude: minY, longitude: lX),
            Coordinate(latitude: lY, longitude: minX),
            Coordinate(latitude: hY, longitude: minX),
            Coordinate(latitude: maxY, longitude: lX),
        ]
    }
}
