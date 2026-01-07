import Foundation
import FlutterMacOS

enum MethodChannelBridge {

  static func register(binaryMessenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "cleaner.native", binaryMessenger: binaryMessenger)

    channel.setMethodCallHandler { call, result in
      switch call.method {

      // ✅ Choose Folder
      case "pickFolder":
        FolderPicker.pickFolder(result: result)

      case "smartScan":
        SmartScan.run(result: result)

      case "scanJunk":
        JunkScanner.scan(result: result)

      case "scanLargeFiles":
        let args = call.arguments as? [String: Any]
        let topN = args?["topN"] as? Int ?? 100
        let root = args?["root"] as? String
        LargeFileScanner.scan(topN: topN, root: root, result: result)

      case "scanDuplicates":
        let args = call.arguments as? [String: Any]
        let root = (args?["root"] as? String) ?? ""
        let minBytes = args?["minBytes"] as? Int ?? (1 * 1024 * 1024)
        DuplicateScanner.scan(root: root, minBytes: minBytes, result: result)

      case "listInstalledApps":
        AppUninstaller.listInstalledApps(result: result)

      case "findAppLeftovers":
        guard
          let args = call.arguments as? [String: Any],
          let bundleId = args["bundleId"] as? String,
          let appName = args["appName"] as? String
        else {
          result(FlutterError(code: "BAD_ARGS", message: "Missing bundleId/appName", details: nil))
          return
        }
        AppUninstaller.findLeftovers(bundleId: bundleId, appName: appName, result: result)

      case "moveToTrash":
        guard
          let args = call.arguments as? [String: Any],
          let paths = args["paths"] as? [String]
        else {
          result(FlutterError(code: "BAD_ARGS", message: "Missing paths", details: nil))
          return
        }
        SystemActions.moveToTrash(paths: paths, result: result)

      case "revealInFinder":
        guard
          let args = call.arguments as? [String: Any],
          let path = args["path"] as? String
        else {
          result(FlutterError(code: "BAD_ARGS", message: "Missing path", details: nil))
          return
        }
        SystemActions.revealInFinder(path: path)
        result(nil)

      case "openPath":
        guard
          let args = call.arguments as? [String: Any],
          let path = args["path"] as? String
        else {
          result(FlutterError(code: "BAD_ARGS", message: "Missing path", details: nil))
          return
        }
        SystemActions.openPath(path: path)
        result(nil)

      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
