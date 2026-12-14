import SwiftUI

//投稿作成
struct PostComposerView: View {
    @EnvironmentObject private var postStore: MyPhilosophyPostStore
    @Environment(\.dismiss) private var dismiss
    
    private let session: ThinkingSession?
    private let definition: DefinitionEntry?
    @State private var bodyText: String
    @State private var showsInTimeline = true
    @State private var saveError: String?
    @State private var savedPost: MyPhilosophyPost?
    @State private var showsCompletion = false
    @State private var didLoadExistingPost = false
    
    init(session: ThinkingSession) {
        self.session = session
        definition = nil
        _bodyText = State(initialValue: Self.sessionBody(session))
    }
    
    init(definition: DefinitionEntry) {
        session = nil
        self.definition = definition
        _bodyText = State(initialValue: Self.definitionBody(definition))
    }
    
    private var ageMode: AgeMode { session?.ageMode ?? definition?.ageMode ?? .adult }
    private var child: Bool { ageMode == .preschool }
    private var title: String { session?.themeTitle ?? definition?.word ?? "" }
    private var sourceDate: Date { session?.createdAt ?? definition?.createdAt ?? Date() }
    private var fields: [String] {
        if let session {
            return SampleData.themes.first { $0.id == session.themeId }?.philosophyFields
            ?? SampleData.themes.first { $0.title == session.themeTitle }?.philosophyFields
            ?? []
        }
        return DefinitionPhilosophyFields.fields(for: definition?.word ?? "")
    }
    private var roots: [String] {
        let text = [
            bodyText, session?.firstThought, session?.reason, session?.finalThought,
            definition?.firstDefinition, definition?.revisedDefinition, definition?.reasonText,
            definition?.exampleText, definition?.conflictAnswer
        ].compactMap { $0 }.joined(separator: " ")
        let words = child
        ? ["あんしん", "じゆう", "やさしさ", "しんらい", "ただしさ"]
        : ["安心", "自由", "やさしさ", "信頼", "正しさ", "公平", "責任", "思いやり"]
        let matches = words.filter { text.localizedCaseInsensitiveContains($0) }
        return Array(matches.prefix(3))
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 4) {
                    Label(child ? "この たんまつの ひろば" : "この端末の広場に並べます", systemImage: "iphone")
                        .font(.caption.bold())
                    Text(child ? "ほかの ひとには みえないよ" : "今は外には公開されません。考え方を見返すための記録です。")
                        .font(.caption).foregroundStyle(.secondary)
                }
                
                Text(title).font(.title2.bold())
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(child ? "ひろばに だす かんがえ" : "広場に出す考え").font(.caption.bold()).foregroundStyle(.secondary)
                    TextEditor(text: $bodyText)
                        .frame(minHeight: 150)
                        .padding(8)
                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
                }
                
                if !roots.isEmpty { tagRow(title: child ? "ねっこ" : "根っこ", values: roots, color: .brown) }
                if !fields.isEmpty { tagRow(title: child ? "つながる かんがえ" : "哲学分野", values: fields, color: .indigo) }
                
                Toggle(isOn: $showsInTimeline) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(child ? "ひろばに だす" : "広場に出す").font(.headline)
                        Text(child ? "この たんまつだけだよ" : "外部には公開されません").font(.caption).foregroundStyle(.secondary)
                    }
                }
                
                Button(action: post) {
                    Label(child ? "ひろばに だす" : "この端末の広場に出す", systemImage: "paperplane.fill")
                        .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .disabled(bodyText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                
                Button(child ? "やめる" : "キャンセル") { dismiss() }
                    .frame(maxWidth: .infinity)
            }
            .padding()
        }
        .screenBackground()
        .navigationTitle(child ? "ひろばに だす" : "広場に出す")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: loadExistingPostIfNeeded)
        .navigationDestination(isPresented: $showsCompletion) {
            if let savedPost { PostCompleteView(post: savedPost) }
        }
        .alert("投稿できませんでした", isPresented: Binding(get: { saveError != nil }, set: { if !$0 { saveError = nil } })) {
            Button("OK", role: .cancel) {}
        } message: { Text(saveError ?? "") }
    }
    
    private func tagRow(title: String, values: [String], color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.caption.bold()).foregroundStyle(.secondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(values, id: \.self) {
                        Text($0).font(.caption.bold()).padding(.horizontal, 10).padding(.vertical, 6)
                            .background(color.opacity(0.1), in: Capsule())
                    }
                }
            }
        }
    }
    
    private func post() {
        let post = MyPhilosophyPost(
            sourceSessionId: session?.id, sourceDefinitionId: definition?.id,
            postType: session == nil ? .definition : .thinkingSession,
            themeTitle: title, bodyText: bodyText.trimmingCharacters(in: .whitespacesAndNewlines),
            rootKeywords: roots, philosophyFields: fields, ageMode: ageMode, isPublic: showsInTimeline,
            monthKey: MonthlyThemeProvider.monthKey(for: sourceDate)
        )
        do {
            savedPost = try postStore.upsertPost(post)
            showsCompletion = true
        } catch { saveError = error.localizedDescription }
    }
    
    private func loadExistingPostIfNeeded() {
        guard !didLoadExistingPost else { return }
        didLoadExistingPost = true
        let existing: MyPhilosophyPost?
        if let session {
            existing = postStore.post(forSessionID: session.id)
        } else if let definition {
            existing = postStore.post(forDefinitionID: definition.id)
        } else {
            existing = nil
        }
        guard let existing else { return }
        bodyText = existing.bodyText
        showsInTimeline = existing.isPublic
    }
    
    private static func sessionBody(_ session: ThinkingSession) -> String {
        [session.finalThought, session.firstThought, session.reason]
            .first { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty } ?? ""
    }
    
    private static func definitionBody(_ definition: DefinitionEntry) -> String {
        [definition.revisedDefinition, definition.firstDefinition, definition.reasonText,
         definition.conflictAnswer, definition.exampleText]
            .first { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty } ?? ""
    }
}
