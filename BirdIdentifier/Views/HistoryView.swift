import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \IdentificationResult.date, order: .reverse) private var results: [IdentificationResult]

    @State private var searchText = ""
    @State private var selectedResult: IdentificationResult?
    @State private var showDeleteAllConfirm = false

    private var filteredResults: [IdentificationResult] {
        guard !searchText.isEmpty else { return results }
        return results.filter {
            $0.commonName.localizedCaseInsensitiveContains(searchText) ||
            $0.scientificName.localizedCaseInsensitiveContains(searchText) ||
            $0.family.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if results.isEmpty {
                    emptyState
                } else {
                    list
                }
            }
            .navigationTitle("My Sightings")
            .searchable(text: $searchText, prompt: "Search birds…")
            .toolbar {
                if !results.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(role: .destructive) {
                            showDeleteAllConfirm = true
                        } label: {
                            Image(systemName: "trash")
                        }
                    }
                }
            }
            .sheet(item: $selectedResult) { result in
                BirdDetailView(
                    bird: result.bird,
                    image: result.imageData.flatMap { UIImage(data: $0) },
                    confidence: result.confidence
                )
            }
            .confirmationDialog(
                "Delete all \(results.count) sighting\(results.count == 1 ? "" : "s")?",
                isPresented: $showDeleteAllConfirm,
                titleVisibility: .visible
            ) {
                Button("Delete All", role: .destructive) {
                    try? PersistenceManager.shared.deleteAllResults(context: modelContext)
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    // MARK: - List

    private var list: some View {
        List {
            ForEach(filteredResults) { result in
                Button { selectedResult = result } label: {
                    HistoryRowView(result: result)
                }
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
            }
            .onDelete(perform: deleteResults)
        }
        .listStyle(.plain)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "bird.fill")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            Text("No Sightings Yet")
                .font(.title2.bold())
            Text("Identify birds with your camera\nand they'll appear here.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxHeight: .infinity)
    }

    private func deleteResults(at offsets: IndexSet) {
        for index in offsets {
            PersistenceManager.shared.deleteResult(filteredResults[index], context: modelContext)
        }
    }
}

// MARK: - Row

private struct HistoryRowView: View {
    let result: IdentificationResult

    var body: some View {
        HStack(spacing: 12) {
            thumbnail
            info
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(12)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(14)
    }

    private var thumbnail: some View {
        Group {
            if let data = result.imageData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    Color.blue.opacity(0.12)
                    Image(systemName: "bird.fill")
                        .font(.title2)
                        .foregroundStyle(.blue)
                }
            }
        }
        .frame(width: 62, height: 62)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var info: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(result.commonName)
                .font(.headline)
                .lineLimit(1)
            Text(result.scientificName)
                .font(.subheadline)
                .italic()
                .foregroundStyle(.secondary)
                .lineLimit(1)
            HStack(spacing: 4) {
                Image(systemName: "calendar")
                    .foregroundStyle(.secondary)
                    .font(.caption)
                Text(result.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(Int(result.confidence * 100))% match")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.green)
            }
        }
    }
}
