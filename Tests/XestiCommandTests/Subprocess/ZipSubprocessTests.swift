// © 2026 John Gary Pusey (see LICENSE.md)

import Foundation
import System
import Testing
@testable import XestiCommand
import XestiTools

struct ZipSubprocessTests {
}

// MARK: -

extension ZipSubprocessTests {
    @Test
    func init_compressesSourceDirectoryContents() throws {
        let workDir = try makeTemporaryDirectory()

        defer { try? workDir.remove() }

        let sourceDir = workDir.appending("source")

        try sourceDir.createDirectory()
        try sourceDir.appending("a.txt").writeData(Data("hello".utf8))

        let zipPath = workDir.appending("archive.zip")

        try ZipSubprocess(sourcePath: sourceDir,
                          zipPath: zipPath).execute()

        let size = try zipPath.attributes().size ?? 0

        #expect(zipPath.exists())
        #expect(size > 0)
    }

    @Test
    func init_resolvesRelativeSourcePathAgainstCurrentDirectoryPath() throws {
        let workDir = try makeTemporaryDirectory()

        defer { try? workDir.remove() }

        let sourceDir = workDir.appending("source")

        try sourceDir.createDirectory()
        try sourceDir.appending("a.txt").writeData(Data())

        let zipPath = workDir.appending("archive.zip")

        try ZipSubprocess(sourcePath: FilePath("source"),
                          zipPath: zipPath,
                          currentDirectoryPath: workDir).execute()

        #expect(zipPath.exists())
    }
}
