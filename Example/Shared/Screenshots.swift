import CommandPalette
import SwiftUI

/// Scenes used by CI to capture the README screenshots on the Mac and on iPad.
///
/// Launch with `-screenshot <scene>`; normal launches are unaffected. A `mac-` or `ipad-` prefix is
/// accepted too, so `-screenshot ipad-palette` is the same as `-screenshot palette`.
enum ScreenshotScene: String {
    /// The palette with an empty search field: recent commands, then every section.
    case palette
    /// The palette searching for "new", with highlighted matches and the second result selected.
    case search

    static var current: ScreenshotScene? {
        guard var name = argument(after: "-screenshot") else { return nil }
        for prefix in ["mac-", "ipad-"] where name.hasPrefix(prefix) {
            name.removeFirst(prefix.count)
        }
        return ScreenshotScene(rawValue: name)
    }

    /// Where `-render-screenshot` asks the PNG to be written (Mac only).
    static var renderPath: String? {
        argument(after: "-render-screenshot")
    }

    private static func argument(after flag: String) -> String? {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: flag), arguments.indices.contains(index + 1) else {
            return nil
        }
        return arguments[index + 1]
    }

    /// What is typed in the search field.
    var query: String {
        switch self {
        case .palette: ""
        case .search: "new"
        }
    }

    /// The selected command; the first one when `nil`.
    var selectedCommandID: String? {
        switch self {
        case .palette: nil
        case .search: "new-folder"
        }
    }
}

/// The notes app with the palette open, exactly as ⌘K shows it, but with a fixed query and
/// selection, fixed recent commands and no keyboard focus (no caret, no software keyboard).
struct ScreenshotSceneView: View {
    let scene: ScreenshotScene
    @ObservedObject var model: NotesModel

    var body: some View {
        NotesWorkspaceView(model: model, onOpenPalette: {})
            .commandPalette(isPresented: .constant(true), shortcut: nil) {
                CommandPaletteView(
                    commands: model.commands,
                    recents: model.recents,
                    initialQuery: scene.query,
                    initialSelection: scene.selectedCommandID,
                    autofocus: false
                )
            }
            .environment(\.colorScheme, .light)
    }
}
