import Foundation

/// A folder in the sidebar.
struct Folder: Identifiable, Hashable, Sendable {
    let id: String
    var name: String
    var symbol: String
}

/// A note. Dates are fixed strings so screenshots never change.
struct Note: Identifiable, Hashable, Sendable {
    let id: String
    var folderID: String
    var title: String
    var date: String
    var preview: String
    var body: [String]
    var isPinned = false
    var tag: String?
}

/// The made-up content of Inkwell, the example notes app.
enum DemoContent {
    static let folders: [Folder] = [
        Folder(id: "inbox", name: "Inbox", symbol: "tray"),
        Folder(id: "projects", name: "Projects", symbol: "folder"),
        Folder(id: "journal", name: "Journal", symbol: "book.closed"),
        Folder(id: "recipes", name: "Recipes", symbol: "fork.knife"),
        Folder(id: "archive", name: "Archive", symbol: "archivebox"),
    ]

    static let tags = ["work", "ideas", "travel", "reading"]

    static let notes: [Note] = [
        Note(
            id: "roadmap",
            folderID: "projects",
            title: "Q4 roadmap",
            date: "9:41 AM",
            preview: "Ship the command palette, then offline sync.",
            body: [
                "Ship the command palette first: every action in the app should be two keystrokes away. Recent commands at the top, fuzzy search, shortcuts shown next to each command.",
                "Then offline sync. Conflicts are rare, so a last-writer-wins merge per paragraph is enough for version one.",
                "Open questions: do folders need colors, and should the palette search note titles too?",
            ],
            isPinned: true,
            tag: "work"
        ),
        Note(
            id: "launch",
            folderID: "projects",
            title: "Launch checklist",
            date: "Yesterday",
            preview: "Screenshots, release notes, press kit, website update.",
            body: ["Screenshots, release notes, press kit, website update."],
            tag: "work"
        ),
        Note(
            id: "review",
            folderID: "projects",
            title: "Design review notes",
            date: "Tuesday",
            preview: "Bigger hit targets on iPad, calmer sidebar colors.",
            body: ["Bigger hit targets on iPad, calmer sidebar colors."],
            tag: "ideas"
        ),
        Note(
            id: "interview",
            folderID: "projects",
            title: "Interview questions",
            date: "Monday",
            preview: "What would you cut from the product, and why?",
            body: ["What would you cut from the product, and why?"]
        ),
        Note(
            id: "reading",
            folderID: "projects",
            title: "Reading list",
            date: "Sep 24",
            preview: "The Design of Everyday Things, Shape Up, Working in Public.",
            body: ["The Design of Everyday Things, Shape Up, Working in Public."],
            tag: "reading"
        ),
        Note(
            id: "lisbon",
            folderID: "journal",
            title: "Lisbon, day three",
            date: "Sep 20",
            preview: "Tram 28 at sunrise, before the crowds.",
            body: ["Tram 28 at sunrise, before the crowds."],
            tag: "travel"
        ),
        Note(
            id: "bread",
            folderID: "recipes",
            title: "Weeknight focaccia",
            date: "Sep 18",
            preview: "500 g flour, 400 g water, 10 g salt, a long cold rise.",
            body: ["500 g flour, 400 g water, 10 g salt, a long cold rise."]
        ),
        Note(
            id: "ideas",
            folderID: "inbox",
            title: "Ideas",
            date: "Sep 15",
            preview: "A widget that shows the pinned note.",
            body: ["A widget that shows the pinned note."],
            tag: "ideas"
        ),
    ]

    /// The recent commands shown in the screenshots.
    static let screenshotRecents = ["insert-table", "pin-note", "go-archive"]
}
