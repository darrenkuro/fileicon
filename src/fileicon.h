// fileicon.h - Shared types and declarations

#import <Foundation/Foundation.h>

#define VERSION "0.2.0"

// MARK: - Target Type

typedef NS_ENUM(NSInteger, TargetType) {
    TargetTypeFile,
    TargetTypeFolder,
    TargetTypeVolume
};

// MARK: - Target Functions (target.m)

NSString *targetTypeName(TargetType type);
BOOL detectTargetType(NSString *path, TargetType *outType, NSString **outError);
NSString *iconDataPath(NSString *path, TargetType type);
NSString *resourceForkPath(NSString *path);
BOOL validateReadable(NSString *path, NSString **outError);
BOOL validateWritable(NSString *path, NSString **outError);

// MARK: - Extended Attributes (xattr.m)

NSData *getXAttr(NSString *path, const char *name);
BOOL setXAttr(NSString *path, const char *name, NSData *data, NSString **outError);
void removeXAttr(NSString *path, const char *name);
BOOL getFinderInfoFlag(NSString *path);
BOOL setFinderInfoFlag(NSString *path, BOOL enabled, NSString **outError);
BOOL hasResourceForkIconData(NSString *path);
NSData *extractIcnsFromResourceFork(NSString *path, NSString **outError);

// MARK: - Icon Commands (icon.m)

int cmdSet(NSString *target, NSString *imageFile, BOOL quiet);
int cmdGet(NSString *target, NSString *outputFile, BOOL force, BOOL quiet);
int cmdRemove(NSString *target, BOOL quiet);
int cmdTest(NSString *target, BOOL quiet);
