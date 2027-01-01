// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2026 Colin Rafferty <colin@rafferty.net>

@testable import Schema
import Testing

struct StringAfterTest {
    @Test func simple() {
        #expect("foobarbaz".after("foo") == "barbaz")
        #expect("foobarbaz".after("bar") == "baz")
        #expect("foobarbaz".after("baz") == "")
        #expect("foobarbaz".after("bim") == nil)
    }

    @Test func more() {
        #expect("".after("foo") == nil)
        #expect("abbbbcd".after("bc") == "d")
    }
}
