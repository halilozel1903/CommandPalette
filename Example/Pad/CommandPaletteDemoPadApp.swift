import CommandPalette
import SwiftUI

@main
struct CommandPaletteDemoPadApp: App {
    /// Screenshot scenes get a model with fixed recent commands that are never saved.
    @StateObject private var model = ScreenshotScene.current == nil ? NotesModel.shared : NotesModel.screenshot()

    var body: some Scene {
        WindowGroup {
            if let scene = ScreenshotScene.current {
                // The palette open with fixed content.
                ScreenshotSceneView(scene: scene, model: model)
            } else {
                // ⌘K with a hardware keyboard, or the search button in the toolbar.
                DemoRootView(model: model)
            }
        }
    }
}
