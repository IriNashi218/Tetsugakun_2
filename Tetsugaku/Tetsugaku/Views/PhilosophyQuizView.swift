import SwiftUI

enum QuizNavigationDestination {
    case lesson(QuizLesson)
    case philosopher(Philosopher)
    case philosophers
}

struct PhilosophyQuizView: View {
    var body: some View { QuizLessonListView() }
}

// MARK: - レッスン一覧
struct QuizLessonListView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic
    
    @State private var destination: QuizNavigationDestination?
    @State private var isDestinationPresented = false

    private var lessons: [QuizLesson] { QuizLessonCatalog.lessons(for: appSettings.ageMode) }
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                SimpleHeaderView(
                    title: child ? "かんがえる クイズ" : "哲学クイズ",
                    subtitle: child ? "すこしずつ やってみよう" : "短いレッスンから選ぼう"
                )
                ForEach(lessons) { lesson in
                    Button {
                        navigate(to: .lesson(lesson))
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: lesson.iconName)
                                .font(.title2).foregroundStyle(quizAccent)
                                .frame(width: 48, height: 48)
                                .background(quizAccent.opacity(0.14)).clipShape(Circle())
                            VStack(alignment: .leading, spacing: 5) {
                                Text(lesson.title).font(.headline).foregroundStyle(season.cardPrimaryTextColor)
                                Text(lesson.shortIntro).font(.subheadline).foregroundStyle(season.cardMutedTextColor).lineLimit(1)
                                Label(child ? "\(lesson.questions.count)もん" : "\(lesson.questions.count)問", systemImage: "checkmark.circle")
                                    .font(.caption).foregroundStyle(quizAccent)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(season.cardAccessoryColor)
                        }
                        .foregroundStyle(season.cardPrimaryTextColor)
                        .padding()
                        .background(season.contentCardBackgroundColor.opacity(0.96))
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
        .screenBackground()
        .navigationTitle(child ? "かんがえる クイズ" : "哲学クイズ")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $isDestinationPresented) {
            switch destination {
            case .lesson(let lesson):
                QuizIntroView(lesson: lesson, onNavigate: navigate)
                    .id(lesson.id)
            case .philosopher(let philosopher):
                PhilosopherDetailView(philosopher: philosopher)
            case .philosophers:
                PhilosopherListView()
            case nil:
                EmptyView()
            }
        }
    }
    
    private var child: Bool { appSettings.ageMode == .preschool }
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
    private var quizAccent: Color { season.learningAccentColor(at: 4) }

    private func navigate(to destination: QuizNavigationDestination?) {
        if let destination {
            self.destination = destination
            isDestinationPresented = true
        } else {
            isDestinationPresented = false
        }
    }
}

// MARK: - レッスン紹介
struct QuizIntroView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic

    @State private var lesson: QuizLesson
    @State private var isPlaying = false
    let onNavigate: (QuizNavigationDestination?) -> Void

    init(lesson: QuizLesson, onNavigate: @escaping (QuizNavigationDestination?) -> Void) {
        _lesson = State(initialValue: lesson)
        self.onNavigate = onNavigate
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 40) {
                VStack(spacing: 18) {
                    Text(lesson.title)
                        .font(.largeTitle.bold())
                        .foregroundStyle(season.cardPrimaryTextColor)
                        .multilineTextAlignment(.center)
                    Text(lesson.shortIntro)
                        .font(.body)
                        .foregroundStyle(season.cardMutedTextColor)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Button {
                    isPlaying = true
                } label: {
                    Text("スタート！")
                        .font(.title2.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                }
                .buttonStyle(.borderedProminent)
                .tint(season.learningAccentColor(at: 4))
                .controlSize(.large)
            }
            .frame(maxWidth: 480)
            .padding(.horizontal, 24)
            .padding(.top, 64)
            .padding(.bottom, 40)
            .frame(maxWidth: .infinity)
        }
        .screenBackground()
        .navigationDestination(isPresented: $isPlaying) {
            QuizSessionView(lesson: lesson) { destination in
                if case .lesson(let next)? = destination {
                    lesson = next
                    isPlaying = false
                } else {
                    onNavigate(destination)
                }
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .exitConfirmation(ageMode: appSettings.ageMode)
    }

    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
}

// MARK: - クイズ
struct QuizSessionView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    let lesson: QuizLesson
    let onNavigate: (QuizNavigationDestination?) -> Void
    @State private var questionIndex = 0
    @State private var selectedOriginalIndex: Int?
    @State private var displayedChoices: [DisplayedQuizChoice]
    @State private var correctCount = 0
    @State private var isFinished = false
    
    private var quiz: PhilosophyQuiz { lesson.questions[questionIndex] }
    
    init(lesson: QuizLesson, onNavigate: @escaping (QuizNavigationDestination?) -> Void) {
        self.lesson = lesson
        self.onNavigate = onNavigate
        _displayedChoices = State(initialValue: Self.shuffledChoices(for: lesson.questions[0]))
    }
    
    var body: some View {
        Group {
            if isFinished {
                QuizResultView(lesson: lesson, correctCount: correctCount, restart: restart, onNavigate: onNavigate)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        HStack {
                            Text("\(questionIndex + 1) / \(lesson.questions.count)").font(.headline)
                            Spacer()
                            Text(lesson.title).font(.caption.bold()).foregroundStyle(.secondary)
                        }
                        ProgressView(value: Double(questionIndex + 1), total: Double(lesson.questions.count)).tint(.orange)
                        Text(quiz.question).font(.title2.bold())
                        ForEach(displayedChoices) { choice in
                            Button {
                                guard selectedOriginalIndex == nil else { return }
                                selectedOriginalIndex = choice.originalIndex
                                if choice.originalIndex == quiz.correctIndex { correctCount += 1 }
                            } label: {
                                HStack {
                                    Text(choice.text).multilineTextAlignment(.leading)
                                    Spacer()
                                    if let selectedOriginalIndex { answerIcon(choice.originalIndex, selectedOriginalIndex) }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading).padding()
                            }
                            .buttonStyle(.bordered).tint(buttonColor(choice.originalIndex))
                            .accessibilityIdentifier("quiz.choice")
                        }
                        if let selectedOriginalIndex {
                            SectionCard(title: selectedOriginalIndex == quiz.correctIndex ? (child ? "せいかい！" : "正解！") : (child ? "もういちど かんがえてみよう" : "もう一度考えてみよう")) {
                                Text(quiz.explanation)
                                Divider()
                                Label(child ? "いま できること" : "今に役立つこと", systemImage: "lightbulb.fill").font(.caption.bold()).foregroundStyle(.orange)
                                Text(quiz.takeaway).font(.subheadline)
                            }
                            if let philosopher = relatedPhilosopher {
                                NavigationLink { PhilosopherDetailView(philosopher: philosopher) } label: {
                                    Label(child ? "この ひとを みる" : "図鑑で見る", systemImage: "person.crop.circle").frame(maxWidth: .infinity)
                                }.buttonStyle(.bordered)
                            }
                            Button(action: advance) {
                                Label(questionIndex == lesson.questions.count - 1 ? (child ? "けっかを みる" : "結果を見る") : (child ? "つぎへ" : "次の問題へ"), systemImage: "arrow.right")
                                    .frame(maxWidth: .infinity).padding(.vertical, 10)
                            }.buttonStyle(.borderedProminent).tint(.orange)
                        }
                    }.padding()
                }
                .screenBackground()
                .exitConfirmation(ageMode: appSettings.ageMode)
            }
        }
        .navigationTitle(lesson.title).navigationBarTitleDisplayMode(.inline)
    }
    
    private var child: Bool { appSettings.ageMode == .preschool }
    private var relatedPhilosopher: Philosopher? { SampleData.philosophers.first { $0.name == quiz.philosopher } }
    @ViewBuilder private func answerIcon(_ index: Int, _ selected: Int) -> some View {
        if index == quiz.correctIndex { Image(systemName: "checkmark.circle.fill").foregroundStyle(.green) }
        else if index == selected { Image(systemName: "xmark.circle.fill").foregroundStyle(.red) }
    }
    private func buttonColor(_ index: Int) -> Color {
        guard let selectedOriginalIndex else { return .secondary }
        if index == quiz.correctIndex { return .green }
        if index == selectedOriginalIndex { return .red }
        return .secondary
    }
    private func advance() {
        if questionIndex == lesson.questions.count - 1 { isFinished = true }
        else {
            questionIndex += 1
            selectedOriginalIndex = nil
            displayedChoices = Self.shuffledChoices(for: lesson.questions[questionIndex])
        }
    }
    private func restart() {
        questionIndex = 0
        selectedOriginalIndex = nil
        correctCount = 0
        displayedChoices = Self.shuffledChoices(for: lesson.questions[0])
        isFinished = false
    }
    
    private static func shuffledChoices(for quiz: PhilosophyQuiz) -> [DisplayedQuizChoice] {
        quiz.choices.enumerated().map {
            DisplayedQuizChoice(originalIndex: $0.offset, text: $0.element)
        }.shuffled()
    }
}

private struct DisplayedQuizChoice: Identifiable {
    let id = UUID()
    let originalIndex: Int
    let text: String
}

struct QuizResultView: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    let lesson: QuizLesson
    let correctCount: Int
    let restart: () -> Void
    let onNavigate: (QuizNavigationDestination?) -> Void
    
    private var lessons: [QuizLesson] { QuizLessonCatalog.lessons(for: appSettings.ageMode) }
    private var nextLesson: QuizLesson? {
        guard let index = lessons.firstIndex(where: { $0.id == lesson.id }), lessons.indices.contains(index + 1) else { return nil }
        return lessons[index + 1]
    }
    private var relatedPhilosopher: Philosopher? {
        lesson.questions.lazy.compactMap { question in
            SampleData.philosophers.first { $0.name == question.philosopher }
        }.first
    }
    private var isPhilosopherMiniQuiz: Bool { lesson.id.hasPrefix("philosopher_") }
    
    @AppStorage(ThoughtTreeSeasonSelection.userDefaultsKey)
    private var seasonSelection: ThoughtTreeSeasonSelection = .automatic

    var body: some View {
        ScrollView {
            VStack(spacing: 36) {
                VStack(spacing: 18) {
                    Text("\(lesson.questions.count)\(child ? "もんちゅう" : "問中") \(correctCount)\(child ? "もん せいかい" : "問正解")")
                        .font(.largeTitle.bold())
                        .foregroundStyle(season.cardPrimaryTextColor)
                        .multilineTextAlignment(.center)
                    Text(resultMessage)
                        .foregroundStyle(season.cardMutedTextColor)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }

                VStack(spacing: 16) {
                    Button(action: restart) {
                        Label(child ? "もういちど" : "もう一度", systemImage: "arrow.counterclockwise")
                            .font(.title3.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                    }
                    .buttonStyle(.borderedProminent)

                    if let nextLesson {
                        Button { onNavigate(.lesson(nextLesson)) } label: {
                            Label(child ? "つぎの れっすんへ" : "次のレッスンへ", systemImage: "arrow.right.circle.fill")
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                        }
                        .buttonStyle(.bordered)
                    }

                    Button { onNavigate(nil) } label: {
                        Text(child ? "れっすんを えらぶ" : "レッスン一覧へ戻る")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.plain)

                    if isPhilosopherMiniQuiz, let relatedPhilosopher {
                        Button { onNavigate(.philosopher(relatedPhilosopher)) } label: {
                            Text(child ? "この ひとへ もどる" : "哲学者ページへ戻る")
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .tint(season.learningAccentColor(at: 4))
            }
            .frame(maxWidth: 480)
            .padding(.horizontal, 24)
            .padding(.top, 48)
            .padding(.bottom, 40)
            .frame(maxWidth: .infinity)
        }
        .screenBackground()
        .navigationBarBackButtonHidden()
    }

    private var child: Bool { appSettings.ageMode == .preschool }
    private var season: ThoughtTreeSeason { seasonSelection.resolvedSeason }
    private var resultMessage: String {
        switch appSettings.ageMode {
        case .preschool:
            return correctCount == lesson.questions.count ? "よく できたね！" : "よく かんがえたね！"
        case .elementary:
            return correctCount == lesson.questions.count ? "全問正解！よくできたね。" : "おつかれさま！また考えてみよう。"
        case .juniorHigh:
            return correctCount == lesson.questions.count ? "全問正解！おつかれさま。" : "おつかれさま。気になった問いを、もう一度。"
        case .adult:
            return correctCount == lesson.questions.count ? "全問正解。おつかれさまでした。" : "おつかれさまでした。気になる問いはありましたか？"
        }
    }
}
