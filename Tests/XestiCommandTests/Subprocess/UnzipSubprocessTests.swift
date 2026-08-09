// © 2026 John Gary Pusey (see LICENSE.md)

import Foundation
import System
import Testing
@testable import XestiCommand
import XestiTools

struct UnzipSubprocessTests {
}

// MARK: -

extension UnzipSubprocessTests {
    @Test
    func init_extractsFilesToDestinationDirectory() throws {
        let workDir = try makeTemporaryDirectory()

        defer { try? workDir.remove() }

        let sourceDir = workDir.appending("source")

        try sourceDir.createDirectory()
        try sourceDir.appending("a.txt").writeData(Data("hi".utf8))

        let zipPath = workDir.appending("archive.zip")

        try ZipSubprocess(sourcePath: FilePath("source"),
                          zipPath: zipPath,
                          currentDirectoryPath: workDir).execute()

        let destinationDir = workDir.appending("destination")

        try destinationDir.createDirectory()

        try UnzipSubprocess(zipPath: zipPath,
                            destinationPath: destinationDir).execute()

        #expect(try destinationDir.appending("source")
                                  .appending("a.txt")
                                  .readData() == Data("hi".utf8))
    }

    @Test
    func init_invalidZipPathReturnsNonZeroStatus() throws {
        let workDir = try makeTemporaryDirectory()

        defer { try? workDir.remove() }

        let subprocess = UnzipSubprocess(zipPath: workDir.appending("missing.zip"),
                                         destinationPath: workDir)

        let result = try subprocess.run()

        #expect(result.status != 0)
    }
}
