// xattr.m - Extended attribute operations

#import "fileicon.h"
#import <sys/xattr.h>

static const char *kFinderInfoAttr = "com.apple.FinderInfo";
static const int kFinderInfoSize = 32;
static const int kCustomIconFlagOffset = 8;
static const uint8_t kCustomIconFlagBit = 0x04;
static const uint8_t kIcnsMagic[] = {0x69, 0x63, 0x6E, 0x73}; // "icns"

// MARK: - Basic xattr operations

NSData *getXAttr(NSString *path, const char *name) {
    const char *cpath = path.fileSystemRepresentation;
    ssize_t size = getxattr(cpath, name, NULL, 0, 0, XATTR_NOFOLLOW);
    if (size <= 0) return nil;

    NSMutableData *data = [NSMutableData dataWithLength:size];
    ssize_t bytesRead = getxattr(cpath, name, data.mutableBytes, size, 0, XATTR_NOFOLLOW);
    if (bytesRead != size) return nil;

    return data;
}

BOOL setXAttr(NSString *path, const char *name, NSData *data, NSString **outError) {
    const char *cpath = path.fileSystemRepresentation;
    int result = setxattr(cpath, name, data.bytes, data.length, 0, XATTR_NOFOLLOW);
    if (result != 0) {
        *outError = [NSString stringWithFormat:@"Cannot modify '%@': permission denied", path];
        return NO;
    }
    return YES;
}

void removeXAttr(NSString *path, const char *name) {
    removexattr(path.fileSystemRepresentation, name, XATTR_NOFOLLOW);
}

// MARK: - FinderInfo flag

BOOL getFinderInfoFlag(NSString *path) {
    NSData *data = getXAttr(path, kFinderInfoAttr);
    if (!data || data.length <= kCustomIconFlagOffset) return NO;

    const uint8_t *bytes = data.bytes;
    return (bytes[kCustomIconFlagOffset] & kCustomIconFlagBit) != 0;
}

BOOL setFinderInfoFlag(NSString *path, BOOL enabled, NSString **outError) {
    NSMutableData *data = [getXAttr(path, kFinderInfoAttr) mutableCopy];
    if (!data) {
        data = [NSMutableData dataWithLength:kFinderInfoSize];
    }

    while (data.length < kFinderInfoSize) {
        uint8_t zero = 0;
        [data appendBytes:&zero length:1];
    }

    uint8_t *bytes = data.mutableBytes;
    if (enabled) {
        bytes[kCustomIconFlagOffset] |= kCustomIconFlagBit;
    } else {
        bytes[kCustomIconFlagOffset] &= ~kCustomIconFlagBit;
    }

    BOOL allZeros = YES;
    for (NSUInteger i = 0; i < data.length; i++) {
        if (bytes[i] != 0) { allZeros = NO; break; }
    }

    if (allZeros) {
        removeXAttr(path, kFinderInfoAttr);
        return YES;
    }

    return setXAttr(path, kFinderInfoAttr, data, outError);
}

// MARK: - Resource fork

BOOL hasResourceForkIconData(NSString *path) {
    NSString *rsrcPath = resourceForkPath(path);
    NSData *data = [NSData dataWithContentsOfFile:rsrcPath];
    if (!data || data.length == 0) return NO;

    NSData *magic = [NSData dataWithBytes:kIcnsMagic length:4];
    return [data rangeOfData:magic options:0 range:NSMakeRange(0, data.length)].location != NSNotFound;
}

NSData *extractIcnsFromResourceFork(NSString *path, NSString **outError) {
    NSString *rsrcPath = resourceForkPath(path);
    NSData *rsrcData = [NSData dataWithContentsOfFile:rsrcPath];

    if (!rsrcData) {
        *outError = [NSString stringWithFormat:@"No icns resource found in resource fork of '%@'", path];
        return nil;
    }

    NSData *magic = [NSData dataWithBytes:kIcnsMagic length:4];
    NSRange magicRange = [rsrcData rangeOfData:magic options:0 range:NSMakeRange(0, rsrcData.length)];

    if (magicRange.location == NSNotFound) {
        *outError = [NSString stringWithFormat:@"No icns resource found in resource fork of '%@'", path];
        return nil;
    }

    NSUInteger offset = magicRange.location;
    if (offset + 8 > rsrcData.length) {
        *outError = [NSString stringWithFormat:@"Invalid icns data in '%@'", path];
        return nil;
    }

    const uint8_t *bytes = rsrcData.bytes;
    uint32_t size = ((uint32_t)bytes[offset + 4] << 24) |
                    ((uint32_t)bytes[offset + 5] << 16) |
                    ((uint32_t)bytes[offset + 6] << 8) |
                    ((uint32_t)bytes[offset + 7]);

    if (offset + size > rsrcData.length) {
        *outError = [NSString stringWithFormat:@"Truncated icns data in '%@'", path];
        return nil;
    }

    return [rsrcData subdataWithRange:NSMakeRange(offset, size)];
}
