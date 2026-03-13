import Foundation

enum TargetType: String {
    case file
    case folder
    case volume
}

private let folderIconFile = "Icon\r"
private let volumeIconFile = ".VolumeIcon.icns"

func detectTargetType(_ path: String) throws -> TargetType {
    let fm = FileManager.default
    var isDir: ObjCBool = false

    guard fm.fileExists(atPath: path, isDirectory: &isDir) else {
        throw FileIconError.targetNotFound(path)
    }

    guard isDir.boolValue else { return .file }

    let url = URL(fileURLWithPath: path, isDirectory: true)
    let values = try? url.resourceValues(forKeys: [.isVolumeKey])
    if values?.isVolume == true { return .volume }

    return .folder
}

func iconDataPath(for path: String, type: TargetType) -> String {
    switch type {
    case .file:
        path
    case .folder:
        (path as NSString).appendingPathComponent(folderIconFile)
    case .volume:
        (path as NSString).appendingPathComponent(volumeIconFile)
    }
}

func resourceForkPath(for path: String) -> String {
    (path as NSString).appendingPathComponent("..namedfork/rsrc")
}

func validateReadable(_ path: String) throws {
    let fm = FileManager.default
    var isDir: ObjCBool = false
    guard fm.fileExists(atPath: path, isDirectory: &isDir) else {
        throw FileIconError.targetNotFound(path)
    }
    guard fm.isReadableFile(atPath: path) else {
        throw FileIconError.targetNotReadable(path)
    }
}

func validateWritable(_ path: String) throws {
    try validateReadable(path)
    guard FileManager.default.isWritableFile(atPath: path) else {
        throw FileIconError.targetNotWritable(path)
    }
}
