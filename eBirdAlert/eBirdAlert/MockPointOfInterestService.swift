// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2026 Colin Rafferty <colin@rafferty.net>

import Schema

nonisolated struct MockPointOfInterestService: PointOfInterestService {
    var result: String?
    var error: Error?

    func getBestName(coordinate _: Coordinate) async throws -> String? {
        if let error {
            throw error
        }
        return result
    }
}
