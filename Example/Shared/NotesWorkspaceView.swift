import CommandPalette
import SwiftUI

/// The app with its palette: ⌘K, or the search button in the toolbar, opens it.
struct DemoRootView: View {
    @ObservedObject var model: NotesModel
    @State private var showsPalette = false

    var body: some View {
        NotesWorkspaceView(model: model) {
            showsPalette = true
        }
        .commandPalette(isPresented: $showsPalette, commands: model.commands, recents: model.recents)
        // Inkwell is a light, paper-colored app.
        .preferredColorScheme(.light)
    }
}

/// Inkwell, a made-up notes app: folders, a list of notes and the open note.
///
/// Built from plain stacks instead of `NavigationSplitView` and `List`, so it looks the same on
/// the Mac and iPad and in a borderless screenshot window.
struct NotesWorkspaceView: View {
    @ObservedObject var model: NotesModel
    let onOpenPalette: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            toolbar
            Divider()
            HStack(spacing: 0) {
                if model.showsSidebar && !model.isFocusMode {
                    sidebar
                        .frame(width: 210)
                    Divider()
                }
                if !model.isFocusMode {
                    noteList
                        .frame(width: 280)
                    Divider()
                }
                editor
            }
        }
        .background {
            Color.workspaceBackground.ignoresSafeArea()
        }
    }

    // MARK: - Toolbar

    private var toolbar: some View {
        HStack(spacing: 12) {
            Image(systemName: "note.text")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.orange)
            Text("Inkwell")
                .font(.headline)

            Spacer()

            Button(action: onOpenPalette) {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                    Text("Search commands")
                    Spacer(minLength: 24)
                    Text("⌘K")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(Color.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 4))
                }
                .font(.callout)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .frame(width: 260)
                .background(Color.primary.opacity(0.05), in: Capsule())
                .overlay(Capsule().strokeBorder(Color.primary.opacity(0.08)))
            }
            .buttonStyle(.plain)

            Spacer()

            Image(systemName: "square.and.pencil")
                .font(.system(size: 16))
                .foregroundStyle(.secondary)
                .frame(width: 70, alignment: .trailing)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
    }

    // MARK: - Sidebar

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 2) {
            sidebarHeader("Folders")
            ForEach(model.folders) { folder in
                Button {
                    model.selectFolder(folder.id)
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: folder.symbol)
                            .frame(width: 20)
                            .foregroundStyle(.orange)
                        Text(folder.name)
                        Spacer()
                        Text("\(model.count(in: folder))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background {
                        if folder.id == model.selectedFolderID {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(Color.primary.opacity(0.08))
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }

            sidebarHeader("Tags")
                .padding(.top, 14)
            ForEach(DemoContent.tags, id: \.self) { tag in
                HStack(spacing: 10) {
                    Image(systemName: "number")
                        .frame(width: 20)
                        .foregroundStyle(.secondary)
                    Text(tag)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
            }
            Spacer()
        }
        .font(.callout)
        .padding(10)
        .frame(maxHeight: .infinity)
        .background(Color.sidebarBackground)
    }

    private func sidebarHeader(_ title: String) -> some View {
        Text(title)
            .font(.caption.weight(.semibold))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 10)
            .padding(.bottom, 4)
    }

    // MARK: - Note list

    private var noteList: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(model.notesInSelectedFolder) { note in
                    Button {
                        model.selectedNoteID = note.id
                    } label: {
                        NoteRow(note: note, isSelected: note.id == model.selectedNoteID)
                    }
                    .buttonStyle(.plain)
                }
                if model.notesInSelectedFolder.isEmpty {
                    Text("No notes")
                        .foregroundStyle(.secondary)
                        .padding(.top, 40)
                }
            }
            .padding(8)
        }
    }

    // MARK: - Editor

    private var editor: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let note = model.selectedNote {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(spacing: 8) {
                            Text(note.date)
                            if let tag = note.tag {
                                Text("#\(tag)")
                                    .foregroundStyle(.orange)
                            }
                            if note.isPinned {
                                Image(systemName: "pin.fill")
                                    .foregroundStyle(.orange)
                            }
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)

                        Text(note.title)
                            .font(.system(size: 30, weight: .bold))

                        ForEach(Array(note.body.enumerated()), id: \.offset) { _, paragraph in
                            Text(paragraph)
                                .font(.system(size: 15))
                                .lineSpacing(4)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        if note.id == "roadmap" {
                            checklist
                        }
                    }
                    .frame(maxWidth: 620, alignment: .leading)
                    .padding(.horizontal, 36)
                    .padding(.vertical, 28)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                Text("No note selected")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            statusBar
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.editorBackground)
    }

    private var checklist: some View {
        VStack(alignment: .leading, spacing: 8) {
            checklistRow("Fuzzy search with highlights", done: true)
            checklistRow("Recent commands", done: true)
            checklistRow("Keyboard navigation", done: true)
            checklistRow("Offline sync", done: false)
        }
        .font(.system(size: 15))
    }

    private func checklistRow(_ title: String, done: Bool) -> some View {
        HStack(spacing: 10) {
            Image(systemName: done ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(done ? Color.orange : Color.secondary)
            Text(title)
                .strikethrough(done, color: .secondary)
                .foregroundStyle(done ? Color.secondary : Color.primary)
        }
    }

    private var statusBar: some View {
        HStack(spacing: 6) {
            if let action = model.lastAction {
                Image(systemName: "command")
                Text("Ran “\(action)”")
            } else {
                Text("Press ⌘K for commands")
            }
            Spacer()
            Text("\(model.notes.count) notes")
        }
        .font(.caption)
        .foregroundStyle(.secondary)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .overlay(alignment: .top) { Divider() }
    }
}

/// A note in the list.
private struct NoteRow: View {
    let note: Note
    let isSelected: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                if note.isPinned {
                    Image(systemName: "pin.fill")
                        .font(.caption2)
                        .foregroundStyle(.orange)
                }
                Text(note.title)
                    .font(.system(size: 14, weight: .semibold))
                    .lineLimit(1)
            }
            HStack(spacing: 6) {
                Text(note.date)
                    .foregroundStyle(Color.primary.opacity(0.7))
                Text(note.preview)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .font(.caption)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(isSelected ? Color.orange.opacity(0.18) : Color.clear)
        }
        .contentShape(Rectangle())
    }
}

extension Color {
    /// Light, warm paper colors; the screenshots are always light.
    static let workspaceBackground = Color(red: 0.975, green: 0.97, blue: 0.96)
    static let sidebarBackground = Color(red: 0.94, green: 0.93, blue: 0.915)
    static let editorBackground = Color(red: 0.995, green: 0.99, blue: 0.985)
}
