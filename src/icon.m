// icon.m - Icon operations (set, get, rm, test)

#import "fileicon.h"
#import <AppKit/AppKit.h>

static const char *kResourceForkAttr = "com.apple.ResourceFork";

int cmdSet(NSString *target, NSString *imageFile, BOOL quiet) {
    NSString *error = nil;

    if (!validateWritable(target, &error)) {
        fprintf(stderr, "Error: %s\n", error.UTF8String);
        return 1;
    }

    NSString *imagePath = imageFile ?: target;
    NSFileManager *fm = [NSFileManager defaultManager];

    if (![fm fileExistsAtPath:imagePath] || ![fm isReadableFileAtPath:imagePath]) {
        fprintf(stderr, "Error: Image not found or not readable: '%s'\n", imagePath.UTF8String);
        return 1;
    }

    NSImage *image = [[NSImage alloc] initWithContentsOfFile:imagePath];
    if (!image) {
        fprintf(stderr, "Error: Failed to load image: '%s'\n", imagePath.UTF8String);
        return 1;
    }

    BOOL success = [[NSWorkspace sharedWorkspace] setIcon:image
                                                  forFile:target
                                                  options:NSExcludeQuickDrawElementsIconCreationOption];
    if (!success) {
        fprintf(stderr, "Error: Failed to set icon on '%s'\n", target.UTF8String);
        return 1;
    }

    if (!getFinderInfoFlag(target)) {
        fprintf(stderr, "Error: Failed to set icon on '%s'\n", target.UTF8String);
        return 1;
    }

    if (!quiet) {
        TargetType type;
        detectTargetType(target, &type, &error);
        printf("Custom icon assigned to %s '%s' based on '%s'.\n",
               targetTypeName(type).UTF8String, target.UTF8String, imagePath.UTF8String);
    }

    return 0;
}

int cmdGet(NSString *target, NSString *outputFile, BOOL force, BOOL quiet) {
    NSString *error = nil;

    if (!validateReadable(target, &error)) {
        fprintf(stderr, "Error: %s\n", error.UTF8String);
        return 1;
    }

    TargetType type;
    if (!detectTargetType(target, &type, &error)) {
        fprintf(stderr, "Error: %s\n", error.UTF8String);
        return 1;
    }

    NSData *icnsData = nil;

    switch (type) {
        case TargetTypeVolume: {
            NSString *volumeIconPath = iconDataPath(target, type);
            icnsData = [NSData dataWithContentsOfFile:volumeIconPath];
            if (!icnsData || icnsData.length == 0) {
                fprintf(stderr, "Error: No custom icon data found for '%s'\n", target.UTF8String);
                return 1;
            }
            break;
        }
        case TargetTypeFile: {
            icnsData = extractIcnsFromResourceFork(target, &error);
            if (!icnsData) {
                fprintf(stderr, "Error: %s\n", error.UTF8String);
                return 1;
            }
            break;
        }
        case TargetTypeFolder: {
            NSString *iconFile = iconDataPath(target, type);
            if (![[NSFileManager defaultManager] fileExistsAtPath:iconFile]) {
                fprintf(stderr, "Error: No custom icon data found for '%s'\n", target.UTF8String);
                return 1;
            }
            icnsData = extractIcnsFromResourceFork(iconFile, &error);
            if (!icnsData) {
                fprintf(stderr, "Error: %s\n", error.UTF8String);
                return 1;
            }
            break;
        }
    }

    BOOL isStdout = [outputFile isEqualToString:@"-"];
    if (isStdout) {
        fwrite(icnsData.bytes, 1, icnsData.length, stdout);
        return 0;
    }

    NSString *outPath = outputFile;
    if (!outPath) {
        outPath = [target.lastPathComponent stringByAppendingPathExtension:@"icns"];
    } else if (![outPath.lowercaseString hasSuffix:@".icns"]) {
        outPath = [outPath stringByAppendingString:@".icns"];
    }

    if (!force && [[NSFileManager defaultManager] fileExistsAtPath:outPath]) {
        fprintf(stderr, "Error: Output file '%s' exists. Use -f to overwrite.\n", outPath.UTF8String);
        return 1;
    }

    if (![icnsData writeToFile:outPath atomically:YES]) {
        fprintf(stderr, "Error: Failed to write output file: '%s'\n", outPath.UTF8String);
        return 1;
    }

    if (!quiet) {
        printf("Custom icon extracted to '%s'.\n", outPath.UTF8String);
    }

    return 0;
}

int cmdRemove(NSString *target, BOOL quiet) {
    NSString *error = nil;

    if (!validateWritable(target, &error)) {
        fprintf(stderr, "Error: %s\n", error.UTF8String);
        return 1;
    }

    TargetType type;
    if (!detectTargetType(target, &type, &error)) {
        fprintf(stderr, "Error: %s\n", error.UTF8String);
        return 1;
    }

    if (!setFinderInfoFlag(target, NO, &error)) {
        fprintf(stderr, "Error: %s\n", error.UTF8String);
        return 1;
    }

    NSFileManager *fm = [NSFileManager defaultManager];
    switch (type) {
        case TargetTypeFile:
            removeXAttr(target, kResourceForkAttr);
            break;
        case TargetTypeFolder: {
            NSString *iconFile = iconDataPath(target, type);
            [fm removeItemAtPath:iconFile error:nil];
            break;
        }
        case TargetTypeVolume: {
            NSString *volumeIcon = iconDataPath(target, type);
            [fm removeItemAtPath:volumeIcon error:nil];
            break;
        }
    }

    if (!quiet) {
        printf("Custom icon removed from %s '%s'.\n",
               targetTypeName(type).UTF8String, target.UTF8String);
    }

    return 0;
}

int cmdTest(NSString *target, BOOL quiet) {
    NSString *error = nil;

    if (!validateReadable(target, &error)) {
        if (!quiet) fprintf(stderr, "Error: %s\n", error.UTF8String);
        return 1;
    }

    TargetType type;
    if (!detectTargetType(target, &type, &error)) {
        if (!quiet) fprintf(stderr, "Error: %s\n", error.UTF8String);
        return 1;
    }

    BOOL hasFlag = getFinderInfoFlag(target);
    BOOL hasData = NO;

    switch (type) {
        case TargetTypeVolume: {
            NSString *volumeIconPath = iconDataPath(target, type);
            hasData = [[NSFileManager defaultManager] fileExistsAtPath:volumeIconPath];
            break;
        }
        case TargetTypeFile:
            hasData = hasResourceForkIconData(target);
            break;
        case TargetTypeFolder: {
            NSString *iconFile = iconDataPath(target, type);
            hasData = [[NSFileManager defaultManager] fileExistsAtPath:iconFile] &&
                      hasResourceForkIconData(iconFile);
            break;
        }
    }

    if (hasFlag && hasData) {
        if (!quiet) printf("HAS custom icon: %s '%s'\n", targetTypeName(type).UTF8String, target.UTF8String);
        return 0;
    } else if (!hasFlag && !hasData) {
        if (!quiet) printf("Has NO custom icon: %s '%s'\n", targetTypeName(type).UTF8String, target.UTF8String);
        return 1;
    } else if (!hasFlag && hasData) {
        fprintf(stderr, "WARNING: Custom-icon data present, but FinderInfo flag not set for %s '%s'\n",
                targetTypeName(type).UTF8String, target.UTF8String);
        return 2;
    } else {
        fprintf(stderr, "WARNING: FinderInfo flag set, but icon data missing for %s '%s'\n",
                targetTypeName(type).UTF8String, target.UTF8String);
        return 3;
    }
}
