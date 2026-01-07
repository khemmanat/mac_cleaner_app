import Foundation
import FlutterMacOS

enum SmartScan {
  static func run(result: @escaping FlutterResult) {
    DispatchQueue.global(qos: .userInitiated).async {
      // ✅ ใช้ผลจาก junk แบบ sync (ที่ย้ายมาจากของเดิม)
      let junkItems = JunkScanner.scanSync()
      let junkBytes = junkItems.reduce(0) { partial, item in
        partial + ((item["bytes"] as? Int) ?? 0)
      }

      let payload: [String: Any] = [
        "summary": [
          "junkBytes": junkBytes,
          "largeBytes": 0,
          "duplicateBytes": 0,
          "appLeftoverBytes": 0
        ],
        "junkItemsCount": junkItems.count
      ]

      DispatchQueue.main.async {
        result(payload)
      }
    }
  }
}
