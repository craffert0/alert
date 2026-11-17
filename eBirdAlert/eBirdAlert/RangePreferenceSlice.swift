// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2026 Colin Rafferty <colin@rafferty.net>

import Observation
import Schema

@Observable
class RangePreferenceSlice {
    var rangeOption: RangeOption
    var distValue: Double
    var distUnits: DistanceUnits
    var regionCode: String?
    var location: Coordinate

    init(from model: PreferencesModel) {
        rangeOption = model.rangeOption
        distValue = model.distValue
        distUnits = model.distUnits
        regionCode = model.regionCode
        location = model.location
    }

    func update(from model: PreferencesModel) {
        rangeOption = model.rangeOption
        distValue = model.distValue
        distUnits = model.distUnits
        regionCode = model.regionCode
        location = model.location
    }
}

extension RangePreferenceSlice {
    func replace(into model: PreferencesModel) {
        model.rangeOption = rangeOption
        model.distValue = distValue
        model.distUnits = distUnits
        model.regionCode = regionCode
        model.location = location
    }
}

extension RangePreferenceSlice {
    // periphery:ignore - used in #Preview
    convenience init(rangeOption: RangeOption = .radius,
                     distValue: Double = 0.0,
                     distUnits: DistanceUnits = .miles,
                     regionCode: String? = nil,
                     location: Coordinate = .init(latitude: 0, longitude: 0))
    {
        self.init(from: PreferencesModel.global)
        self.rangeOption = rangeOption
        self.distValue = distValue
        self.distUnits = distUnits
        self.regionCode = regionCode
        self.location = location
    }
}
