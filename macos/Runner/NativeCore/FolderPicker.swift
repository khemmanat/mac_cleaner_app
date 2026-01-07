import Cocoa
import FlutterMacOS

enum FolderPicker {
  static func pickFolder(result: @escaping FlutterResult) {
    DispatchQueue.main.async {
      let panel = NSOpenPanel()
      panel.title = "Choose a folder to scan"
      panel.prompt = "Choose"
      panel.canChooseFiles = false
      panel.canChooseDirectories = true
      panel.allowsMultipleSelection = false
      panel.resolvesAliases = true

      let response = panel.runModal()
      if response == .OK, let url = panel.url {
        result(url.path)
      } else {
        result(nil) // cancelled
      }
    }
  }
}
