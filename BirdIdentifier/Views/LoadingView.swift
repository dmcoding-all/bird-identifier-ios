import SwiftUI

struct LoadingView: View {
    let message: String
    @State private var phase: CGFloat = 0

    var body: some View {
        HStack(spacing: 14) {
            dotsIndicator
            Text(message)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(.ultraThinMaterial)
        .clipShape(Capsule())
        .onAppear { animatePhase() }
    }

    private var dotsIndicator: some View {
        HStack(spacing: 5) {
            ForEach(0..<3, id: \.self) { i in
                Circle()
                    .fill(Color.white)
                    .frame(width: 7, height: 7)
                    .scaleEffect(dotScale(index: i))
                    .animation(
                        .easeInOut(duration: 0.5)
                            .repeatForever(autoreverses: true)
                            .delay(Double(i) * 0.18),
                        value: phase
                    )
            }
        }
    }

    private func dotScale(index: Int) -> CGFloat {
        phase == 1 && index == Int(phase * 2) % 3 ? 1.4 : 0.8
    }

    private func animatePhase() {
        withAnimation { phase = 1 }
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        LoadingView(message: "Identifying bird…")
    }
}
