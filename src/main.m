// main.m - CLI entry point

#import "fileicon.h"

static void printUsage(void) {
    fprintf(stderr,
        "fileicon %s - Manage custom file and folder icons on macOS\n"
        "\n"
        "USAGE:\n"
        "    fileicon <command> [options] <arguments>\n"
        "\n"
        "COMMANDS:\n"
        "    set <target> [<image>]   Set a custom icon (image defaults to target)\n"
        "    get <target> [<output>]  Extract icon to .icns file (or '-' for stdout)\n"
        "    rm <target>              Remove custom icon\n"
        "    test <target>            Test if custom icon exists (exit: 0=yes, 1=no)\n"
        "\n"
        "OPTIONS:\n"
        "    -q, --quiet    Suppress status messages\n"
        "    -f, --force    Force overwrite (get only)\n"
        "    -h, --help     Show this help\n"
        "    --version      Show version\n"
        "\n"
        "EXAMPLES:\n"
        "    fileicon set ~/Documents/Notes app-icon.png\n"
        "    fileicon set screenshot.png              # Use image as its own icon\n"
        "    fileicon get /Applications/Safari.app icon.icns\n"
        "    fileicon rm ~/Desktop/MyFolder\n"
        "    fileicon test ~/Desktop/MyFolder && echo 'Has icon'\n",
        VERSION);
}

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        NSMutableArray<NSString *> *args = [NSMutableArray array];
        BOOL quiet = NO;
        BOOL force = NO;

        for (int i = 1; i < argc; i++) {
            NSString *arg = [NSString stringWithUTF8String:argv[i]];

            if ([arg isEqualToString:@"-h"] || [arg isEqualToString:@"--help"]) {
                printUsage();
                return 0;
            } else if ([arg isEqualToString:@"--version"]) {
                printf("fileicon %s\n", VERSION);
                return 0;
            } else if ([arg isEqualToString:@"-q"] || [arg isEqualToString:@"--quiet"]) {
                quiet = YES;
            } else if ([arg isEqualToString:@"-f"] || [arg isEqualToString:@"--force"]) {
                force = YES;
            } else if ([arg hasPrefix:@"-"]) {
                fprintf(stderr, "Unknown option: %s\n", arg.UTF8String);
                printUsage();
                return 1;
            } else {
                [args addObject:arg];
            }
        }

        if (args.count == 0) {
            printUsage();
            return 1;
        }

        NSString *command = args[0];

        if ([command isEqualToString:@"set"]) {
            if (args.count < 2) {
                fprintf(stderr, "Error: 'set' requires a target\n");
                return 1;
            }
            NSString *target = args[1];
            NSString *image = args.count > 2 ? args[2] : nil;
            return cmdSet(target, image, quiet);

        } else if ([command isEqualToString:@"get"]) {
            if (args.count < 2) {
                fprintf(stderr, "Error: 'get' requires a target\n");
                return 1;
            }
            NSString *target = args[1];
            NSString *output = args.count > 2 ? args[2] : nil;
            return cmdGet(target, output, force, quiet);

        } else if ([command isEqualToString:@"rm"] || [command isEqualToString:@"remove"]) {
            if (args.count < 2) {
                fprintf(stderr, "Error: 'rm' requires a target\n");
                return 1;
            }
            return cmdRemove(args[1], quiet);

        } else if ([command isEqualToString:@"test"]) {
            if (args.count < 2) {
                fprintf(stderr, "Error: 'test' requires a target\n");
                return 1;
            }
            return cmdTest(args[1], quiet);

        } else {
            fprintf(stderr, "Unknown command: %s\n", command.UTF8String);
            printUsage();
            return 1;
        }
    }
}
