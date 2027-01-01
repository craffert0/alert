// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2026 Colin Rafferty <colin@rafferty.net>

@testable import Schema
import Testing

extension String: Matchable {
    public var matchText: String { self }
}

extension Matchable {
    func matches(_ string: String) -> Bool {
        matches(tokens: string.split(separator: " "))
    }
}

struct MatchableTest {
    @Test func basic() {
        #expect("foobar".matches("foo"))
        #expect("foobar".matches("bar"))
        #expect("foobarbaz".matches("foo baz"))
        #expect("foobarbaz".matches("foo bar baz"))
    }

    @Test func mismatch() {
        #expect(false == "foobar".matches("bar foo"))
    }
}
