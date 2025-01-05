// The Swift Programming Language
// https://docs.swift.org/swift-book

import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftDiagnostics

@main
struct MacroExamplePlugin: CompilerPlugin {
    /// Register our macros here so that the Swift compiler knows about them.
    let providingMacros: [Macro.Type] = [
        SelfDescriptiveMacro.self
    ]
}

/// A declaration macro that generates a new variable declaration
/// with the name of the variable turned into a string.
public struct SelfDescriptiveMacro: DeclarationMacro {
    public static func expansion(
        of attribute: AttributeSyntax,
        providingPeersOf declaration: some DeclGroupSyntax,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        // We only expect `@SelfDescriptive` to be applied to something like `let myObject`.
        guard let variableDecl = declaration.as(VariableDeclSyntax.self),
              let binding = variableDecl.bindings.first,
              let pattern = binding.pattern.as(IdentifierPatternSyntax.self)
        else {
            // If it doesn't match our expected pattern, return nothing.
            return []
        }

        // Extract the variable name text.
        let varName = pattern.identifier.text

        // Create a new variable declaration of the form:
        //   let <varName> = "<varName>"
        let newDecl: DeclSyntax =
            """
            let \(raw: varName) = \"\(raw: varName)\"
            """

        // Return our newly synthesized declaration.
        return [newDecl]
    }
}
