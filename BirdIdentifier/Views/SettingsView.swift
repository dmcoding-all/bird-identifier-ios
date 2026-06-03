import SwiftUI

struct SettingsView: View {
    @AppStorage("anthropicAPIKey")   private var apiKey            = ""
    @AppStorage("saveLocation")      private var saveLocation      = false
    @AppStorage("highQualityImages") private var highQualityImages = true

    @State private var showAPIKeyInfo = false
    @State private var apiKeyVisible  = false

    var body: some View {
        NavigationStack {
            Form {
                apiKeySection
                preferencesSection
                aboutSection
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showAPIKeyInfo) { APIKeyInfoView() }
        }
    }

    // MARK: - Sections

    private var apiKeySection: some View {
        Section {
            HStack {
                if apiKeyVisible {
                    TextField("sk-ant-…", text: $apiKey)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .font(.system(.body, design: .monospaced))
                } else {
                    SecureField("sk-ant-…", text: $apiKey)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
                Button { apiKeyVisible.toggle() } label: {
                    Image(systemName: apiKeyVisible ? "eye.slash" : "eye")
                        .foregroundStyle(.secondary)
                }
            }

            HStack {
                Circle()
                    .fill(apiKey.isEmpty ? Color.red : Color.green)
                    .frame(width: 8, height: 8)
                Text(apiKey.isEmpty ? "API key not configured" : "API key configured")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("What's this?") { showAPIKeyInfo = true }
                    .font(.caption)
            }
        } header: {
            Label("Anthropic API Key", systemImage: "key.fill")
        } footer: {
            Text("Required for bird identification. Get your free key at console.anthropic.com")
        }
    }

    private var preferencesSection: some View {
        Section {
            Toggle("Save Location with Sightings", isOn: $saveLocation)
            Toggle("High Quality Images",          isOn: $highQualityImages)
        } header: {
            Label("Privacy & Storage", systemImage: "lock.fill")
        }
    }

    private var aboutSection: some View {
        Section {
            HStack {
                Text("Version")
                Spacer()
                Text("1.0.0").foregroundStyle(.secondary)
            }
            HStack {
                Text("AI Model")
                Spacer()
                Text("Claude Opus 4").foregroundStyle(.secondary)
            }
            Link(destination: URL(string: "https://console.anthropic.com")!) {
                HStack {
                    Text("Get API Key")
                    Spacer()
                    Image(systemName: "arrow.up.right").foregroundStyle(.secondary)
                }
            }
        } header: {
            Label("About", systemImage: "info.circle.fill")
        }
    }
}

// MARK: - API Key Info Sheet

private struct APIKeyInfoView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("An API key authenticates your requests to Anthropic's Claude AI, which powers the bird identification feature in this app.")
                        .foregroundStyle(.secondary)
                } header: { Label("What is an API Key?", systemImage: "key.fill") }

                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(steps, id: \.self) { step in
                            Text(step).foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                } header: { Label("How to Get One", systemImage: "list.number") }

                Section {
                    Text("Your API key is stored securely in the iOS Keychain on your device and is never transmitted to third parties.")
                        .foregroundStyle(.secondary)
                } header: { Label("Privacy", systemImage: "lock.shield.fill") }
            }
            .navigationTitle("API Key Info")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } }
            }
        }
    }

    private let steps = [
        "1. Visit console.anthropic.com",
        "2. Create a free account",
        "3. Navigate to API Keys",
        "4. Click "Create Key"",
        "5. Copy and paste it in Settings"
    ]
}
