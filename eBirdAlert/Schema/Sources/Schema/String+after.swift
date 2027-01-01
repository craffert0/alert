// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2026 Colin Rafferty <colin@rafferty.net>

extension StringProtocol {
    func after(_ s: any StringProtocol) -> any StringProtocol? {
        var remaining: any StringProtocol = self
        while true {
            guard let i = remaining.firstIndex(of: s.first!) else {
                return nil
            }
            remaining = remaining.suffix(from: i)
            if remaining.starts(with: s) {
                return remaining.suffix(remaining.count - s.count)
            }
            remaining = remaining.suffix(remaining.count - 1)
        }
    }
}
