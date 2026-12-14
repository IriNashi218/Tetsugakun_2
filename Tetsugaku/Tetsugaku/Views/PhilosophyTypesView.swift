import SwiftUI

//哲学の種類
struct PhilosophyTypesView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("哲学という大きな木には、いろいろな問いの枝があります。名前よりも、どんな問いを考えるのかに注目してみましょう。")
                    .foregroundStyle(.secondary)
                
                PhilosophyTypeDiagramView()
            }
            .padding()
        }
        .screenBackground()
        .navigationTitle("哲学の種類")
        .navigationBarTitleDisplayMode(.inline)
    }
}
