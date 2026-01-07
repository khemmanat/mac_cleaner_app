import Foundation
import CryptoKit
import FlutterMacOS

enum DuplicateScanner {

  static func scan(root: String, minBytes: Int, result: FlutterResult) {
    let fm = FileManager.default
    let baseURL: URL = {
      if root.isEmpty { return fm.homeDirectoryForCurrentUser }
      return URL(fileURLWithPath: root)
    }()

    var bySize: [Int64: [URL]] = [:]

    guard let en = fm.enumerator(
      at: baseURL,
      includingPropertiesForKeys: [.isRegularFileKey, .fileSizeKey],
      options: [.skipsHiddenFiles]
    ) else {
      result([])
      return
    }

    for case let url as URL in en {
      do {
        let v = try url.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey])
        guard v.isRegularFile == true else { continue }
        let size = Int64(v.fileSize ?? 0)
        guard size >= Int64(minBytes) else { continue }
        bySize[size, default: []].append(url)
      } catch {
        // ignore
      }
    }

    let candidates = bySize.filter { $0.value.count >= 2 }
    if candidates.isEmpty { result([]); return }

    var items: [[String: Any]] = []

    for (size, files) in candidates {
      var byHash: [String: [URL]] = [:]

      for u in files {
        if let h = sha256(of: u) {
          byHash[h, default: []].append(u)
        }
      }

      for (hash, same) in byHash where same.count >= 2 {
        let groupId = "dup:\(size):\(hash)"

        for (idx, p) in same.map({ $0.path }).enumerated() {
          items.append([
            "id": "dupfile:\(groupId):\(p)",
            "category": "duplicates",
            "path": p,
            "bytes": Int(size),
            "title": URL(fileURLWithPath: p).lastPathComponent,
            "subtitle": "Group: \(groupId)",
            "isDirectory": false,
            "safe": false,
            "selected": idx != 0 // keep first, select others
          ])
        }
      }
    }

    // sort by group then by name
    items.sort { (a, b) in
      let sa = (a["subtitle"] as? String) ?? ""
      let sb = (b["subtitle"] as? String) ?? ""
      if sa != sb { return sa < sb }
      return ((a["title"] as? String) ?? "") < ((b["title"] as? String) ?? "")
    }

    result(items)
  }

  private static func sha256(of url: URL) -> String? {
    guard let handle = try? FileHandle(forReadingFrom: url) else { return nil }
    defer { try? handle.close() }

    var hasher = SHA256()
    while true {
      let data = handle.readData(ofLength: 1024 * 1024) // 1MB
      if data.isEmpty { break }
      hasher.update(data: data)
    }
    let digest = hasher.finalize()
    return digest.map { String(format: "%02x", $0) }.joined()
  }
}
