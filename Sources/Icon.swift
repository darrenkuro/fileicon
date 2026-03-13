import AppKit
import Foundation

// MARK: - Set

func setIcon(target: String, imageFile: String?) throws {
    try validateWritable(target)

    let imagePath = imageFile ?? target
    let fm = FileManager.default

    guard fm.fileExists(atPath: imagePath), fm.isReadableFile(atPath: imagePath) else {
        throw FileIconError.imageNotFound(imagePath)
    }

    guard let image = NSImage(contentsOfFile: imagePath) else {
        throw FileIconError.imageLoadFailed(imagePath)
    }

    let success = NSWorkspace.shared.setIcon(
        image,
        forFile: target,
        options: [.excludeQuickDrawElementsIconCreationOption]
    )

    guard success else {
        throw FileIconError.setIconFailed(target)
    }

    // Verify — NSWorkspace can return true even when the icon wasn't actually set
    let result = testIcon(target: target)
    if result != 0 {
        throw FileIconError.setIconFailed(target)
    }
}

// MARK: - Get

@discardableResult
func getIcon(target: String, outputFile: String?, force: Bool) throws -> String {
    try validateReadable(target)

    let targetType = try detectTargetType(target)
    let icnsData: Data

    switch targetType {
    case .volume:
        let volumeIconPath = iconDataPath(for: target, type: .volume)
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: volumeIconPath)),
              !data.isEmpty else {
            throw FileIconError.noIconData(target)
        }
        icnsData = data

    case .file:
        icnsData = try extractIcnsFromResourceFork(target)

    case .folder:
        let iconFile = iconDataPath(for: target, type: .folder)
        guard FileManager.default.fileExists(atPath: iconFile) else {
            throw FileIconError.noIconData(target)
        }
        icnsData = try extractIcnsFromResourceFork(iconFile)
    }

    // Resolve output path
    let isStdout = outputFile == "-"
    if isStdout {
        FileHandle.standardOutput.write(icnsData)
        return "-"
    }

    var outPath = outputFile ?? URL(fileURLWithPath: target).lastPathComponent
    if !outPath.lowercased().hasSuffix(".icns") {
        outPath += ".icns"
    }

    if !force && FileManager.default.fileExists(atPath: outPath) {
        throw FileIconError.outputExists(outPath)
    }

    guard (try? icnsData.write(to: URL(fileURLWithPath: outPath))) != nil else {
        throw FileIconError.outputWriteFailed(outPath)
    }

    return outPath
}

// MARK: - Remove

func removeIcon(target: String) throws {
    try validateWritable(target)

    let targetType = try detectTargetType(target)

    // Step 1: Clear custom-icon flag
    try setFinderInfoFlag(target, enabled: false)

    // Step 2: Remove icon data
    switch targetType {
    case .file:
        removeXAttr(target, name: "com.apple.ResourceFork")

    case .folder:
        let iconFile = iconDataPath(for: target, type: .folder)
        try? FileManager.default.removeItem(atPath: iconFile)

    case .volume:
        let volumeIcon = iconDataPath(for: target, type: .volume)
        try? FileManager.default.removeItem(atPath: volumeIcon)
    }
}

// MARK: - Test

func testIcon(target: String) -> Int32 {
    do {
        try validateReadable(target)
    } catch {
        return 1
    }

    guard let targetType = try? detectTargetType(target) else { return 1 }

    let hasFlag = getFinderInfoFlag(target)
    let hasData: Bool

    switch targetType {
    case .volume:
        let volumeIconPath = iconDataPath(for: target, type: .volume)
        hasData = FileManager.default.fileExists(atPath: volumeIconPath)

    case .file:
        hasData = hasResourceForkIconData(target)

    case .folder:
        let iconFile = iconDataPath(for: target, type: .folder)
        hasData = FileManager.default.fileExists(atPath: iconFile)
            && hasResourceForkIconData(iconFile)
    }

    switch (hasFlag, hasData) {
    case (true, true):
        return 0
    case (false, false):
        return 1
    case (false, true):
        fputs(
            "WARNING: Custom-icon data is present, but the 'com.apple.FinderInfo' extended attribute isn't set for \(targetType.rawValue) '\(target)'\n",
            stderr
        )
        return 2
    case (true, false):
        fputs(
            "WARNING: The 'com.apple.FinderInfo' extended attribute is set for \(targetType.rawValue) '\(target)', but associated icon data is missing.\n",
            stderr
        )
        return 3
    }
}
