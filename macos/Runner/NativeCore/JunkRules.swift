import Foundation

struct JunkRule {
  let title: String
  let subtitle: String
  let path: String
  let isDirectory: Bool
  let safe: Bool
}

enum JunkRules {
  static func rules() -> [JunkRule] {
    let home = FileManager.default.homeDirectoryForCurrentUser.path

    return [
      JunkRule(title: "User Caches", subtitle: "Caches", path: "\(home)/Library/Caches", isDirectory: true, safe: true),
      JunkRule(title: "User Logs", subtitle: "Logs", path: "\(home)/Library/Logs", isDirectory: true, safe: true),
      JunkRule(title: "Trash", subtitle: "Trash", path: "\(home)/.Trash", isDirectory: true, safe: true),

      // Xcode
      JunkRule(title: "Xcode DerivedData", subtitle: "Xcode", path: "\(home)/Library/Developer/Xcode/DerivedData", isDirectory: true, safe: true),
      JunkRule(title: "Xcode Archives", subtitle: "Xcode", path: "\(home)/Library/Developer/Xcode/Archives", isDirectory: true, safe: true),
      JunkRule(title: "iOS Simulators", subtitle: "Xcode", path: "\(home)/Library/Developer/CoreSimulator", isDirectory: true, safe: true),

      JunkRule(
  title: "Xcode iOS DeviceSupport",
  subtitle: "Xcode",
  path: "\(home)/Library/Developer/Xcode/iOS DeviceSupport",
  isDirectory: true,
  safe: true
),
JunkRule(
  title: "Xcode SourcePackages",
  subtitle: "Xcode",
  path: "\(home)/Library/Developer/Xcode/SourcePackages",
  isDirectory: true,
  safe: true
),
JunkRule(
  title: "CoreSimulator Caches",
  subtitle: "Xcode",
  path: "\(home)/Library/Caches/com.apple.CoreSimulator",
  isDirectory: true,
  safe: true
),
    ]
  }
}

extension JunkRules {
  static func allRules() -> [JunkRule] {
    // ✅ ปรับให้เรียกของเดิมคุณ: ถ้าคุณมี `rules()` หรือ `defaultRules()` ให้ return ตัวนั้น
    return rules()
  }
}