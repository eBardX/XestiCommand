// © 2026 John Gary Pusey (see LICENSE.md)

import ArgumentParser
import Testing
@testable import XestiCommand
import XestiTools

struct ExtendedErrorTests {
}

// MARK: -

extension ExtendedErrorTests {
    @Test
    func exitCode_default() {
        let error = MockExtendedError(message: "oops")

        #expect(error.exitCode == .failure)
    }

    @Test
    func hintsPrefix_default() {
        let error = MockExtendedError(message: "oops")

        #expect(error.hintsPrefix == "     - ")
    }

    @Test
    func hints_defaultFromCauses() {
        let inner = MockExtendedError(message: "root cause")
        let outer = MockExtendedError(cause: inner,
                                      message: "oops")

        #expect(outer.hints == ["root cause"])
    }

    @Test
    func hints_nestedCauses() {
        let innermost = MockExtendedError(message: "deepest")
        let inner = MockExtendedError(cause: innermost,
                                      message: "middle")
        let outer = MockExtendedError(cause: inner,
                                      message: "oops")

        #expect(outer.hints == ["middle", "deepest"])
    }

    @Test
    func hints_noCause() {
        let error = MockExtendedError(message: "oops")

        #expect(error.hints.isEmpty)
    }

    @Test
    func messagePrefix_default() {
        let error = MockExtendedError(message: "oops")

        #expect(error.messagePrefix == "Error: ")
    }
}
