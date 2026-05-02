// target.m - Target type detection and validation

#import "fileicon.h"

static NSString *const kFolderIconFile = @"Icon\r";
static NSString *const kVolumeIconFile = @".VolumeIcon.icns";

NSString *targetTypeName(TargetType type) {
    switch (type) {
        case TargetTypeFile: return @"file";
        case TargetTypeFolder: return @"folder";
        case TargetTypeVolume: return @"volume";
    }
}

BOOL detectTargetType(NSString *path, TargetType *outType, NSString **outError) {
    NSFileManager *fm = [NSFileManager defaultManager];
    BOOL isDir = NO;

    if (![fm fileExistsAtPath:path isDirectory:&isDir]) {
        *outError = [NSString stringWithFormat:@"Target not found: '%@'", path];
        return NO;
    }

    if (!isDir) {
        *outType = TargetTypeFile;
        return YES;
    }

    NSURL *url = [NSURL fileURLWithPath:path isDirectory:YES];
    NSNumber *isVolume = nil;
    [url getResourceValue:&isVolume forKey:NSURLIsVolumeKey error:nil];

    *outType = isVolume.boolValue ? TargetTypeVolume : TargetTypeFolder;
    return YES;
}

NSString *iconDataPath(NSString *path, TargetType type) {
    switch (type) {
        case TargetTypeFile:
            return path;
        case TargetTypeFolder:
            return [path stringByAppendingPathComponent:kFolderIconFile];
        case TargetTypeVolume:
            return [path stringByAppendingPathComponent:kVolumeIconFile];
    }
}

NSString *resourceForkPath(NSString *path) {
    return [path stringByAppendingPathComponent:@"..namedfork/rsrc"];
}

BOOL validateReadable(NSString *path, NSString **outError) {
    NSFileManager *fm = [NSFileManager defaultManager];
    if (![fm fileExistsAtPath:path]) {
        *outError = [NSString stringWithFormat:@"Target not found: '%@'", path];
        return NO;
    }
    if (![fm isReadableFileAtPath:path]) {
        *outError = [NSString stringWithFormat:@"Cannot access '%@': permission denied", path];
        return NO;
    }
    return YES;
}

BOOL validateWritable(NSString *path, NSString **outError) {
    if (!validateReadable(path, outError)) return NO;
    if (![[NSFileManager defaultManager] isWritableFileAtPath:path]) {
        *outError = [NSString stringWithFormat:@"Cannot modify '%@': permission denied", path];
        return NO;
    }
    return YES;
}
