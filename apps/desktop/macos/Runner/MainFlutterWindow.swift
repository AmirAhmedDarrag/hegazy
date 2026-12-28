import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    // Fills the screen, less the menu bar and the Dock.
    let windowFrame = (self.screen ?? NSScreen.main)?.visibleFrame ?? self.frame
    self.minSize = NSSize(width: 1100, height: 700)
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }
}
