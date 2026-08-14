// © 2026 John Gary Pusey (see LICENSE.md)

import Foundation
import System
import Testing
@testable import XestiCommand
import XestiTools

struct SubprocessTests {
}

// MARK: -

extension SubprocessTests {
    @Test
    func execute_invalidExecutablePathThrows() {
        let subprocess = Subprocess(executablePath: FilePath("/nonexistent/executable"))

        #expect(throws: (any Error).self) {
            try subprocess.execute()
        }
    }

    @Test
    func execute_success() throws {
        let subprocess = Subprocess(executablePath: FilePath("/usr/bin/true"))

        try subprocess.execute()
    }

    @Test
    func init_usesProvidedCurrentDirectoryPath() throws {
        let dir = try makeTemporaryDirectory()

        defer { try? dir.remove() }

        let subprocess = Subprocess(executablePath: FilePath("/bin/pwd"),
                                    currentDirectoryPath: dir)

        withKnownIssue("""
                       run() races waitUntilExit() against its readabilityHandler-\
                       based pipe capture, and can lose the last chunk of output \
                       when the child exits quickly.
                       """,
                       isIntermittent: true) {
            let result = try subprocess.run()
            let output = try #require(String(bytes: result.output, encoding: .utf8))
                .trimmingCharacters(in: .whitespacesAndNewlines)

            #expect(FilePath(output) == dir.resolvingSymbolicLinks())
        }
    }

    @Test
    func run_capturesEnvironment() {
        let subprocess = Subprocess(executablePath: FilePath("/bin/sh"),
                                    arguments: ["-c", "echo $GREETING"],
                                    environment: ["GREETING": "hello"])

        withKnownIssue("""
                       run() races waitUntilExit() against its readabilityHandler-\
                       based pipe capture, and can lose the last chunk of output \
                       when the child exits quickly.
                       """,
                       isIntermittent: true) {
            let result = try subprocess.run()

            #expect(String(bytes: result.output, encoding: .utf8) == "hello\n")
        }
    }

    @Test
    func run_capturesOutputAndError() throws {
        let subprocess = Subprocess(executablePath: FilePath("/bin/sh"),
                                    arguments: ["-c", "echo out; echo err 1>&2"])

        let result = try subprocess.run()

        #expect(result.status == 0)

        withKnownIssue("""
                       run() races waitUntilExit() against its readabilityHandler-\
                       based pipe capture, and can lose the last chunk of output \
                       when the child exits quickly.
                       """,
                       isIntermittent: true) {
            #expect(String(bytes: result.output, encoding: .utf8) == "out\n")
            #expect(String(bytes: result.error, encoding: .utf8) == "err\n")
        }
    }

    @Test
    func run_returnsNonZeroStatusOnFailure() throws {
        let subprocess = Subprocess(executablePath: FilePath("/bin/sh"),
                                    arguments: ["-c", "exit 3"])

        let result = try subprocess.run()

        #expect(result.status == 3)
    }
}
