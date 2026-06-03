import SwiftUI

struct BirdDetailView: View {
    let bird: Bird
    let image: UIImage?
    let confidence: Double
    let onSave: (() -> Void)?

    @Environment(\.dismiss) private var dismiss
    @State private var isSaved = false

    init(bird: Bird, image: UIImage? = nil, confidence: Double = 0, onSave: (() -> Void)? = nil) {
        self.bird = bird
        self.image = image
        self.confidence = confidence
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    heroSection
                    detailContent
                }
            }
            .ignoresSafeArea(edges: .top)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    saveButton
                }
            }
        }
    }

    // MARK: - Sections

    private var heroSection: some View {
        ZStack(alignment: .bottomLeading) {
            Group {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    LinearGradient(colors: [.blue.opacity(0.4), .teal.opacity(0.3)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    Image(systemName: "bird.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(.white.opacity(0.9))
                }
            }
            .frame(height: 300)
            .clipped()

            LinearGradient(colors: [.black.opacity(0.7), .clear], startPoint: .bottom, endPoint: .center)

            VStack(alignment: .leading, spacing: 4) {
                Text(bird.commonName)
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
                Text(bird.scientificName)
                    .font(.headline)
                    .italic()
                    .foregroundStyle(.white.opacity(0.85))
            }
            .padding()
        }
    }

    private var detailContent: some View {
        VStack(spacing: 20) {
            badgeRow.padding(.horizontal).padding(.top, 16)
            Divider().padding(.horizontal)
            infoGrid
            Divider().padding(.horizontal)
            aboutSection
            if !bird.funFacts.isEmpty {
                Divider().padding(.horizontal)
                funFactsSection
            }
        }
        .padding(.bottom, 32)
    }

    private var badgeRow: some View {
        HStack {
            confidenceBadge
            Spacer()
            conservationBadge
        }
    }

    private var confidenceBadge: some View {
        HStack(spacing: 6) {
            Image(systemName: "checkmark.seal.fill").foregroundStyle(.green)
            Text("\(Int(confidence * 100))% confident")
                .font(.subheadline.weight(.medium))
        }
        .padding(.horizontal, 12).padding(.vertical, 6)
        .background(Color.green.opacity(0.12))
        .clipShape(Capsule())
    }

    private var conservationBadge: some View {
        HStack(spacing: 6) {
            Image(systemName: bird.conservationStatus.icon)
                .foregroundStyle(bird.conservationStatus.color)
            Text(bird.conservationStatus.rawValue)
                .font(.subheadline.weight(.medium))
        }
        .padding(.horizontal, 12).padding(.vertical, 6)
        .background(bird.conservationStatus.color.opacity(0.12))
        .clipShape(Capsule())
    }

    private var infoGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            InfoCard(icon: "building.2.fill", title: "Family",  value: bird.family,  color: .blue)
            InfoCard(icon: "tree.fill",       title: "Habitat", value: bird.habitat, color: .green)
        }
        .padding(.horizontal)
    }

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("About", systemImage: "info.circle.fill").font(.headline)
            Text(bird.description)
                .font(.body)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal)
    }

    private var funFactsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Fun Facts", systemImage: "star.fill")
                .font(.headline)
                .padding(.horizontal)

            VStack(alignment: .leading, spacing: 10) {
                ForEach(bird.funFacts, id: \.self) { fact in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "circle.fill")
                            .font(.system(size: 6))
                            .foregroundStyle(.accentColor)
                            .padding(.top, 6)
                        Text(fact)
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                }
            }
        }
    }

    private var saveButton: some View {
        Group {
            if isSaved {
                Image(systemName: "bookmark.fill").foregroundStyle(.accentColor)
            } else if let onSave {
                Button {
                    onSave()
                    isSaved = true
                } label: {
                    Image(systemName: "bookmark")
                }
            }
        }
    }
}

// MARK: - Info Card

private struct InfoCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: icon)
                .font(.caption.weight(.semibold))
                .foregroundStyle(color)
            Text(value)
                .font(.subheadline)
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(color.opacity(0.08))
        .cornerRadius(12)
    }
}
