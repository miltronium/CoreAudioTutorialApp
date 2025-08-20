import SwiftUI
import SwiftData
import UniformTypeIdentifiers

// MARK: - Session List View
struct SessionListView: View {
    let chapter: TutorialChapter
    @Binding var selectedSession: LearningSession?
    @Environment(\.modelContext) private var modelContext
    @State private var showingNewSessionSheet = false
    
    var sessions: [LearningSession] {
        chapter.sessions?.sorted { $0.sessionNumber < $1.sessionNumber } ?? []
    }
    
    var body: some View {
        List(sessions, selection: $selectedSession) { session in
            NavigationLink(value: session) {
                SessionRowView(session: session)
            }
        }
        .navigationTitle("Chapter \(chapter.chapterNumber)")
        .navigationSubtitle(chapter.title)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Add Session", systemImage: "plus") {
                    showingNewSessionSheet = true
                }
            }
        }
        .sheet(isPresented: $showingNewSessionSheet) {
            NewSessionView(chapter: chapter)
        }
        .overlay {
            if sessions.isEmpty {
                ContentUnavailableView(
                    "No Sessions",
                    systemImage: "tray",
                    description: Text("Add a session to begin tracking your progress")
                )
            }
        }
    }
}

// MARK: - Session Row View
struct SessionRowView: View {
    let session: LearningSession
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("Session \(session.sessionNumber)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Image(systemName: session.implementationStage.icon)
                    .foregroundColor(Color(session.implementationStage.color))
                
                if session.isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                }
            }
            
            Text(session.title)
                .font(.headline)
                .lineLimit(2)
            
            if !session.focus.isEmpty {
                Text(session.focus)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            
            HStack {
                if session.timeSpent > 0 {
                    Label("\(formatTimeInterval(session.timeSpent))", systemImage: "clock")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if let noteCount = session.notes?.count, noteCount > 0 {
                    Label("\(noteCount)", systemImage: "note.text")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                
                if let snippetCount = session.codeSnippets?.count, snippetCount > 0 {
                    Label("\(snippetCount)", systemImage: "chevron.left.forwardslash.chevron.right")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 2)
    }
    
    private func formatTimeInterval(_ interval: TimeInterval) -> String {
        let hours = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

// MARK: - Session Detail View
struct SessionDetailView: View {
    let session: LearningSession
    @Environment(\.modelContext) private var modelContext
    @State private var selectedTab = 0
    @State private var showingTimerSheet = false
    @State private var showingNotesSheet = false
    @State private var showingCodeSheet = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Session Header
            SessionHeaderView(session: session)
                .padding()
                .background(Color(NSColor.controlBackgroundColor))
            
            // Tab View
            TabView(selection: $selectedTab) {
                SessionOverviewTab(session: session)
                    .tabItem {
                        Label("Overview", systemImage: "info.circle")
                    }
                    .tag(0)
                
                SessionNotesTab(session: session)
                    .tabItem {
                        Label("Notes", systemImage: "note.text")
                    }
                    .tag(1)
                
                SessionCodeTab(session: session)
                    .tabItem {
                        Label("Code", systemImage: "chevron.left.forwardslash.chevron.right")
                    }
                    .tag(2)
                
                SessionResourcesTab(session: session)
                    .tabItem {
                        Label("Resources", systemImage: "folder")
                    }
                    .tag(3)
            }
        }
        .navigationTitle(session.title)
        .toolbar {
            ToolbarItemGroup {
                Button("Timer", systemImage: "timer") {
                    showingTimerSheet = true
                }
                
                Button("Add Note", systemImage: "note.text.badge.plus") {
                    showingNotesSheet = true
                }
                
                Button("Add Code", systemImage: "plus.square.on.square") {
                    showingCodeSheet = true
                }
            }
        }
        .sheet(isPresented: $showingTimerSheet) {
            SessionTimerView(session: session)
        }
        .sheet(isPresented: $showingNotesSheet) {
            NewNoteView(session: session)
        }
        .sheet(isPresented: $showingCodeSheet) {
            NewCodeSnippetView(session: session)
        }
    }
}

// MARK: - Session Header View
struct SessionHeaderView: View {
    let session: LearningSession
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Session \(session.sessionNumber)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(session.title)
                        .font(.title2)
                        .fontWeight(.bold)
                }
                
                Spacer()
                
                HStack(spacing: 16) {
                    VStack(alignment: .trailing) {
                        Text("Stage")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Label(session.implementationStage.rawValue, systemImage: session.implementationStage.icon)
                            .foregroundColor(Color(session.implementationStage.color))
                    }
                    
                    if session.isCompleted {
                        VStack(alignment: .trailing) {
                            Text("Status")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Label("Completed", systemImage: "checkmark.circle.fill")
                                .foregroundColor(.green)
                        }
                    }
                }
            }
            
            if !session.focus.isEmpty {
                Text(session.focus)
                    .font(.callout)
                    .foregroundColor(.secondary)
            }
        }
    }
}

// MARK: - Session Overview Tab
struct SessionOverviewTab: View {
    let session: LearningSession
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Objectives
                if !session.objectives.isEmpty {
                    SectionContainer(title: "Learning Objectives", icon: "target") {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(session.objectives, id: \.self) { objective in
                                HStack(alignment: .top) {
                                    Image(systemName: "checkmark.circle")
                                        .foregroundColor(.blue)
                                        .font(.caption)
                                    Text(objective)
                                        .font(.body)
                                }
                            }
                        }
                    }
                }
                
                // Deliverables
                if !session.deliverables.isEmpty {
                    SectionContainer(title: "Deliverables", icon: "shippingbox") {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(session.deliverables, id: \.self) { deliverable in
                                HStack(alignment: .top) {
                                    Image(systemName: "doc.badge.arrow.up")
                                        .foregroundColor(.green)
                                        .font(.caption)
                                    Text(deliverable)
                                        .font(.body)
                                }
                            }
                        }
                    }
                }
                
                // Challenges
                if !session.challenges.isEmpty {
                    SectionContainer(title: "Your Turn Challenges", icon: "flag.checkered") {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(session.challenges, id: \.self) { challenge in
                                HStack(alignment: .top) {
                                    Image(systemName: "star")
                                        .foregroundColor(.orange)
                                        .font(.caption)
                                    Text(challenge)
                                        .font(.body)
                                }
                            }
                        }
                    }
                }
                
                // Time Tracking
                SectionContainer(title: "Time Tracking", icon: "clock") {
                    VStack(alignment: .leading, spacing: 8) {
                        if let startTime = session.startTime {
                            HStack {
                                Text("Started:")
                                    .foregroundColor(.secondary)
                                Text(startTime.formatted())
                            }
                        }
                        
                        if let endTime = session.endTime {
                            HStack {
                                Text("Completed:")
                                    .foregroundColor(.secondary)
                                Text(endTime.formatted())
                            }
                        }
                        
                        HStack {
                            Text("Total Time:")
                                .foregroundColor(.secondary)
                            Text(formatTimeInterval(session.timeSpent))
                                .fontWeight(.semibold)
                        }
                    }
                }
            }
            .padding()
        }
    }
    
    private func formatTimeInterval(_ interval: TimeInterval) -> String {
        let hours = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60
        
        if hours > 0 {
            return "\(hours) hours, \(minutes) minutes"
        } else {
            return "\(minutes) minutes"
        }
    }
}

// MARK: - Session Notes Tab
struct SessionNotesTab: View {
    let session: LearningSession
    @State private var selectedNote: DocumentNote?
    @State private var searchText = ""
    
    var notes: [DocumentNote] {
        let allNotes = session.notes ?? []
        if searchText.isEmpty {
            return allNotes
        }
        return allNotes.filter { note in
            note.title.localizedCaseInsensitiveContains(searchText) ||
            note.content.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        NavigationSplitView {
            List(notes, selection: $selectedNote) { note in
                NavigationLink(value: note) {
                    NoteRowView(note: note)
                }
            }
            .searchable(text: $searchText)
            .navigationTitle("Notes")
            .overlay {
                if notes.isEmpty && !searchText.isEmpty {
                    ContentUnavailableView.search
                } else if notes.isEmpty {
                    ContentUnavailableView(
                        "No Notes",
                        systemImage: "note.text",
                        description: Text("Add notes to track your learning")
                    )
                }
            }
        } detail: {
            if let note = selectedNote {
                NoteDetailView(note: note)
            } else {
                Text("Select a note")
                    .foregroundColor(.secondary)
            }
        }
    }
}

// MARK: - Note Row View
struct NoteRowView: View {
    let note: DocumentNote
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: note.category.icon)
                    .foregroundColor(.blue)
                    .font(.caption)
                
                Text(note.title)
                    .font(.headline)
                    .lineLimit(1)
                
                Spacer()
                
                if note.isStarred {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                        .font(.caption)
                }
            }
            
            Text(note.content)
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(2)
            
            HStack {
                Text(note.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if !note.tags.isEmpty {
                    HStack(spacing: 4) {
                        ForEach(note.tags.prefix(3), id: \.self) { tag in
                            Text(tag)
                                .font(.caption2)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.blue.opacity(0.2))
                                .cornerRadius(4)
                        }
                    }
                }
            }
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Note Detail View
struct NoteDetailView: View {
    let note: DocumentNote
    @State private var isEditing = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Header
                HStack {
                    VStack(alignment: .leading) {
                        Text(note.title)
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        HStack {
                            Label(note.category.rawValue, systemImage: note.category.icon)
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            Text("•")
                                .foregroundColor(.secondary)
                            
                            Text(note.createdAt.formatted())
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Spacer()
                    
                    Button("Edit", systemImage: "pencil") {
                        isEditing = true
                    }
                }
                
                Divider()
                
                // Content
                Text(note.content)
                    .font(.body)
                    .textSelection(.enabled)
                
                // Tags
                if !note.tags.isEmpty {
                    Divider()
                    
                    HStack {
                        Image(systemName: "tag")
                            .foregroundColor(.secondary)
                        
                        ForEach(note.tags, id: \.self) { tag in
                            Text(tag)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.blue.opacity(0.2))
                                .cornerRadius(6)
                        }
                    }
                }
            }
            .padding()
        }
        .sheet(isPresented: $isEditing) {
            EditNoteView(note: note)
        }
    }
}

// MARK: - Session Code Tab
struct SessionCodeTab: View {
    let session: LearningSession
    @State private var selectedSnippet: CodeSnippet?
    @State private var selectedLanguage: ProgrammingLanguage?
    
    var snippets: [CodeSnippet] {
        let allSnippets = session.codeSnippets ?? []
        if let language = selectedLanguage {
            return allSnippets.filter { $0.language == language }
        }
        return allSnippets
    }
    
    var body: some View {
        NavigationSplitView {
            VStack {
                // Language Filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        FilterChip(
                            title: "All",
                            isSelected: selectedLanguage == nil,
                            action: { selectedLanguage = nil }
                        )
                        
                        ForEach(ProgrammingLanguage.allCases, id: \.self) { language in
                            FilterChip(
                                title: language.rawValue,
                                isSelected: selectedLanguage == language,
                                action: { selectedLanguage = language }
                            )
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical, 8)
                
                List(snippets, selection: $selectedSnippet) { snippet in
                    NavigationLink(value: snippet) {
                        CodeSnippetRowView(snippet: snippet)
                    }
                }
            }
            .navigationTitle("Code Snippets")
            .overlay {
                if snippets.isEmpty {
                    ContentUnavailableView(
                        "No Code Snippets",
                        systemImage: "chevron.left.forwardslash.chevron.right",
                        description: Text("Add code snippets to track implementations")
                    )
                }
            }
        } detail: {
            if let snippet = selectedSnippet {
                CodeSnippetDetailView(snippet: snippet)
            } else {
                Text("Select a code snippet")
                    .foregroundColor(.secondary)
            }
        }
    }
}

// MARK: - Code Snippet Row View
struct CodeSnippetRowView: View {
    let snippet: CodeSnippet
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: snippet.language.icon)
                    .foregroundColor(.blue)
                
                Text(snippet.title)
                    .font(.headline)
                    .lineLimit(1)
                
                Spacer()
                
                if snippet.isWorking {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.caption)
                } else if !snippet.errorMessages.isEmpty {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                        .font(.caption)
                }
            }
            
            Text(snippet.language.rawValue)
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Color.blue.opacity(0.2))
                .cornerRadius(4)
            
            if !snippet.explanation.isEmpty {
                Text(snippet.explanation)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Code Snippet Detail View
struct CodeSnippetDetailView: View {
    let snippet: CodeSnippet
    @State private var isEditing = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Header
                HStack {
                    VStack(alignment: .leading) {
                        Text(snippet.title)
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        HStack {
                            Label(snippet.language.rawValue, systemImage: snippet.language.icon)
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            if snippet.isWorking {
                                Label("Working", systemImage: "checkmark.circle.fill")
                                    .font(.caption)
                                    .foregroundColor(.green)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    Button("Edit", systemImage: "pencil") {
                        isEditing = true
                    }
                }
                
                // Code
                GroupBox {
                    ScrollView(.horizontal, showsIndicators: true) {
                        Text(snippet.code)
                            .font(.system(.body, design: .monospaced))
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                
                // Explanation
                if !snippet.explanation.isEmpty {
                    GroupBox("Explanation") {
                        Text(snippet.explanation)
                            .font(.body)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                
                // Errors
                if !snippet.errorMessages.isEmpty {
                    GroupBox("Errors") {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(snippet.errorMessages, id: \.self) { error in
                                HStack(alignment: .top) {
                                    Image(systemName: "exclamationmark.triangle")
                                        .foregroundColor(.orange)
                                        .font(.caption)
                                    Text(error)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .padding()
        }
        .sheet(isPresented: $isEditing) {
            EditCodeSnippetView(snippet: snippet)
        }
    }
}

// MARK: - Session Resources Tab
struct SessionResourcesTab: View {
    let session: LearningSession
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Resources")
                    .font(.title2)
                    .fontWeight(.bold)
                    .padding(.horizontal)
                
                Text("Resource management coming soon...")
                    .foregroundColor(.secondary)
                    .padding()
            }
        }
    }
}

// MARK: - Supporting Views

struct SectionContainer<Content: View>: View {
    let title: String
    let icon: String
    let content: Content
    
    init(title: String, icon: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.icon = icon
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon)
                .font(.headline)
            
            content
                .padding()
                .background(Color(NSColor.controlBackgroundColor))
                .cornerRadius(8)
        }
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.blue : Color.gray.opacity(0.2))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Sheet Views

struct NewSessionView: View {
    let chapter: TutorialChapter
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var sessionNumber = ""
    @State private var title = ""
    @State private var focus = ""
    @State private var implementationStage: ImplementationStage = .analysis
    
    var body: some View {
        NavigationView {
            Form {
                Section("Session Information") {
                    TextField("Session Number (e.g., 1.1)", text: $sessionNumber)
                    TextField("Title", text: $title)
                    TextField("Focus Area", text: $focus)
                    
                    Picker("Implementation Stage", selection: $implementationStage) {
                        ForEach(ImplementationStage.allCases, id: \.self) { stage in
                            Label(stage.rawValue, systemImage: stage.icon)
                                .tag(stage)
                        }
                    }
                }
            }
            .navigationTitle("New Session")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") { createSession() }
                        .disabled(sessionNumber.isEmpty || title.isEmpty)
                }
            }
        }
        .frame(minWidth: 400, minHeight: 300)
    }
    
    private func createSession() {
        let session = LearningSession(
            sessionNumber: sessionNumber,
            title: title,
            focus: focus,
            implementationStage: implementationStage
        )
        
        session.chapter = chapter
        if chapter.sessions == nil {
            chapter.sessions = []
        }
        chapter.sessions?.append(session)
        
        modelContext.insert(session)
        try? modelContext.save()
        dismiss()
    }
}

struct NewNoteView: View {
    let session: LearningSession
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var title = ""
    @State private var content = ""
    @State private var category: NoteCategory = .general
    @State private var tags = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("Note Information") {
                    TextField("Title", text: $title)
                    
                    Picker("Category", selection: $category) {
                        ForEach(NoteCategory.allCases, id: \.self) { cat in
                            Label(cat.rawValue, systemImage: cat.icon)
                                .tag(cat)
                        }
                    }
                    
                    TextField("Tags (comma separated)", text: $tags)
                }
                
                Section("Content") {
                    TextEditor(text: $content)
                        .frame(minHeight: 200)
                }
            }
            .navigationTitle("New Note")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") { createNote() }
                        .disabled(title.isEmpty)
                }
            }
        }
        .frame(minWidth: 500, minHeight: 400)
    }
    
    private func createNote() {
        let note = DocumentNote(
            title: title,
            content: content,
            category: category
        )
        
        note.tags = tags.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        note.session = session
        
        if session.notes == nil {
            session.notes = []
        }
        session.notes?.append(note)
        
        modelContext.insert(note)
        try? modelContext.save()
        dismiss()
    }
}

struct NewCodeSnippetView: View {
    let session: LearningSession
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var title = ""
    @State private var code = ""
    @State private var language: ProgrammingLanguage = .swift
    @State private var explanation = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("Snippet Information") {
                    TextField("Title", text: $title)
                    
                    Picker("Language", selection: $language) {
                        ForEach(ProgrammingLanguage.allCases, id: \.self) { lang in
                            Label(lang.rawValue, systemImage: lang.icon)
                                .tag(lang)
                        }
                    }
                }
                
                Section("Code") {
                    TextEditor(text: $code)
                        .font(.system(.body, design: .monospaced))
                        .frame(minHeight: 200)
                }
                
                Section("Explanation") {
                    TextEditor(text: $explanation)
                        .frame(minHeight: 100)
                }
            }
            .navigationTitle("New Code Snippet")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") { createSnippet() }
                        .disabled(title.isEmpty || code.isEmpty)
                }
            }
        }
        .frame(minWidth: 600, minHeight: 500)
    }
    
    private func createSnippet() {
        let snippet = CodeSnippet(
            title: title,
            code: code,
            language: language,
            explanation: explanation
        )
        
        snippet.session = session
        
        if session.codeSnippets == nil {
            session.codeSnippets = []
        }
        session.codeSnippets?.append(snippet)
        
        modelContext.insert(snippet)
        try? modelContext.save()
        dismiss()
    }
}

struct EditNoteView: View {
    let note: DocumentNote
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var title: String
    @State private var content: String
    @State private var category: NoteCategory
    @State private var tags: String
    
    init(note: DocumentNote) {
        self.note = note
        _title = State(initialValue: note.title)
        _content = State(initialValue: note.content)
        _category = State(initialValue: note.category)
        _tags = State(initialValue: note.tags.joined(separator: ", "))
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Note Information") {
                    TextField("Title", text: $title)
                    
                    Picker("Category", selection: $category) {
                        ForEach(NoteCategory.allCases, id: \.self) { cat in
                            Label(cat.rawValue, systemImage: cat.icon)
                                .tag(cat)
                        }
                    }
                    
                    TextField("Tags (comma separated)", text: $tags)
                }
                
                Section("Content") {
                    TextEditor(text: $content)
                        .frame(minHeight: 200)
                }
            }
            .navigationTitle("Edit Note")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveChanges() }
                }
            }
        }
        .frame(minWidth: 500, minHeight: 400)
    }
    
    private func saveChanges() {
        note.title = title
        note.content = content
        note.category = category
        note.tags = tags.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        note.modifiedAt = Date()
        note.lastModifiedDate = Date()
        
        try? modelContext.save()
        dismiss()
    }
}

struct EditCodeSnippetView: View {
    let snippet: CodeSnippet
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var title: String
    @State private var code: String
    @State private var language: ProgrammingLanguage
    @State private var explanation: String
    @State private var isWorking: Bool
    
    init(snippet: CodeSnippet) {
        self.snippet = snippet
        _title = State(initialValue: snippet.title)
        _code = State(initialValue: snippet.code)
        _language = State(initialValue: snippet.language)
        _explanation = State(initialValue: snippet.explanation)
        _isWorking = State(initialValue: snippet.isWorking)
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Snippet Information") {
                    TextField("Title", text: $title)
                    
                    Picker("Language", selection: $language) {
                        ForEach(ProgrammingLanguage.allCases, id: \.self) { lang in
                            Label(lang.rawValue, systemImage: lang.icon)
                                .tag(lang)
                        }
                    }
                    
                    Toggle("Working Code", isOn: $isWorking)
                }
                
                Section("Code") {
                    TextEditor(text: $code)
                        .font(.system(.body, design: .monospaced))
                        .frame(minHeight: 200)
                }
                
                Section("Explanation") {
                    TextEditor(text: $explanation)
                        .frame(minHeight: 100)
                }
            }
            .navigationTitle("Edit Code Snippet")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveChanges() }
                }
            }
        }
        .frame(minWidth: 600, minHeight: 500)
    }
    
    private func saveChanges() {
        snippet.title = title
        snippet.code = code
        snippet.language = language
        snippet.explanation = explanation
        snippet.isWorking = isWorking
        snippet.modifiedAt = Date()
        
        try? modelContext.save()
        dismiss()
    }
}

struct SessionTimerView: View {
    let session: LearningSession
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var isRunning = false
    @State private var elapsedTime: TimeInterval = 0
    @State private var timer: Timer?
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Session Timer")
                .font(.title2)
                .fontWeight(.bold)
            
            Text(formatTime(elapsedTime))
                .font(.system(size: 48, design: .monospaced))
                .fontWeight(.medium)
            
            HStack(spacing: 20) {
                Button(isRunning ? "Pause" : "Start") {
                    toggleTimer()
                }
                .controlSize(.large)
                
                Button("Reset") {
                    resetTimer()
                }
                .controlSize(.large)
                .disabled(elapsedTime == 0)
                
                Button("Save & Close") {
                    saveTime()
                }
                .controlSize(.large)
            }
        }
        .padding(40)
        .frame(minWidth: 400)
        .onAppear {
            elapsedTime = session.timeSpent
        }
        .onDisappear {
            timer?.invalidate()
        }
    }
    
    private func toggleTimer() {
        isRunning.toggle()
        
        if isRunning {
            session.startTime = session.startTime ?? Date()
            timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
                elapsedTime += 1
            }
        } else {
            timer?.invalidate()
            timer = nil
        }
    }
    
    private func resetTimer() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        elapsedTime = 0
    }
    
    private func saveTime() {
        if isRunning {
            timer?.invalidate()
            session.endTime = Date()
        }
        
        session.timeSpent = elapsedTime
        try? modelContext.save()
        dismiss()
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = (Int(time) % 3600) / 60
        let seconds = Int(time) % 60
        
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
}
