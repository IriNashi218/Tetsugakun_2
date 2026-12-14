import SwiftUI

//音声入力
struct VoiceInputButton: View {
    @EnvironmentObject private var appSettings: AppSettingsStore
    @StateObject private var speech = SpeechInputManager()
    @Binding var text: String
    var compact = false
    @State private var textBeforeRecording = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Button {
                if speech.isRecording {
                    speech.stopRecording()
                } else {
                    textBeforeRecording = text
                    speech.startRecording()
                }
            } label: {
                Label(
                    speech.isRecording ? copy.text("停止", preschool: "とめる") : copy.text("音声で入力", preschool: "はなして いれる"),
                    systemImage: speech.isRecording ? "stop.circle.fill" : "mic.fill"
                )
            }
            .buttonStyle(.bordered)
            .font(compact ? .caption : .body)
            .controlSize(compact ? .small : .regular)
            .tint(speech.isRecording ? .red : .accentColor)
            
            if let error = speech.errorMessage {
                Text(copy.isPreschool ? preschoolError(for: error) : "音声入力を使うには、マイクと音声認識の許可が必要です。")
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
        .onChange(of: speech.recognizedText) { _, recognized in
            guard !recognized.isEmpty else { return }
            let separator = textBeforeRecording.isEmpty || textBeforeRecording.last?.isWhitespace == true ? "" : " "
            text = textBeforeRecording + separator + recognized
        }
        .onDisappear { speech.stopRecording() }
    }
    
    private var copy: AgeModeTextProvider { appSettings.ageMode.uiText }
    private func preschoolError(for error: String) -> String {
        error.contains("許可") ? "マイクを つかっていいか おとなに きいてね。" : "うまく きこえなかったよ。"
    }
}
