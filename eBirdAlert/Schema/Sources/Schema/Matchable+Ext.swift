// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2026 Colin Rafferty <colin@rafferty.net>

extension Matchable {
    func matches(tokens: [any StringProtocol]) -> Bool {
        var remaining: any StringProtocol = matchText.lowercased()
        for token in tokens {
            guard let after = remaining.after(token) else { return false }
            remaining = after
        }
        return true
    }
}
