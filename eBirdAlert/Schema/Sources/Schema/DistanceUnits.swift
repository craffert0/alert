// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2025 Colin Rafferty <colin@rafferty.net>

public enum DistanceUnits: String {
    case miles
    case kilometers

    public func asMiles(_ value: Double) -> Double {
        switch self {
        case .miles: value
        case .kilometers: value / 1.61
        }
    }

    public func asKilometers(_ value: Double) -> Double {
        switch self {
        case .miles: value * .km_per_mile
        case .kilometers: value
        }
    }

    public func fromKilometers(_ value: Double) -> Double {
        switch self {
        case .miles: value / .km_per_mile
        case .kilometers: value
        }
    }
}

private extension Double {
    static let km_per_mile = 1.609344
}

extension DistanceUnits: Codable, Sendable {}

extension DistanceUnits: CaseIterable, Identifiable {
    public var id: Self {
        self
    }
}
