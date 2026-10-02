import CommandPalette
import Foundation

/// The state of Inkwell, the example notes app, and every command its palette offers.
@MainActor
final class NotesModel: ObservableObject {
    /// The app's model; recent commands are kept in `UserDefaults`.
    static let shared = NotesModel(recents: RecentCommandsStore())

    /// A model for screenshots: recent commands are fixed and never saved.
    static func screenshot() -> NotesModel {
        NotesModel(recents: RecentCommandsStore(storage: InMemoryRecentCommandsStorage(DemoContent.screenshotRecents)))
    }

    @Published var folders = DemoContent.folders
    @Published var notes = DemoContent.notes
    @Published var selectedFolderID = "projects"
    @Published var selectedNoteID: String? = "roadmap"
    @Published var showsSidebar = true
    @Published var isFocusMode = false
    @Published var sortsNewestFirst = true
    /// The last command that ran, shown in the status bar.
    @Published var lastAction: String?

    let recents: RecentCommandsStore
    private var untitledCount = 0

    init(recents: RecentCommandsStore) {
        self.recents = recents
    }

    var notesInSelectedFolder: [Note] {
        let inFolder = notes.filter { $0.folderID == selectedFolderID }
        let pinned = inFolder.filter(\.isPinned)
        let others = inFolder.filter { !$0.isPinned }
        return pinned + (sortsNewestFirst ? others : others.reversed())
    }

    var selectedNote: Note? {
        notes.first { $0.id == selectedNoteID }
    }

    func count(in folder: Folder) -> Int {
        notes.filter { $0.folderID == folder.id }.count
    }

    // MARK: - Commands

    /// Every command of the palette, in the order it lists them with an empty search field.
    var commands: [Command] {
        [
            // Notes
            Command("New Note", id: "new-note", subtitle: "Start a blank note in this folder", section: "Notes",
                    symbol: "square.and.pencil", keywords: ["create", "add", "compose"], shortcut: CommandShortcut("⌘N")) {
                self.newNote(title: "Untitled")
            },
            Command("New Checklist", id: "new-checklist", subtitle: "A note with checkboxes", section: "Notes",
                    symbol: "checklist", keywords: ["todo", "task"], shortcut: CommandShortcut("⇧⌘L")) {
                self.newNote(title: "Checklist")
            },
            Command("Duplicate Note", id: "duplicate-note", section: "Notes",
                    symbol: "plus.square.on.square", keywords: ["copy", "clone"], shortcut: CommandShortcut("⌘D")) {
                self.duplicateNote()
            },
            Command("Pin Note", id: "pin-note", subtitle: "Keep it at the top of the list", section: "Notes",
                    symbol: "pin", keywords: ["favorite", "star"], shortcut: CommandShortcut("⌥⌘P")) {
                self.togglePin()
            },
            Command("Move to Folder…", id: "move-note", section: "Notes",
                    symbol: "folder", keywords: ["file"], shortcut: CommandShortcut("⌃⌘M")) {
                self.report("Move to Folder…")
            },
            Command("Delete Note", id: "delete-note", section: "Notes",
                    symbol: "trash", keywords: ["remove", "trash"], shortcut: CommandShortcut("⌘⌫")) {
                self.deleteNote()
            },

            // Folders
            Command("New Folder", id: "new-folder", subtitle: "Group notes by project", section: "Folders",
                    symbol: "folder.badge.plus", keywords: ["create", "group"], shortcut: CommandShortcut("⇧⌘N")) {
                self.newFolder()
            },
            Command("Rename Folder", id: "rename-folder", section: "Folders", symbol: "pencil") {
                self.report("Rename Folder")
            },

            // Format
            Command("Bold", id: "bold", section: "Format", symbol: "bold", keywords: ["strong"], shortcut: CommandShortcut("⌘B")) {
                self.report("Bold")
            },
            Command("Italic", id: "italic", section: "Format", symbol: "italic", keywords: ["emphasis"], shortcut: CommandShortcut("⌘I")) {
                self.report("Italic")
            },
            Command("Heading", id: "heading", section: "Format", symbol: "textformat.size", keywords: ["title"], shortcut: CommandShortcut("⇧⌘H")) {
                self.report("Heading")
            },
            Command("Insert Web Link", id: "insert-link", section: "Format", symbol: "link", keywords: ["url"], shortcut: CommandShortcut("⌥⌘K")) {
                self.report("Insert Web Link")
            },
            Command("Insert Table", id: "insert-table", section: "Format", symbol: "tablecells", keywords: ["grid"], shortcut: CommandShortcut("⌥⌘T")) {
                self.report("Insert Table")
            },

            // View
            Command("Toggle Sidebar", id: "toggle-sidebar", section: "View", symbol: "sidebar.left", keywords: ["hide", "show"],
                    shortcut: CommandShortcut("⌃⌘S")) {
                self.showsSidebar.toggle()
                self.report("Toggle Sidebar")
            },
            Command("Focus Mode", id: "focus-mode", subtitle: "Hide everything but the note", section: "View",
                    symbol: "rectangle.center.inset.filled", keywords: ["zen", "distraction"], shortcut: CommandShortcut("⇧⌘F")) {
                self.isFocusMode.toggle()
                self.report("Focus Mode")
            },
            Command("Sort by Newest First", id: "sort-newest", section: "View", symbol: "arrow.up.arrow.down", keywords: ["order", "date"]) {
                self.sortsNewestFirst = true
                self.report("Sort by Newest First")
            },
            Command("New Window", id: "new-window", section: "View", symbol: "macwindow.badge.plus", shortcut: CommandShortcut("⌥⌘N")) {
                self.report("New Window")
            },

            // Go
            Command("Go to Inbox", id: "go-inbox", section: "Go", symbol: "tray", shortcut: CommandShortcut("⌘1")) {
                self.selectFolder("inbox")
            },
            Command("Go to Projects", id: "go-projects", section: "Go", symbol: "folder", shortcut: CommandShortcut("⌘2")) {
                self.selectFolder("projects")
            },
            Command("Go to Archive", id: "go-archive", section: "Go", symbol: "archivebox", shortcut: CommandShortcut("⌘5")) {
                self.selectFolder("archive")
            },
            Command("Settings…", id: "settings", section: "Go", symbol: "gearshape", keywords: ["preferences", "options"],
                    shortcut: CommandShortcut("⌘,")) {
                self.report("Settings…")
            },
        ]
    }

    // MARK: - Actions

    func selectFolder(_ id: String) {
        selectedFolderID = id
        selectedNoteID = notesInSelectedFolder.first?.id
        report("Go to \(folders.first { $0.id == id }?.name ?? id)")
    }

    func newNote(title: String) {
        untitledCount += 1
        let note = Note(
            id: "untitled-\(untitledCount)",
            folderID: selectedFolderID,
            title: title,
            date: "Now",
            preview: "No additional text",
            body: []
        )
        notes.insert(note, at: 0)
        selectedNoteID = note.id
        report("New \(title == "Untitled" ? "Note" : title)")
    }

    func duplicateNote() {
        guard let note = selectedNote else { return }
        untitledCount += 1
        let copy = Note(
            id: "copy-\(untitledCount)",
            folderID: note.folderID,
            title: note.title + " copy",
            date: "Now",
            preview: note.preview,
            body: note.body,
            tag: note.tag
        )
        notes.insert(copy, at: 0)
        selectedNoteID = copy.id
        report("Duplicate Note")
    }

    func togglePin() {
        guard let index = notes.firstIndex(where: { $0.id == selectedNoteID }) else { return }
        notes[index].isPinned.toggle()
        report(notes[index].isPinned ? "Pin Note" : "Unpin Note")
    }

    func deleteNote() {
        guard let id = selectedNoteID else { return }
        notes.removeAll { $0.id == id }
        selectedNoteID = notesInSelectedFolder.first?.id
        report("Delete Note")
    }

    func newFolder() {
        untitledCount += 1
        let folder = Folder(id: "folder-\(untitledCount)", name: "New Folder", symbol: "folder")
        folders.append(folder)
        selectedFolderID = folder.id
        selectedNoteID = nil
        report("New Folder")
    }

    private func report(_ action: String) {
        lastAction = action
    }
}
