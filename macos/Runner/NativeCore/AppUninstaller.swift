import Foundation
import FlutterMacOS

enum AppUninstaller {

  static func listInstalledApps(result: FlutterResult) {
    let fm = FileManager.default
    let appsDir = URL(fileURLWithPath: "/Applications")

    guard let en = fm.enumerator(
      at: appsDir,
      includingPropertiesForKeys: [.isDirectoryKey],
      options: [.skipsHiddenFiles]
    ) else {
      result([])
      return
    }

    var items: [[String: Any]] = []

    for case let url as URL in en {
      if url.pathExtension.lowercased() != "app" { continue }
      en.skipDescendants() // do not traverse inside app bundle

      let infoPlist = url.appendingPathComponent("Contents/Info.plist")
      let bundleId = readBundleId(infoPlist: infoPlist) ?? ""
      let name = url.deletingPathExtension().lastPathComponent

      items.append([
        "appPath": url.path,
        "appName": name,
        "bundleId": bundleId
      ])
    }

    items.sort { ($0["appName"] as? String ?? "") < ($1["appName"] as? String ?? "") }
    result(items)
  }

  static func findLeftovers(bundleId: String, appName: String, result: FlutterResult) {
    let fm = FileManager.default
    let home = fm.homeDirectoryForCurrentUser.path

    // Heuristic locations (user-level)
    let candidates = [
      "\(home)/Library/Application Support/\(appName)",
      "\(home)/Library/Application Support/\(bundleId)",
      "\(home)/Library/Preferences/\(bundleId).plist",
      "\(home)/Library/Caches/\(bundleId)",
      "\(home)/Library/Caches/\(appName)",
      "\(home)/Library/Logs/\(bundleId)",
      "\(home)/Library/Logs/\(appName)",
      "\(home)/Library/Containers/\(bundleId)"
    ]

    var items: [[String: Any]] = []

    for p in candidates {
      if fm.fileExists(atPath: p) {
        let url = URL(fileURLWithPath: p)
        let isDir = ((try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false)
        let bytes: Int64 = isDir ? FileScanner.dirSizeBytes(url) : FileScanner.fileSizeBytes(url)

        items.append([
          "id": "leftover:\(p)",
          "category": "apps",
          "path": p,
          "bytes": Int(bytes),
          "title": url.lastPathComponent,
          "subtitle": "Leftover • \(appName)",
          "isDirectory": isDir,
          "safe": false,
          "selected": true
        ])
      }
    }

    // Sort big first
    items.sort { ($0["bytes"] as? Int ?? 0) > ($1["bytes"] as? Int ?? 0) }
    result(items)
  }

  private static func readBundleId(infoPlist: URL) -> String? {
    guard
      let data = try? Data(contentsOf: infoPlist),
      let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
      let dict = plist as? [String: Any]
    else { return nil }

    return dict["CFBundleIdentifier"] as? String
  }
}
