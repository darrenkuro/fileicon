# Objective-C vs C: A Practical Overview

Objective-C is a **strict superset of C** — all valid C code is valid Objective-C. It adds Smalltalk-style object-oriented features on top of C.

## Syntax Comparison

### C (procedural)
```c
// Function call
int result = add(5, 3);

// Struct
struct Point {
    int x;
    int y;
};
struct Point p = {10, 20};

// Memory
char *str = malloc(100);
free(str);
```

### Objective-C (object-oriented)
```objc
// Message send (method call)
int result = [calculator add:5 to:3];

// Class
@interface Point : NSObject
@property int x;
@property int y;
@end
Point *p = [[Point alloc] init];
p.x = 10;
p.y = 20;

// Memory (with ARC - automatic reference counting)
NSString *str = [[NSString alloc] init];
// No manual free needed - ARC handles it
```

## Key Differences

### 1. Method Calls vs Function Calls

**C:** `function(arg1, arg2)`
**Objective-C:** `[object method:arg1 param2:arg2]`

The square bracket syntax is called "message sending." It's dynamic — the method to call is resolved at runtime, not compile time.

```objc
// Named parameters make code more readable
[fileManager copyItemAtPath:source toPath:dest error:&err];

// vs C-style (what do these arguments mean?)
copy_item(source, dest, &err);
```

### 2. Strings

**C:** `char *str = "hello";` (null-terminated byte array)
**Objective-C:** `NSString *str = @"hello";` (object with methods)

```objc
NSString *s = @"Hello";
NSUInteger len = s.length;
NSString *upper = [s uppercaseString];
BOOL hasPrefix = [s hasPrefix:@"He"];
```

### 3. Arrays and Collections

**C:** Fixed-size arrays, manual memory management
```c
int arr[10];
arr[0] = 42;
```

**Objective-C:** Dynamic collections that hold objects
```objc
NSMutableArray *arr = [NSMutableArray array];
[arr addObject:@42];
[arr addObject:@"hello"];
id first = arr[0];
```

### 4. Memory Management

**C:** Manual `malloc`/`free`
```c
char *buf = malloc(1024);
// use buf
free(buf);  // YOU must remember to free
```

**Objective-C (with ARC):** Automatic Reference Counting
```objc
NSString *str = [[NSString alloc] init];
// use str
// ARC automatically releases when str goes out of scope
```

### 5. nil vs NULL

**C:** `NULL` is `(void *)0`. Dereferencing NULL crashes.
**Objective-C:** `nil` is a null object pointer. Sending messages to `nil` safely returns `nil`/`0`.

```objc
NSString *str = nil;
NSUInteger len = str.length;  // Returns 0, doesn't crash!
NSString *upper = [str uppercaseString];  // Returns nil, doesn't crash!
```

### 6. Protocols (like interfaces)

Objective-C has protocols — similar to interfaces in Java or protocols in Swift.

```objc
@protocol Drawable
- (void)draw;
@end

@interface Circle : NSObject <Drawable>
@end

@implementation Circle
- (void)draw {
    // drawing code
}
@end
```

### 7. Categories (extend existing classes)

You can add methods to existing classes without subclassing:

```objc
@interface NSString (MyAdditions)
- (BOOL)isValidEmail;
@end

@implementation NSString (MyAdditions)
- (BOOL)isValidEmail {
    return [self containsString:@"@"];
}
@end

// Now ALL NSStrings have this method:
[@"test@example.com" isValidEmail];  // YES
```

### 8. Blocks (closures/lambdas)

```objc
// Block type: return_type (^name)(params)
void (^myBlock)(int) = ^(int x) {
    NSLog(@"Value: %d", x);
};
myBlock(42);

// Common use: callbacks
[array enumerateObjectsUsingBlock:^(id obj, NSUInteger idx, BOOL *stop) {
    NSLog(@"%@", obj);
}];
```

## What You Can Mix

Since Objective-C is a superset of C, you can freely mix both:

```objc
#import <Foundation/Foundation.h>
#include <sys/xattr.h>  // C header

// C function
static int add(int a, int b) {
    return a + b;
}

// Objective-C class
@interface Calculator : NSObject
- (int)multiplyX:(int)x byY:(int)y;
@end

@implementation Calculator
- (int)multiplyX:(int)x byY:(int)y {
    // Call C function from Objective-C method
    int sum = add(x, y);
    return x * y;
}
@end

int main(void) {
    // C code
    int result = add(5, 3);
    printf("C result: %d\n", result);

    // Objective-C code
    @autoreleasepool {
        Calculator *calc = [[Calculator alloc] init];
        int product = [calc multiplyX:5 byY:3];
        NSLog(@"ObjC result: %d", product);
    }

    return 0;
}
```

## File Extensions

- `.c` — Pure C
- `.h` — C or Objective-C headers
- `.m` — Objective-C (can contain C)
- `.mm` — Objective-C++ (Objective-C + C++)

## When to Use What

**Use C when:**
- Working with system APIs that are C-based (xattr, POSIX, etc.)
- Performance-critical code
- Code that needs to work on non-Apple platforms

**Use Objective-C when:**
- Using Apple frameworks (AppKit, Foundation, UIKit)
- Need OOP features
- Want dynamic runtime features

**In fileicon:** We use Objective-C for `NSWorkspace`, `NSImage`, `NSFileManager` (Apple frameworks), but drop down to C for `getxattr`/`setxattr` (POSIX system calls).

## Quick Reference

| Concept | C | Objective-C |
|---------|---|-------------|
| String | `"hello"` | `@"hello"` |
| Function call | `func(x, y)` | `[obj method:x arg:y]` |
| Null | `NULL` | `nil` |
| Boolean | `0`/`1` or `bool` | `NO`/`YES` or `BOOL` |
| Array | `int arr[10]` | `NSArray *arr` |
| Dictionary | — | `NSDictionary *dict` |
| Memory | `malloc`/`free` | ARC (automatic) |
| This pointer | — | `self` |
