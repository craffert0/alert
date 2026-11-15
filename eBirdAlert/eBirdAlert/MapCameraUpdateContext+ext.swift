// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2026 Colin Rafferty <colin@rafferty.net>

import MapKit
import SwiftUI

extension MapCameraUpdateContext {
    var width: Double {
        region.height == 0.0 ? region.width : min(region.width, region.height)
    }
}
