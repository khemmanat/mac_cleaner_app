import Foundation
import Cocoa
import FlutterMacOS

enum SystemActions {

  static func moveToTrash(paths: [String], result: FlutterResult) {
    let fm = FileManager.default
    var moved = 0

    for p in paths {
      let url = URL(fileURLWithPath: p)
      do {
        _ = try fm.trashItem(at: url, resultingItemURL: nil)
        moved += 1
      } catch {
        // ignore per-item error
      }
    }
    result(moved)
  }

  static func revealInFinder(path: String) {
    NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: path)])
  }

  static func openPath(path: String) {
    NSWorkspace.shared.open(URL(fileURLWithPath: path))
  }
}
