import Foundation
import FlutterMacOS

enum JunkScanner {

  // ✅ ใช้สำหรับ SmartScan (sync)
  static func scanSync() -> [[String: Any]] {
    let rules = JunkRules.allRules()
    var items: [[String: Any]] = []

    for r in rules {
      let url = URL(fileURLWithPath: r.path)
      let bytes = FileScanner.directorySize(url: url) // ของคุณมีอยู่แล้ว
      if bytes <= 0 { continue }

      items.append([
        "id": "junk:\(r.path)",
        "category": "junk",
        "path": r.path,
        "bytes": bytes,
        "title": r.title,
        "subtitle": r.subtitle,
        "isDirectory": r.isDirectory,
        "safe": r.safe,
        "selected": r.safe // หรือ false แล้วแต่ดีไซน์
      ])
    }

    return items
  }

  // ✅ ใช้สำหรับ MethodChannel (async)
  static func scan(result: @escaping FlutterResult) {
    DispatchQueue.global(qos: .userInitiated).async {
      let items = scanSync()
      DispatchQueue.main.async {
        result(items)
      }
    }
  }
}
