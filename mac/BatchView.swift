import SwiftUI
import UniformTypeIdentifiers

extension Workspace {
    var batchPanel: some View {
        GermanBatch(workspace: self, initialExpanded: vm.expanded, initialStrict: vm.strict) { title, expanded, strict in
            vm.expanded = expanded
            vm.strict = strict
            run(title)
            vm.batchOpen = false
        }
    }
}

private struct BatchResult: Identifiable {
    let id: Int
    let title: String
    let prediction: Prediction?
    var review: Bool { prediction?.needsReview ?? true }
    var score: Double? { prediction?.scores.values.max() }
    var status: String { prediction == nil ? "unknown" : review ? "deferred" : "accepted" }

    func category(strict: Bool) -> String? {
        prediction?.category(strict: strict)
    }
}

@MainActor
private final class BatchSession: ObservableObject {
    @Published var text = ""
    @Published var fileName = ""
    @Published var imported = [String]()
    @Published var results = [BatchResult]()
    @Published var expanded: Bool
    @Published var strict: Bool
    @Published var reviewOnly = false
    @Published var progress = 0
    @Published var total = 0
    @Published var error = ""
    @Published var busy = false
    private var task: Task<Void, Never>?

    init(expanded: Bool, strict: Bool) {
        self.expanded = expanded
        self.strict = strict
    }

    func cancel() {
        task?.cancel()
        task = nil
        busy = false
    }

    func start(url: URL? = nil, engine: Engine, language: String) {
        guard !busy else { return }
        busy = true
        progress = 0
        total = 0
        reviewOnly = false
        let previous = imported
        let pasted = text
        task = Task {
            defer { if !Task.isCancelled { cancel() } }
            do {
                let input = try await Task.detached(priority: .userInitiated) {
                    if let url { return try BatchIO.read(url) }
                    return previous.isEmpty ? try BatchIO.parse(pasted, csv: false) : previous
                }.value
                try Task.checkCancellation()
                if let url {
                    imported = input
                    fileName = url.lastPathComponent
                    text = ""
                }
                total = input.count
                var rows = [BatchResult]()
                rows.reserveCapacity(input.count)
                // Keep JavaScriptCore on its owning actor. Yield between slices for UI events.
                var nextUpdate = ContinuousClock.now
                for (i, title) in input.enumerated() {
                    try Task.checkCancellation()
                    let prediction = autoreleasepool { engine.predict(title, expanded: expanded) }
                    rows.append(BatchResult(id: i + 1, title: title, prediction: prediction))
                    if ContinuousClock.now >= nextUpdate {
                        progress = rows.count
                        try await Task.sleep(for: .milliseconds(2))
                        nextUpdate = .now + .milliseconds(15)
                    }
                }
                progress = rows.count
                results = rows
            } catch {
                guard !Task.isCancelled else { return }
                if let problem = error as? BatchIO.Problem {
                    self.error = problem.message { engine.text($0, language: language) }
                } else {
                    self.error = error.localizedDescription
                }
            }
        }
    }
}

private struct GermanBatch: View {
    let workspace: Workspace
    let open: (String, Bool, Bool) -> Void
    @Environment(\.dismiss) private var dismiss
    @StateObject private var state: BatchSession

    init(workspace: Workspace, initialExpanded: Bool, initialStrict: Bool,
         open: @escaping (String, Bool, Bool) -> Void) {
        self.workspace = workspace
        self.open = open
        _state = StateObject(wrappedValue: BatchSession(expanded: initialExpanded, strict: initialStrict))
    }

    private func l(_ key: String) -> String {
        workspace.l(key)
    }

    private func chooseFile() {
        let picker = NSOpenPanel()
        picker.allowedContentTypes = [.commaSeparatedText, .plainText]
        picker.canChooseDirectories = false
        picker.allowsMultipleSelection = false
        guard picker.runModal() == .OK, let url = picker.url else { return }
        state.start(url: url, engine: workspace.engine, language: workspace.language)
    }

    private func export(_ rows: [BatchResult]) {
        let save = NSSavePanel()
        save.allowedContentTypes = [.commaSeparatedText]
        save.nameFieldStringValue = state.reviewOnly ? "review.csv" : "zeilenkompass.csv"
        guard save.runModal() == .OK, let url = save.url else { return }
        let records = rows.map { row in
            [row.title, row.category(strict: state.strict) ?? "", row.status,
             row.score.map { String($0) } ?? ""]
        }
        do {
            try BatchIO.encode([["title", "label", "status", "score"]] + records)
                .write(to: url, options: .atomic)
        } catch { state.error = error.localizedDescription }
    }

    private var controls: some View {
        HStack {
            Picker("", selection: $state.expanded) {
                Text(l("3 topics")).tag(false)
                Text(l("9 topics")).tag(true)
            }.labelsHidden().pickerStyle(.segmented).frame(width: 198)
             .disabled(state.busy || !state.results.isEmpty || !workspace.engine.hasExpanded)
            Spacer()
            Toggle(l("Hide uncertain labels"), isOn: $state.strict)
                .toggleStyle(.switch).controlSize(.small)
        }
    }

    private var input: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Button(action: chooseFile) {
                    Label(l("Open CSV or TXT"), systemImage: "folder")
                }
                Text(l("UTF-8 · CSV column: title"))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("≤ 8 MiB · ≤ 10 000").font(.caption).foregroundStyle(.secondary)
            }
            if state.imported.isEmpty {
                Text(l("Or paste one German headline per line."))
                TextEditor(text: $state.text)
                    .font(.body).scrollContentBackground(.hidden).padding(10)
                    .background(workspace.panel, in: RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(.quaternary))
            } else {
                HStack {
                    Text(state.fileName).lineLimit(1).truncationMode(.middle)
                    Text("· \(state.imported.count)").foregroundStyle(.secondary)
                    Spacer()
                    Button(l("Remove file")) {
                        state.imported = []
                        state.fileName = ""
                    }
                }
                List(state.imported.indices, id: \.self) { i in Text(state.imported[i]).lineLimit(2) }
            }
            HStack {
                Spacer()
                Button(l("Classify")) { state.start(engine: workspace.engine, language: workspace.language) }
                    .keyboardShortcut(.return, modifiers: .command).buttonStyle(.borderedProminent)
                    .disabled(state.imported.isEmpty && state.text.isEmpty)
            }
        }
    }

    private func resultRow(_ row: BatchResult) -> some View {
        Button { open(row.title, state.expanded, state.strict) } label: {
            HStack(spacing: 10) {
                Text(String(row.id)).foregroundStyle(.secondary).frame(width: 42, alignment: .trailing)
                Text(row.title).lineLimit(2).multilineTextAlignment(.leading).frame(maxWidth: .infinity, alignment: .leading)
                Text(row.category(strict: state.strict).map(workspace.label) ?? "—")
                    .lineLimit(1).frame(width: 104, alignment: .leading)
                Text(row.score.map(workspace.pct) ?? "—").monospacedDigit().frame(width: 76, alignment: .trailing)
                Image(systemName: row.prediction == nil ? "questionmark.circle" : row.review ? "eye" : "checkmark.circle")
                    .foregroundStyle(row.review ? Color.orange : workspace.accent)
                    .accessibilityLabel(row.review ? l("Review") : l("Accepted"))
            }.padding(.vertical, 5).contentShape(Rectangle())
        }.buttonStyle(.plain).help(row.prediction?.closeCall == true
            ? l("The top two scores are too close. Review both categories.") : row.title)
    }

    private var output: some View {
        let review = state.results.filter(\.review)
        let visible = state.reviewOnly ? review : state.results
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("\(visible.count) / \(state.results.count)").monospacedDigit()
                Spacer()
                Toggle(l("Needs review") + " (\(review.count))",
                       isOn: $state.reviewOnly)
            }
            List(visible) { row in resultRow(row) }
                .overlay {
                    if visible.isEmpty { Text(l("Nothing to review")) }
                }
            Text(l("Select a headline to open it in the editor. CSV includes visible rows only."))
                .font(.caption).foregroundStyle(.secondary)
            HStack {
                Button(l("Back to input")) { state.results = [] }
                Spacer()
                Button { export(visible) } label: {
                    Label(l("Export CSV"), systemImage: "square.and.arrow.up")
                }.buttonStyle(.borderedProminent).disabled(visible.isEmpty)
            }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Label(l("German batch"), systemImage: "text.badge.checkmark")
                    .font(.title2.bold())
                Spacer()
                Button(l("Close")) { state.cancel(); dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
            controls
            Divider()
            if state.busy {
                Spacer()
                if state.total == 0 { ProgressView().frame(maxWidth: .infinity) }
                else { ProgressView(value: Double(state.progress), total: Double(state.total)) }
                HStack {
                    Text(state.total == 0 ? l("Reading…") : "\(state.progress) / \(state.total)")
                    Spacer()
                    Button(l("Cancel")) { state.cancel() }
                }
                Spacer()
            } else if state.results.isEmpty { input }
            else { output }
        }
        .padding(22).frame(width: 730, height: 515).tint(workspace.accent)
        .onDisappear { state.cancel() }
        .alert(l("Batch error"),
               isPresented: Binding(get: { !state.error.isEmpty }, set: { _ in state.error = "" })) {
            Button(l("OK")) { state.error = "" }
        } message: { Text(state.error) }
    }
}
