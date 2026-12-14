import SwiftUI

//途中でやめる
private struct ExitConfirmationModifier: ViewModifier {
    @EnvironmentObject private var navigationStore: AppNavigationStore
    let ageMode: AgeMode
    @State private var showsConfirmation = false
    
    private var child: Bool { ageMode == .preschool }
    
    func body(content: Content) -> some View {
        content
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showsConfirmation = true
                    } label: {
                        Image(systemName: "xmark.circle")
                            .font(.body)
                    }
                    .accessibilityLabel(child ? "やめる" : "途中で終わる")
                }
            }
            .confirmationDialog(
                child ? "やめる？" : "途中で終わりますか？",
                isPresented: $showsConfirmation,
                titleVisibility: .visible
            ) {
                Button("いいえ", role: .cancel) {}
                Button("はい", role: .destructive) {
                    navigationStore.returnHome()
                }
            } message: {
                Text(child ? "いま かいていることは ほぞんされないよ。" : "今の途中までの内容は保存されません。")
            }
    }
}

extension View {
    func exitConfirmation(ageMode: AgeMode) -> some View {
        modifier(ExitConfirmationModifier(ageMode: ageMode))
    }
}
