import Foundation

enum FileScanner {
  static func directorySize(url: URL) -> Int {
    let fm = FileManager.default

    // If file doesn't exist -> 0
    guard fm.fileExists(atPath: url.path) else { return 0 }

    // If it is a file -> return file size
    if let attrs = try? fm.attributesOfItem(atPath: url.path),
       let type = attrs[.type] as? FileAttributeType,
       type == .typeRegular,
       let s = attrs[.size] as? NSNumber {
      return s.intValue
    }

    // Directory recursive sum
    guard let en = fm.enumerator(
      at: url,
      includingPropertiesForKeys: [.isRegularFileKey, .fileSizeKey],
      options: [.skipsHiddenFiles]
    ) else { return 0 }

    var total: Int64 = 0
    for case let f as URL in en {
      do {
        let v = try f.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey])
        if v.isRegularFile == true {
          total += Int64(v.fileSize ?? 0)
        }
      } catch { }
    }
    // clamp to Int
    if total > Int64(Int.max) { return Int.max }
    return Int(total)
  }
}
