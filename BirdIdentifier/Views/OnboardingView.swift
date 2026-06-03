import SwiftUI

struct OnboardingView: View {
    @Binding var showOnboarding: Bool
    @State private var currentPage = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Identify Any Bird",
            subtitle: "Point your camera at a bird and get instant identification powered by Claude AI.",
            icon: "bird.fill",
            color: .blue
        ),
        OnboardingPage(
            title: "Learn & Explore",
            subtitle: "Discover fascinating facts, habitats, and conservation status for thousands of species.",
            icon: "binoculars.fill",
            color: .teal
        ),
        OnboardingPage(
            title: "Track Your Sightings",
            subtitle: "Build a personal bird journal with photos, locations, and notes.",
            icon: "book.closed.fill",
            color: .orange
        )
    ]

    var body: some View {
        ZStack {
            background
            VStack(spacing: 0) {
                pageCarousel
                bottomControls
            }
        }
    }

    // MARK: - Subviews

    private var background: some View {
        LinearGradient(
            colors: [pages[currentPage].color.opacity(0.25), Color(.systemBackground)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
        .animation(.easeInOut(duration: 0.4), value: currentPage)
    }

    private var pageCarousel: some View {
        TabView(selection: $currentPage) {
            ForEach(pages.indices, id: \.self) { index in
                OnboardingPageView(page: pages[index]).tag(index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
    }

    private var bottomControls: some View {
        VStack(spacing: 20) {
            pageIndicator
            primaryButton
            if currentPage < pages.count - 1 {
                Button("Skip") { finish() }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 32)
        .padding(.bottom, 52)
    }

    private var pageIndicator: some View {
        HStack(spacing: 8) {
            ForEach(pages.indices, id: \.self) { index in
                Capsule()
                    .fill(index == currentPage ? pages[currentPage].color : Color.secondary.opacity(0.3))
                    .frame(width: index == currentPage ? 20 : 8, height: 8)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: currentPage)
            }
        }
    }

    private var primaryButton: some View {
        Button(action: advance) {
            Text(currentPage < pages.count - 1 ? "Next" : "Get Started")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(pages[currentPage].color)
                .cornerRadius(16)
        }
        .animation(.easeInOut(duration: 0.2), value: currentPage)
    }

    // MARK: - Actions

    private func advance() {
        if currentPage < pages.count - 1 {
            withAnimation(.spring(response: 0.4)) { currentPage += 1 }
        } else {
            finish()
        }
    }

    private func finish() {
        UserDefaults.standard.set(true, forKey: "hasSeenOnboarding")
        withAnimation { showOnboarding = false }
    }
}

// MARK: - Supporting Types

private struct OnboardingPage {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
}

private struct OnboardingPageView: View {
    let page: OnboardingPage

    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            ZStack {
                Circle()
                    .fill(page.color.opacity(0.15))
                    .frame(width: 180, height: 180)
                Image(systemName: page.icon)
                    .font(.system(size: 76, weight: .medium))
                    .foregroundStyle(page.color)
            }
            VStack(spacing: 14) {
                Text(page.title)
                    .font(.title.bold())
                    .multilineTextAlignment(.center)
                Text(page.subtitle)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            Spacer()
        }
    }
}
