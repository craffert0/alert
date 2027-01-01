// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2026 Colin Rafferty <colin@rafferty.net>

import CoreLocation
import MapKit

extension MKCoordinateRegion {
    var width: CLLocationDistance {
        let locE = CLLocation(latitude: center.latitude,
                              longitude: center.longitude + 0.5 * span.longitudeDelta)
        let locW = CLLocation(latitude: center.latitude,
                              longitude: center.longitude - 0.5 * span.longitudeDelta)
        return locE.distance(from: locW)
    }

    var height: CLLocationDistance {
        let locN = CLLocation(latitude: center.latitude + 0.5 * span.latitudeDelta,
                              longitude: center.longitude)
        let locS = CLLocation(latitude: center.latitude - 0.5 * span.latitudeDelta,
                              longitude: center.longitude)
        return locN.distance(from: locS)
    }
}
