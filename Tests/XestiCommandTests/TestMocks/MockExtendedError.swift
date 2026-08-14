// © 2026 John Gary Pusey (see LICENSE.md)

import XestiCommand
import XestiTools

struct MockExtendedError: ExtendedError {
    var cause: (any EnhancedError)?
    var message: String
}
