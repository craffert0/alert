// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2026 Colin Rafferty <colin@rafferty.net>

import MapKit
import Schema

public nonisolated struct MapKitPointOfInterestService: PointOfInterestService {
    @concurrent
    public func getBestName(coordinate: Coordinate) async throws -> String? {
        try await
            MKLocalSearch(
                request: MKLocalPointsOfInterestRequest(
                    center: coordinate.location,
                    radius: 40 // meters
                )
            ).start()
            .mapItems
            .compactMap(\.name)
            .first
    }
}
