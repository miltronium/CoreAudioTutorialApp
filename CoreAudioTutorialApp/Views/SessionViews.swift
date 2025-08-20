import SwiftUI
import SwiftData
import UniformTypeIdentifiers

#if os(macOS)
import AppKit
#else
import UIKit
#endif

// MARK: - Session List View
struct SessionListView: View {
    let chapter: TutorialChapter
    @Binding var selectedSession: LearningSession?
    @Environment(\.modelContext) private var modelContext
    
    @State private var showingNewSessionSheet = false
    
    var body: some View {
        List(chapter.sessions.sorted { $0.sessionNumber < $1.sessionNumber }, selection: $selectedSession) { session in
            NavigationLink(value: session) {
                SessionRowView(session: session)
            }
        }
        .navigationTitle(chapter.title)
        .navigationSubtitle("Chapter \(chapter.chapterNumber)")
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
        .onAppear {
            setupInitialSessions()
        }
    }
    
    private func setupInitialSessions() {
        if chapter.sessions.isEmpty {
            createInitialSessions()
        }
    }
    
    private func createInitialSessions() {
        let sessionTitles = [
            "Book Example Analysis",
            "Implementation & Enhancement",
            "AI/ML Integration"
        ]
        
        for (index, title) in sessionTitles.enumerated() {
            let session = LearningSession(
                sessionNumber: index + 1,
                title: title
            )
            session.chapter = chapter
            modelContext.insert(session)
        }
        
        try? modelContext.save()
    }
}

// MARK: - File Upload View
struct FileUploadView: View {
    let session: LearningSession
    
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var fileDescription = ""
    @State private var tags = ""
    @State private var showingFilePicker = false
    @State private var pastedContent = ""
    @State private var pasteTitle = ""
    @State private var pasteType = "text"
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Add Files & Content")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("Done") {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            
            ScrollView {
                VStack(spacing: 20) {
                    // File Picker Section
                    VStack(spacing: 15) {
                        Text("Upload Files")
                            .font(.headline)
                        
                        VStack(spacing: 15) {
                            Image(systemName: "doc.badge.plus")
                                .font(.system(size: 50))
                                .foregroundColor(.secondary)
                            
                            VStack(spacing: 5) {
                                Text("Choose Files to Upload")
                                    .font(.title3)
                                    .fontWeight(.medium)
                                
                                Text("Audio files, code, PDFs, images, text files")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Button("Choose Files") {
                                showingFilePicker = true
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 200)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.gray.opacity(0.05))
                                .stroke(Color.gray.opacity(0.3), lineWidth: 2)
                                .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [5]))
                        )
                    }
                    
                    Divider()
                    
                    // Paste Content Area
                    VStack(spacing: 15) {
                        Text("Paste Content")
                            .font(.headline)
                        
                        VStack(spacing: 12) {
                            TextField("Content Title", text: $pasteTitle)
                                .textFieldStyle(.roundedBorder)
                            
                            HStack {
                                Text("Type:")
                                Picker("Content Type", selection: $pasteType) {
                                    Text("Text/Notes").tag("text")
                                    Text("Code").tag("code")
                                    Text("URL/Link").tag("url")
                                }
                                .pickerStyle(.segmented)
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Content")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    
                                    Spacer()
                                    
                                    Button("Paste") {
                                        pastedContent = getClipboardContent()
                                    }
                                    .font(.caption)
                                    .foregroundColor(.blue)
                                }
                                
                                TextEditor(text: $pastedContent)
                                    .font(.system(.body, design: pasteType == "code" ? .monospaced : .default))
                                    .frame(minHeight: 150)
                                    .padding(8)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(Color.gray.opacity(0.05))
                                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                    )
                            }
                            
                            Button("Save Content") {
                                savePastedContent()
                            }
                            .disabled(pasteTitle.isEmpty || pastedContent.isEmpty)
                            .buttonStyle(.borderedProminent)
                        }
                    }
                    
                    // File metadata section
                    VStack(spacing: 12) {
                        Text("File Information (Optional)")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        
                        TextField("Description", text: $fileDescription, axis: .vertical)
                            .textFieldStyle(.roundedBorder)
                            .lineLimit(2...4)
                        
                        TextField("Tags (comma separated)", text: $tags)
                            .textFieldStyle(.roundedBorder)
                    }
                }
                .padding()
            }
        }
        .frame(minWidth: 600, minHeight: 500)
        #if os(macOS)
        .frame(idealWidth: 700, idealHeight: 600)
        #endif
        .fileImporter(
            isPresented: $showingFilePicker,
            allowedContentTypes: [.item],
            allowsMultipleSelection: true
        ) { result in
            handleFileSelection(result)
        }
    }
    
    private func handleFileSelection(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            for url in urls {
                saveFile(from: url)
            }
        case .failure(let error):
            print("File selection failed: \(error)")
        }
    }
    
    private func saveFile(from url: URL) {
        guard url.startAccessingSecurityScopedResource() else { return }
        defer { url.stopAccessingSecurityScopedResource() }
        
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let tutorialFilesPath = documentsPath.appendingPathComponent("TutorialFiles")
        
        // Create directory if it doesn't exist
        try? FileManager.default.createDirectory(at: tutorialFilesPath, withIntermediateDirectories: true)
        
        let fileName = "\(UUID().uuidString)_\(url.lastPathComponent)"
        let destinationURL = tutorialFilesPath.appendingPathComponent(fileName)
        
        do {
            try FileManager.default.copyItem(at: url, to: destinationURL)
            
            let fileSize = try FileManager.default.attributesOfItem(atPath: destinationURL.path)[.size] as? Int64 ?? 0
            let fileType = determineFileType(from: url)
            
            let tutorialFile = TutorialFile(
                fileName: fileName,
                originalFileName: url.lastPathComponent,
                fileType: fileType,
                filePath: "TutorialFiles/\(fileName)",
                fileSize: fileSize
            )
            
            tutorialFile.session = session
            tutorialFile.fileDescription = fileDescription
            
            // Parse tags
            let tagArray = tags.split(separator: ",")
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }
            tutorialFile.tags = tagArray
            
            modelContext.insert(tutorialFile)
            try modelContext.save()
            
            print("File saved: \(url.lastPathComponent)")
            
        } catch {
            print("Failed to save file: \(error)")
        }
    }
    
    private func savePastedContent() {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let tutorialFilesPath = documentsPath.appendingPathComponent("TutorialFiles")
        
        // Create directory if it doesn't exist
        try? FileManager.default.createDirectory(at: tutorialFilesPath, withIntermediateDirectories: true)
        
        let fileName = "\(UUID().uuidString)_\(pasteTitle.replacingOccurrences(of: " ", with: "_")).\(pasteType == "code" ? "txt" : "md")"
        let destinationURL = tutorialFilesPath.appendingPathComponent(fileName)
        
        do {
            try pastedContent.write(to: destinationURL, atomically: true, encoding: .utf8)
            
            let fileSize = try FileManager.default.attributesOfItem(atPath: destinationURL.path)[.size] as? Int64 ?? 0
            
            let tutorialFile = TutorialFile(
                fileName: fileName,
                originalFileName: pasteTitle,
                fileType: pasteType,
                filePath: "TutorialFiles/\(fileName)",
                fileSize: fileSize
            )
            
            tutorialFile.session = session
            tutorialFile.fileDescription = "Pasted content: \(pasteType)"
            
            modelContext.insert(tutorialFile)
            try modelContext.save()
            
            // Clear fields
            pasteTitle = ""
            pastedContent = ""
            
            print("Pasted content saved as file")
            
        } catch {
            print("Failed to save pasted content: \(error)")
        }
    }
    
    private func determineFileType(from url: URL) -> String {
        let pathExtension = url.pathExtension.lowercased()
        
        switch pathExtension {
        case "wav", "mp3", "aiff", "m4a", "flac", "ogg":
            return "audio"
        case "c", "cpp", "cc", "cxx", "h", "hpp", "m", "mm", "swift", "py", "js", "ts":
            return "code"
        case "pdf":
            return "pdf"
        case "jpg", "jpeg", "png", "gif", "bmp", "tiff":
            return "image"
        case "txt", "md", "rtf":
            return "text"
        default:
            return "unknown"
        }
    }
    
    private func getClipboardContent() -> String {
        #if os(macOS)
        return NSPasteboard.general.string(forType: .string) ?? ""
        #else
        return UIPasteboard.general.string ?? ""
        #endif
    }
}

// MARK: - Session Row
struct SessionRowView: View {
    let session: LearningSession
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("Session \(session.sessionNumber)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if session.isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                } else if session.startTime != nil {
                    Image(systemName: "play.circle.fill")
                        .foregroundColor(.orange)
                }
            }
            
            Text(session.title)
                .font(.headline)
                .lineLimit(2)
            
            if !session.languagesFocused.isEmpty {
                HStack {
                    ForEach(session.languagesFocused, id: \.self) { language in
                        Text(language)
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.2))
                            .cornerRadius(4)
                    }
                }
            }
            
            if let duration = session.endTime?.timeIntervalSince(session.startTime ?? Date()) {
                Text("Duration: \(formatDuration(duration))")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) % 3600 / 60
        return "\(hours)h \(minutes)m"
    }
}

// MARK: - Session Detail View
struct SessionDetailView: View {
    let session: LearningSession
    @Environment(\.modelContext) private var modelContext
    
    @State private var showingNotesSheet = false
    @State private var showingCodeSheet = false
    @State private var showingFileSheet = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Session Header
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Session \(session.sessionNumber)")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Spacer()
                        
                        sessionStatusButton
                    }
                    
                    Text(session.title)
                        .font(.title3)
                        .foregroundColor(.secondary)
                    
                    if !session.objectives.isEmpty {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Objectives:")
                                .fontWeight(.semibold)
                            
                            ForEach(session.objectives, id: \.self) { objective in
                                HStack {
                                    Image(systemName: "target")
                                        .foregroundColor(.blue)
                                    Text(objective)
                                }
                            }
                        }
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(10)
                
                // Quick Actions
                HStack(spacing: 15) {
                    ActionButton(
                        title: "Add Note",
                        icon: "note.text.badge.plus",
                        color: .blue
                    ) {
                        showingNotesSheet = true
                    }
                    
                    ActionButton(
                        title: "Add Code",
                        icon: "curlybraces",
                        color: .green
                    ) {
                        showingCodeSheet = true
                    }
                    
                    ActionButton(
                        title: "Upload Files",
                        icon: "doc.badge.plus",
                        color: .purple
                    ) {
                        showingFileSheet = true
                    }
                    
                    ActionButton(
                        title: "View Progress",
                        icon: "chart.line.uptrend.xyaxis",
                        color: .orange
                    ) {
                        // Progress view action
                    }
                }
                
                // Notes Section
                if !session.notes.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Notes")
                            .font(.headline)
                        
                        ForEach(session.notes) { note in
                            NoteCardView(note: note)
                        }
                    }
                }
                
                // Code Snippets Section
                if !session.codeSnippets.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Code Snippets")
                            .font(.headline)
                        
                        ForEach(session.codeSnippets) { snippet in
                            CodeSnippetCardView(snippet: snippet)
                        }
                    }
                }
                
                // Files Section
                if !session.files.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Files & Resources")
                            .font(.headline)
                        
                        ForEach(session.files) { file in
                            FileCardView(file: file)
                        }
                    }
                }
            }
            .padding()
        }
        .navigationTitle(session.title)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .sheet(isPresented: $showingNotesSheet) {
            NewNoteView(session: session)
        }
        .sheet(isPresented: $showingCodeSheet) {
            NewCodeSnippetView(session: session)
        }
        .sheet(isPresented: $showingFileSheet) {
            FileUploadView(session: session)
        }
    }
    
    private var sessionStatusButton: some View {
        Button(action: toggleSessionStatus) {
            HStack {
                Image(systemName: session.isCompleted ? "checkmark.circle.fill" :
                     session.startTime != nil ? "pause.circle.fill" : "play.circle.fill")
                
                Text(session.isCompleted ? "Completed" :
                     session.startTime != nil ? "Pause" : "Start")
            }
            .foregroundColor(session.isCompleted ? .green : .blue)
        }
        .buttonStyle(.bordered)
    }
    
    private func toggleSessionStatus() {
        if session.isCompleted {
            session.isCompleted = false
            session.startTime = nil
            session.endTime = nil
        } else if session.startTime == nil {
            session.startTime = Date()
        } else {
            session.endTime = Date()
            session.isCompleted = true
        }
        
        try? modelContext.save()
    }
}

// MARK: - Action Button
struct ActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack {
                Image(systemName: icon)
                    .font(.title2)
                Text(title)
                    .font(.caption)
            }
            .foregroundColor(color)
            .frame(maxWidth: .infinity)
            .padding()
            .background(color.opacity(0.1))
            .cornerRadius(10)
        }
    }
}

// MARK: - Note Card View
struct NoteCardView: View {
    let note: DocumentNote
    @Environment(\.modelContext) private var modelContext
    
    @State private var isExpanded = false
    @State private var showingEditSheet = false
    @State private var showingDeleteAlert = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(note.title)
                        .fontWeight(.semibold)
                        .lineLimit(2)
                    
                    HStack {
                        Text("Created: \(note.createdDate.formatted(date: .abbreviated, time: .shortened))")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        
                        if note.lastModifiedDate != note.createdDate {
                            Text("• Modified: \(note.lastModifiedDate.formatted(date: .abbreviated, time: .shortened))")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    HStack {
                        Text(note.noteType.capitalized)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.blue.opacity(0.2))
                            .cornerRadius(6)
                        
                        // Edit button
                        Button(action: { showingEditSheet = true }) {
                            Image(systemName: "pencil")
                                .foregroundColor(.blue)
                        }
                        .buttonStyle(.plain)
                        
                        // Delete button
                        Button(action: { showingDeleteAlert = true }) {
                            Image(systemName: "trash")
                                .foregroundColor(.red)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    if note.priority > 0 {
                        let priorityText = ["Normal", "Important", "Critical"][note.priority]
                        Text(priorityText)
                            .font(.caption2)
                            .foregroundColor(note.priority == 2 ? .red : .orange)
                    }
                }
            }
            
            // Content preview or full content
            if isExpanded {
                ScrollView {
                    Text(note.content)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 8)
                }
                .frame(maxHeight: 250)
                .background(Color.gray.opacity(0.03))
                .cornerRadius(6)
            } else {
                Text(note.content)
                    .lineLimit(3)
                    .foregroundColor(.primary)
            }
            
            HStack {
                // Tags
                if !note.tags.isEmpty {
                    HStack {
                        ForEach(note.tags.prefix(3), id: \.self) { tag in
                            Text("#\(tag)")
                                .font(.caption)
                                .foregroundColor(.blue)
                        }
                        if note.tags.count > 3 {
                            Text("+\(note.tags.count - 3) more")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Spacer()
                
                // Expand/Collapse button
                Button(isExpanded ? "Show Less" : "Show More") {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isExpanded.toggle()
                    }
                }
                .font(.caption)
                .foregroundColor(.blue)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
        .sheet(isPresented: $showingEditSheet) {
            EditNoteView(note: note)
        }
        .alert("Delete Note", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                deleteNote()
            }
        } message: {
            Text("Are you sure you want to delete '\(note.title)'? This action cannot be undone.")
        }
    }
    
    private func deleteNote() {
        modelContext.delete(note)
        do {
            try modelContext.save()
            print("Note deleted successfully")
        } catch {
            print("Failed to delete note: \(error)")
        }
    }
}

// MARK: - Code Snippet Card View
struct CodeSnippetCardView: View {
    let snippet: CodeSnippet
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(snippet.title)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Text(snippet.language)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.green.opacity(0.2))
                    .cornerRadius(6)
                
                if snippet.isWorking {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                }
            }
            
            if !snippet.codeDescription.isEmpty {
                Text(snippet.codeDescription)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Text(snippet.code)
                .font(.system(.caption, design: .monospaced))
                .padding(8)
                .background(Color.black.opacity(0.05))
                .cornerRadius(6)
                .lineLimit(5)
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(8)
    }
}

// MARK: - New Note View
struct NewNoteView: View {
    let session: LearningSession
    
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var title: String = ""
    @State private var content: String = ""
    @State private var noteType: String = "general"
    @State private var priority: Int = 0
    @State private var tags: String = ""
    
    private let noteTypes = ["general", "code", "concept", "question", "solution"]
    private let priorities = ["Normal", "Important", "Critical"]
    
    var body: some View {
        VStack(spacing: 0) {
            // Header with title and controls
            HStack {
                Text("New Note")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("Cancel") {
                    dismiss()
                }
                .foregroundColor(.secondary)
                
                Button("Save Note") {
                    createNote()
                }
                .disabled(title.isEmpty || content.isEmpty)
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            
            // Compact metadata section
            VStack(spacing: 12) {
                TextField("Note Title", text: $title)
                    .textFieldStyle(.roundedBorder)
                    .font(.headline)
                
                HStack(spacing: 20) {
                    HStack {
                        Text("Type:")
                        Picker("Type", selection: $noteType) {
                            ForEach(noteTypes, id: \.self) { type in
                                Text(type.capitalized).tag(type)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                    
                    HStack {
                        Text("Priority:")
                        Picker("Priority", selection: $priority) {
                            ForEach(0..<priorities.count, id: \.self) { index in
                                Text(priorities[index]).tag(index)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                    
                    Spacer()
                }
                
                TextField("Tags (comma separated)", text: $tags)
                    .textFieldStyle(.roundedBorder)
                    #if os(iOS)
                    .autocapitalization(.none)
                    #endif
            }
            .padding()
            
            // Large content editor with character count
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Content")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Spacer()
                    
                    HStack {
                        Button("Clear") {
                            content = ""
                        }
                        .font(.caption)
                        .foregroundColor(.red)
                        
                        Text("\(content.count) characters")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal)
                
                // Full-height text editor
                TextEditor(text: $content)
                    .font(.system(.body, design: .default))
                    .lineSpacing(4)
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.gray.opacity(0.05))
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
                    .padding(.horizontal)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(minWidth: 600, minHeight: 500)
        #if os(macOS)
        .frame(idealWidth: 800, idealHeight: 700)
        #endif
    }
    
    private func createNote() {
        print("Creating note: \(title)")
        
        let note = DocumentNote(
            title: title,
            content: content,
            noteType: noteType
        )
        
        note.session = session
        note.priority = priority
        
        // Parse tags
        let tagArray = tags.split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        note.tags = tagArray
        
        // Insert and save
        modelContext.insert(note)
        
        do {
            try modelContext.save()
            print("Note saved successfully")
        } catch {
            print("Failed to save note: \(error)")
        }
        
        dismiss()
    }
}

// MARK: - File Card View
struct FileCardView: View {
    let file: TutorialFile
    @Environment(\.modelContext) private var modelContext
    
    @State private var showingDeleteAlert = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(file.originalFileName)
                        .fontWeight(.semibold)
                        .lineLimit(2)
                    
                    Text("Added: \(file.createdDate.formatted(date: .abbreviated, time: .shortened))")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    HStack {
                        Text(file.fileType.capitalized)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(fileTypeColor.opacity(0.2))
                            .cornerRadius(6)
                        
                        Button(action: openFile) {
                            Image(systemName: "doc.text.magnifyingglass")
                                .foregroundColor(.blue)
                        }
                        .buttonStyle(.plain)
                        
                        Button(action: { showingDeleteAlert = true }) {
                            Image(systemName: "trash")
                                .foregroundColor(.red)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    Text(formatFileSize(file.fileSize))
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            
            if !file.fileDescription.isEmpty {
                Text(file.fileDescription)
                    .font(.caption)
                    .foregroundColor(.primary)
                    .lineLimit(2)
            }
            
            if !file.tags.isEmpty {
                HStack {
                    ForEach(file.tags.prefix(4), id: \.self) { tag in
                        Text("#\(tag)")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                    if file.tags.count > 4 {
                        Text("+\(file.tags.count - 4)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(fileTypeColor.opacity(0.3), lineWidth: 1)
        )
        .alert("Delete File", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                deleteFile()
            }
        } message: {
            Text("Are you sure you want to delete '\(file.originalFileName)'? This action cannot be undone.")
        }
    }
    
    private var fileTypeColor: Color {
        switch file.fileType {
        case "audio": return .green
        case "code": return .blue
        case "pdf": return .red
        case "image": return .purple
        case "text": return .orange
        default: return .gray
        }
    }
    
    private func formatFileSize(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }
    
    private func openFile() {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileURL = documentsPath.appendingPathComponent(file.filePath)
        
        #if os(macOS)
        NSWorkspace.shared.open(fileURL)
        #else
        // For iOS, you might want to present a document viewer
        print("Open file: \(fileURL.path)")
        #endif
    }
    
    private func deleteFile() {
        // Delete the actual file
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileURL = documentsPath.appendingPathComponent(file.filePath)
        
        try? FileManager.default.removeItem(at: fileURL)
        
        // Delete from database
        modelContext.delete(file)
        
        do {
            try modelContext.save()
            print("File deleted successfully")
        } catch {
            print("Failed to delete file: \(error)")
        }
    }
}

// MARK: - Edit Note View
struct EditNoteView: View {
    let note: DocumentNote
    
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var title: String = ""
    @State private var content: String = ""
    @State private var noteType: String = "general"
    @State private var priority: Int = 0
    @State private var tags: String = ""
    
    private let noteTypes = ["general", "code", "concept", "question", "solution"]
    private let priorities = ["Normal", "Important", "Critical"]
    
    var body: some View {
        VStack(spacing: 0) {
            // Header with title and controls
            HStack {
                Text("Edit Note")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("Cancel") {
                    dismiss()
                }
                .foregroundColor(.secondary)
                
                Button("Save Changes") {
                    updateNote()
                }
                .disabled(title.isEmpty || content.isEmpty)
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            
            // Compact metadata section
            VStack(spacing: 12) {
                TextField("Note Title", text: $title)
                    .textFieldStyle(.roundedBorder)
                    .font(.headline)
                
                HStack(spacing: 20) {
                    HStack {
                        Text("Type:")
                        Picker("Type", selection: $noteType) {
                            ForEach(noteTypes, id: \.self) { type in
                                Text(type.capitalized).tag(type)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                    
                    HStack {
                        Text("Priority:")
                        Picker("Priority", selection: $priority) {
                            ForEach(0..<priorities.count, id: \.self) { index in
                                Text(priorities[index]).tag(index)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                    
                    Spacer()
                }
                
                TextField("Tags (comma separated)", text: $tags)
                    .textFieldStyle(.roundedBorder)
                    #if os(iOS)
                    .autocapitalization(.none)
                    #endif
            }
            .padding()
            
            // Large content editor with character count
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Content")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Spacer()
                    
                    HStack {
                        Button("Clear") {
                            content = ""
                        }
                        .font(.caption)
                        .foregroundColor(.red)
                        
                        Text("\(content.count) characters")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal)
                
                // Full-height text editor
                TextEditor(text: $content)
                    .font(.system(.body, design: .default))
                    .lineSpacing(4)
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.gray.opacity(0.05))
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
                    .padding(.horizontal)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(minWidth: 600, minHeight: 500)
        #if os(macOS)
        .frame(idealWidth: 800, idealHeight: 700)
        #endif
        .onAppear {
            loadNoteData()
        }
    }
    
    private func loadNoteData() {
        title = note.title
        content = note.content
        noteType = note.noteType
        priority = note.priority
        tags = note.tags.joined(separator: ", ")
    }
    
    private func updateNote() {
        print("Updating note: \(title)")
        
        note.title = title
        note.content = content
        note.noteType = noteType
        note.priority = priority
        
        // Parse tags
        let tagArray = tags.split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        note.tags = tagArray
        
        // Update modification date
        note.lastModifiedDate = Date()
        
        do {
            try modelContext.save()
            print("Note updated successfully")
        } catch {
            print("Failed to update note: \(error)")
        }
        
        dismiss()
    }
}

// MARK: - New Session View
struct NewSessionView: View {
    let chapter: TutorialChapter
    
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var sessionNumber: String = ""
    @State private var title: String = ""
    @State private var objectives: [String] = [""]
    @State private var selectedLanguages: Set<String> = []
    
    private let availableLanguages = ["C", "C++", "Objective-C", "Swift", "SwiftUI"]
    
    var body: some View {
        NavigationView {
            Form {
                Section("Session Information") {
                    TextField("Session Number", text: $sessionNumber)
                        #if os(iOS)
                        .keyboardType(.numberPad)
                        #endif
                    
                    TextField("Session Title", text: $title)
                }
                
                Section("Learning Objectives") {
                    ForEach(objectives.indices, id: \.self) { index in
                        HStack {
                            TextField("Objective \(index + 1)", text: $objectives[index])
                            
                            if objectives.count > 1 {
                                Button(action: { removeObjective(at: index) }) {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundColor(.red)
                                }
                            }
                        }
                    }
                    
                    Button("Add Objective") {
                        objectives.append("")
                    }
                    .foregroundColor(.blue)
                }
                
                Section("Languages Focus") {
                    ForEach(availableLanguages, id: \.self) { language in
                        HStack {
                            Text(language)
                            Spacer()
                            if selectedLanguages.contains(language) {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            toggleLanguage(language)
                        }
                    }
                }
            }
            .navigationTitle("New Session")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        createSession()
                    }
                    .disabled(sessionNumber.isEmpty || title.isEmpty)
                }
            }
        }
        .onAppear {
            sessionNumber = "\(chapter.sessions.count + 1)"
        }
    }
    
    private func removeObjective(at index: Int) {
        objectives.remove(at: index)
    }
    
    private func toggleLanguage(_ language: String) {
        if selectedLanguages.contains(language) {
            selectedLanguages.remove(language)
        } else {
            selectedLanguages.insert(language)
        }
    }
    
    private func createSession() {
        guard let number = Int(sessionNumber) else { return }
        
        let session = LearningSession(
            sessionNumber: number,
            title: title
        )
        
        session.chapter = chapter
        session.objectives = objectives.filter { !$0.isEmpty }
        session.languagesFocused = Array(selectedLanguages)
        
        modelContext.insert(session)
        try? modelContext.save()
        dismiss()
    }
}

// MARK: - New Code Snippet View
struct NewCodeSnippetView: View {
    let session: LearningSession
    
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var title: String = ""
    @State private var code: String = ""
    @State private var language: String = "Swift"
    @State private var codeDescription: String = ""
    @State private var isWorking: Bool = false
    @State private var performance: String = ""
    @State private var tags: String = ""
    
    private let languages = ["C", "C++", "Objective-C", "Swift", "SwiftUI", "Python", "Shell"]
    
    var body: some View {
        VStack(spacing: 0) {
            // Header with title and controls
            HStack {
                Text("New Code Snippet")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("Insert Template") {
                    insertTemplate()
                }
                .foregroundColor(.blue)
                
                Button("Cancel") {
                    dismiss()
                }
                .foregroundColor(.secondary)
                
                Button("Save Code") {
                    createCodeSnippet()
                }
                .disabled(title.isEmpty || code.isEmpty)
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            
            // Compact metadata section
            VStack(spacing: 12) {
                TextField("Snippet Title", text: $title)
                    .textFieldStyle(.roundedBorder)
                    .font(.headline)
                
                HStack(spacing: 20) {
                    HStack {
                        Text("Language:")
                        Picker("Language", selection: $language) {
                            ForEach(languages, id: \.self) { lang in
                                Text(lang).tag(lang)
                            }
                        }
                        .pickerStyle(.menu)
                        .frame(width: 120)
                    }
                    
                    Toggle("Working Code", isOn: $isWorking)
                    
                    Spacer()
                }
                
                TextField("Description", text: $codeDescription)
                    .textFieldStyle(.roundedBorder)
                
                TextField("Tags (comma separated)", text: $tags)
                    .textFieldStyle(.roundedBorder)
                    #if os(iOS)
                    .autocapitalization(.none)
                    #endif
                
                if isWorking {
                    TextField("Performance Notes", text: $performance, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(2...4)
                }
            }
            .padding()
            
            // Large code editor with character count
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Code (\(language))")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Spacer()
                    
                    HStack {
                        Button("Clear") {
                            code = ""
                        }
                        .font(.caption)
                        .foregroundColor(.red)
                        
                        Text("\(code.count) characters")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal)
                
                // Full-height code editor
                ScrollView {
                    TextEditor(text: $code)
                        .font(.system(.body, design: .monospaced))
                        .lineSpacing(2)
                        .frame(maxWidth: .infinity, minHeight: 400)
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.black.opacity(0.03))
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
                .padding(.horizontal)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(minWidth: 700, minHeight: 600)
        #if os(macOS)
        .frame(idealWidth: 900, idealHeight: 800)
        #endif
    }
    
    private func insertTemplate() {
        let template = getTemplateForLanguage(language)
        if code.isEmpty {
            code = template
        } else {
            code += "\n\n" + template
        }
    }
    
    private func getTemplateForLanguage(_ language: String) -> String {
        switch language {
        case "C":
            return """
            #include <stdio.h>
            #include <AudioToolbox/AudioToolbox.h>
            
            int main() {
                // Your C code here
                return 0;
            }
            """
        case "C++":
            return """
            #include <iostream>
            #include <AudioToolbox/AudioToolbox.h>
            
            int main() {
                // Your C++ code here
                return 0;
            }
            """
        case "Objective-C":
            return """
            #import <Foundation/Foundation.h>
            #import <AudioToolbox/AudioToolbox.h>
            
            int main() {
                @autoreleasepool {
                    // Your Objective-C code here
                }
                return 0;
            }
            """
        case "Swift":
            return """
            import Foundation
            import AudioToolbox
            
            func main() {
                // Your Swift code here
            }
            
            main()
            """
        case "SwiftUI":
            return """
            import SwiftUI
            
            struct ContentView: View {
                var body: some View {
                    Text("Hello, World!")
                }
            }
            """
        default:
            return "// Your \(language) code here"
        }
    }
    
    private func createCodeSnippet() {
        print("Creating code snippet: \(title)")
        
        let snippet = CodeSnippet(
            title: title,
            code: code,
            language: language,
            codeDescription: codeDescription
        )
        
        snippet.session = session
        snippet.isWorking = isWorking
        snippet.performance = performance
        
        // Parse tags
        let tagArray = tags.split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        snippet.tags = tagArray
        
        // Insert and save
        modelContext.insert(snippet)
        
        do {
            try modelContext.save()
            print("Code snippet saved successfully")
        } catch {
            print("Failed to save code snippet: \(error)")
        }
        
        dismiss()
    }
}
