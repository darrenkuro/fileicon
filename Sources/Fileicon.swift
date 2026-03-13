import ArgumentParser
import Darwin
import Foundation

@main
struct Fileicon: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "fileicon",
        abstract: "Manage custom file and folder icons on macOS.",
        version: "0.1.0",
        subcommands: [Set.self, Get.self, Remove.self, Test.self]
    )
}

// MARK: - Set

extension Fileicon {
    struct Set: ParsableCommand {
        static let configuration = CommandConfiguration(
            abstract: "Set a custom icon for a file or folder."
        )

        @Flag(name: .shortAndLong, help: "Suppress status messages.")
        var quiet = false

        @Argument(help: "The file or folder to set the icon on.")
        var target: String

        @Argument(help: "Image file to use. If omitted, the target is used as its own icon.")
        var imageFile: String?

        mutating func run() throws {
            try setIcon(target: target, imageFile: imageFile)
            let targetType = try detectTargetType(target)
            if !quiet {
                let source = imageFile ?? target
                print("Custom icon assigned to \(targetType.rawValue) '\(target)' based on '\(source)'.")
            }
        }
    }
}

// MARK: - Get

extension Fileicon {
    struct Get: ParsableCommand {
        static let configuration = CommandConfiguration(
            abstract: "Extract a custom icon to an .icns file."
        )

        @Flag(name: .shortAndLong, help: "Force overwrite of existing output file.")
        var force = false

        @Flag(name: .shortAndLong, help: "Suppress status messages.")
        var quiet = false

        @Argument(help: "The file or folder to extract the icon from.")
        var target: String

        @Argument(help: "Output .icns file path. Use '-' for stdout.")
        var outputFile: String?

        mutating func run() throws {
            let outPath = try getIcon(target: target, outputFile: outputFile, force: force)
            if !quiet && outPath != "-" {
                print("Custom icon extracted to '\(outPath)'.")
            }
        }
    }
}

// MARK: - Remove

extension Fileicon {
    struct Remove: ParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "rm",
            abstract: "Remove a custom icon from a file or folder.",
            aliases: ["remove"]
        )

        @Flag(name: .shortAndLong, help: "Suppress status messages.")
        var quiet = false

        @Argument(help: "The file or folder to remove the icon from.")
        var target: String

        mutating func run() throws {
            let targetType = try detectTargetType(target)
            try removeIcon(target: target)
            if !quiet {
                print("Custom icon removed from \(targetType.rawValue) '\(target)'.")
            }
        }
    }
}

// MARK: - Test

extension Fileicon {
    struct Test: ParsableCommand {
        static let configuration = CommandConfiguration(
            abstract: "Test whether a file or folder has a custom icon."
        )

        @Flag(name: .shortAndLong, help: "Suppress status messages.")
        var quiet = false

        @Argument(help: "The file or folder to test.")
        var target: String

        mutating func run() {
            let code = testIcon(target: target)
            if !quiet {
                let targetType = (try? detectTargetType(target))?.rawValue ?? "target"
                let status = code == 0 ? "HAS" : "Has NO"
                print("\(status) custom icon: \(targetType) '\(target)'")
            }
            Darwin.exit(code)
        }
    }
}
