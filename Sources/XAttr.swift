import Darwin
import Foundation

private let kFinderInfoAttr = "com.apple.FinderInfo"
private let kResourceForkAttr = "com.apple.ResourceFork"
private let kFinderInfoSize = 32
private let kCustomIconFlagOffset = 8
private let kCustomIconFlagBit: UInt8 = 0x04

func getXAttr(_ path: String, name: String) -> Data? {
    let size = getxattr(path, name, nil, 0, 0, XATTR_NOFOLLOW)
    guard size > 0 else { return nil }

    var buffer = [UInt8](repeating: 0, count: size)
    let read = getxattr(path, name, &buffer, size, 0, XATTR_NOFOLLOW)
    guard read == size else { return nil }

    return Data(buffer)
}

func setXAttr(_ path: String, name: String, data: Data) throws {
    let result = data.withUnsafeBytes { bytes in
        setxattr(path, name, bytes.baseAddress, data.count, 0, XATTR_NOFOLLOW)
    }
    guard result == 0 else {
        throw FileIconError.targetNotWritable(path)
    }
}

func removeXAttr(_ path: String, name: String) {
    removexattr(path, name, XATTR_NOFOLLOW)
}

func hasXAttr(_ path: String, name: String) -> Bool {
    getxattr(path, name, nil, 0, 0, XATTR_NOFOLLOW) >= 0
}

// MARK: - FinderInfo flag

func getFinderInfoFlag(_ path: String) -> Bool {
    guard let data = getXAttr(path, name: kFinderInfoAttr),
          data.count > kCustomIconFlagOffset else {
        return false
    }
    return data[kCustomIconFlagOffset] & kCustomIconFlagBit != 0
}

func setFinderInfoFlag(_ path: String, enabled: Bool) throws {
    var data = getXAttr(path, name: kFinderInfoAttr) ?? Data(count: kFinderInfoSize)

    // Pad to 32 bytes if needed
    if data.count < kFinderInfoSize {
        data.append(Data(count: kFinderInfoSize - data.count))
    }

    if enabled {
        data[kCustomIconFlagOffset] |= kCustomIconFlagBit
    } else {
        data[kCustomIconFlagOffset] &= ~kCustomIconFlagBit
    }

    // If all zeros, remove entirely
    if data.allSatisfy({ $0 == 0 }) {
        removeXAttr(path, name: kFinderInfoAttr)
    } else {
        try setXAttr(path, name: kFinderInfoAttr, data: data)
    }
}

// MARK: - Resource fork

func hasResourceForkIconData(_ path: String) -> Bool {
    let rsrcPath = resourceForkPath(for: path)
    guard let data = try? Data(contentsOf: URL(fileURLWithPath: rsrcPath)),
          !data.isEmpty else {
        return false
    }
    return data.range(of: icnsMagic) != nil
}

let icnsMagic = Data([0x69, 0x63, 0x6E, 0x73])

func extractIcnsFromResourceFork(_ path: String) throws -> Data {
    let rsrcPath = resourceForkPath(for: path)
    let rsrcData = try Data(contentsOf: URL(fileURLWithPath: rsrcPath))

    guard let magicRange = rsrcData.range(of: icnsMagic) else {
        throw FileIconError.noIcnsResource(path)
    }

    let offset = magicRange.lowerBound
    let sizeStart = rsrcData.index(offset, offsetBy: 4)
    let sizeEnd = rsrcData.index(sizeStart, offsetBy: 4)

    guard sizeEnd <= rsrcData.endIndex else {
        throw FileIconError.noIcnsResource(path)
    }

    let size = rsrcData[sizeStart..<sizeEnd].withUnsafeBytes {
        UInt32(bigEndian: $0.load(as: UInt32.self))
    }

    let icnsEnd = rsrcData.index(offset, offsetBy: Int(size))
    guard icnsEnd <= rsrcData.endIndex else {
        throw FileIconError.noIcnsResource(path)
    }

    return Data(rsrcData[offset..<icnsEnd])
}
