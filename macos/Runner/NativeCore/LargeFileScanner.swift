import Foundation
import FlutterMacOS

enum LargeFileScanner {
  static func scan(topN: Int, root: String?, result: FlutterResult) {
    let fm = FileManager.default
    let home = fm.homeDirectoryForCurrentUser

    let roots: [URL] = {
      if let root = root, !root.isEmpty {
        return [URL(fileURLWithPath: root)]
      }
      // Default expanded
      return [
        home.appendingPathComponent("Downloads"),
        home.appendingPathComponent("Desktop"),
        home.appendingPathComponent("Documents"),
        home.appendingPathComponent("Movies"),
        home.appendingPathComponent("Pictures"),
        home.appendingPathComponent("Workspace"),
        home.appendingPathComponent("Projects"),
        home.appendingPathComponent("Library/Developer"),
      ]
    }()

    var found: [(url: URL, size: Int64)] = []

    for rootURL in roots {
      guard fm.fileExists(atPath: rootURL.path) else { continue }
      guard let en = fm.enumerator(
        at: rootURL,
        includingPropertiesForKeys: [.isRegularFileKey, .fileSizeKey],
        options: [.skipsHiddenFiles]
      ) else { continue }

      for case let url as URL in en {
        do {
          let v = try url.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey])
          if v.isRegularFile == true {
            let s = Int64(v.fileSize ?? 0)
            found.append((url, s))
          }
        } catch { }
      }
    }

    found.sort { $0.size > $1.size }
    let sliced = found.prefix(max(1, topN))

    let items: [[String: Any]] = sliced.map { (u, s) in
      [
        "id": "large:\(u.path)",
        "category": "largeFiles",
        "path": u.path,
        "bytes": Int(s),
        "title": u.lastPathComponent,
        "subtitle": u.deletingLastPathComponent().path,
        "isDirectory": false,
        "safe": false,
        "selected": false
      ]
    }

    result(items)
  }
}
