// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2026 Colin Rafferty <colin@rafferty.net>

import Schema

public nonisolated protocol PointOfInterestService: Sendable {
    func getBestName(coordinate: Coordinate) async throws -> String?
}
