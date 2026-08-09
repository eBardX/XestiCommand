// © 2026 John Gary Pusey (see LICENSE.md)

import Foundation
import System
import Testing
@testable import XestiCommand
import XestiTools

struct BashScriptSubprocessTests {
}

// MARK: -

extension BashScriptSubprocessTests {
    @Test
    func init_passesArgumentsToScript() throws {
        let dir = try makeTemporaryDirectory()

        defer { try? dir.remove() }

        let script = try makeExecutableFile(in: dir,
                                            contents: "#!/bin/bash\nprintf '%s\\n' \"$@\"\n")

        withKnownIssue("Subprocess.run() races waitUntilExit() against its readabilityHandler-based pipe capture, and can lose the last chunk of output when the child exits quickly.",
                       isIntermittent: true) {
            let result = try BashScriptSubprocess(scriptPath: script,
                                                  arguments: ["one", "two"]).run()

            #expect(String(decoding: result.output, as: UTF8.self) == "one\ntwo\n")
        }
    }

    @Test
    func init_quotesArgumentsContainingSpecialCharacters() throws {
        let dir = try makeTemporaryDirectory()

        defer { try? dir.remove() }

        let script = try makeExecutableFile(in: dir,
                                            contents: "#!/bin/bash\nprintf '%s\\n' \"$@\"\n")

        withKnownIssue("Subprocess.run() races waitUntilExit() against its readabilityHandler-based pipe capture, and can lose the last chunk of output when the child exits quickly.",
                       isIntermittent: true) {
            let result = try BashScriptSubprocess(scriptPath: script,
                                                  arguments: ["it's a test", "two words"]).run()

            #expect(String(decoding: result.output, as: UTF8.self) == "it's a test\ntwo words\n")
        }
    }

    @Test
    func init_runsScriptWithNoArguments() throws {
        let dir = try makeTemporaryDirectory()

        defer { try? dir.remove() }

        let script = try makeExecutableFile(in: dir,
                                            contents: "#!/bin/bash\necho hello\n")

        withKnownIssue("Subprocess.run() races waitUntilExit() against its readabilityHandler-based pipe capture, and can lose the last chunk of output when the child exits quickly.",
                       isIntermittent: true) {
            let result = try BashScriptSubprocess(scriptPath: script).run()

            #expect(String(decoding: result.output, as: UTF8.self) == "hello\n")
        }
    }
}
