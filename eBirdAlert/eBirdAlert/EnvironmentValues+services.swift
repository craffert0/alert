// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2026 Colin Rafferty <colin@rafferty.net>

import SwiftUI

public extension EnvironmentValues {
    @Entry var poiService: PointOfInterestService = MapKitPointOfInterestService()
}
