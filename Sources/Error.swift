import Foundation

enum FileIconError: Error, LocalizedError {
    case targetNotFound(String)
    case targetNotReadable(String)
    case targetNotWritable(String)
    case imageNotFound(String)
    case imageLoadFailed(String)
    case setIconFailed(String)
    case noIconData(String)
    case noIcnsResource(String)
    case outputExists(String)
    case outputWriteFailed(String)

    var errorDescription: String? {
        switch self {
        case .targetNotFound(let path):
            "Target not found or neither file nor folder: '\(path)'"
        case .targetNotReadable(let path):
            "Cannot access '\(path)': you do not have read permissions."
        case .targetNotWritable(let path):
            "Cannot modify '\(path)': you do not have write permissions."
        case .imageNotFound(let path):
            "Image file not found or not a readable regular file: '\(path)'"
        case .imageLoadFailed(let path):
            "Failed to load image file: '\(path)'. Supported formats: jpeg, tiff, png, gif, jp2, bmp, psd, tga."
        case .setIconFailed(let path):
            "Failed to assign custom icon to '\(path)'."
        case .noIconData(let path):
            "No custom icon data found for '\(path)'."
        case .noIcnsResource(let path):
            "No icns resource found in resource fork of '\(path)'."
        case .outputExists(let path):
            "Output file '\(path)' already exists. Use -f to force replacement."
        case .outputWriteFailed(let path):
            "Failed to write output file: '\(path)'."
        }
    }
}
