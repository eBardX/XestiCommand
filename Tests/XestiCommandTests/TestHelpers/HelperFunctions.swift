// © 2026 John Gary Pusey (see LICENSE.md)

import Foundation
import System
import XestiTools

func makeExecutableFile(in directory: FilePath,
                        named name: String = "script.sh",
                        contents: String) throws -> FilePath {
    let path = directory.appending(name)

    try path.writeData(Data(contents.utf8))

    var attrs = try path.attributes()

    attrs.posixPermissions = 0o755

    try path.setAttributes(attrs)

    return path
}

func makeTemporaryDirectory() throws -> FilePath {
    let path = FilePath.uniqueTemporaryDirectory

    try path.createDirectory()

    return path
}
