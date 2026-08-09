// © 2026 John Gary Pusey (see LICENSE.md)

import XestiCommand
import XestiTools

struct MockExtendedError: ExtendedError {
    var message: String
    var cause: (any EnhancedError)?
}
