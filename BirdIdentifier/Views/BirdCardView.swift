import SwiftUI

struct BirdCardView: View {
    let bird: Bird
    let confidence: Double
    var compact: Bool = false

    var body: some View {
        HStack(spacing: 12) {
            iconView
            textStack
            Spacer()
            confidenceIndicator
        }
        .padding(compact ? 12 : 16)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.18), lineWidth: 1)
        )
    }

    // MARK: - Subviews

    private var iconView: some View {
        let size: CGFloat = compact ? 44 : 56
        return ZStack {
            RoundedRectangle(cornerRadius: compact ? 10 : 12)
                .fill(Color.blue.opacity(0.18))
                .frame(width: size, height: size)
            Image(systemName: "bird.fill")
                .font(.system(size: compact ? 20 : 26))
                .foregroundStyle(.blue)
        }
    }

    private var textStack: some View {
        VStack(alignment: .leading, spacing: compact ? 2 : 4) {
            Text(bird.commonName)
                .font(compact ? .headline : .title3.bold())
                .foregroundStyle(.primary)
                .lineLimit(1)
            Text(bird.scientificName)
                .font(compact ? .caption : .subheadline)
                .italic()
                .foregroundStyle(.secondary)
                .lineLimit(1)
            if !compact {
                Label(bird.habitat, systemImage: "tree.fill")
                    .font(.caption)
                    .foregroundStyle(.green)
                    .lineLimit(1)
            }
        }
    }

    private var confidenceIndicator: some View {
        VStack(spacing: 2) {
            Text("\(Int(confidence * 100))%")
                .font(.headline.bold())
                .foregroundStyle(confidenceColor)
            Text("match")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(minWidth: 44)
    }

    private var confidenceColor: Color {
        switch confidence {
        case 0.8...: return .green
        case 0.5...: return .orange
        default:     return .red
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        BirdCardView(
            bird: Bird(
                commonName: "American Robin",
                scientificName: "Turdus migratorius",
                family: "Turdidae",
                habitat: "Forests, gardens, parks",
                description: "A common thrush.",
                funFacts: [],
                conservationStatus: .leastConcern
            ),
            confidence: 0.92
        )
        BirdCardView(
            bird: Bird(
                commonName: "Bald Eagle",
                scientificName: "Haliaeetus leucocephalus",
                family: "Accipitridae",
                habitat: "Near large bodies of water",
                description: "National bird of the USA.",
                funFacts: [],
                conservationStatus: .leastConcern
            ),
            confidence: 0.75,
            compact: true
        )
    }
    .padding()
}
