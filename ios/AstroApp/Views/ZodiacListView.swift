import SwiftUI

// MARK: - ZodiacListView

struct ZodiacListView: View {
    @EnvironmentObject private var apiService: APIService
    @State private var signs: [ZodiacSign] = ZodiacSign.all
    @State private var selectedSign: ZodiacSign? = nil
    @State private var isLoading = false
    @State private var errorMessage: String? = nil
    @State private var displayMode: DisplayMode = .grid
    @State private var headerScale: CGFloat = 1.0

    enum DisplayMode { case grid, list }

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        // Header banner
                        headerBanner
                            .padding(.bottom, 20)

                        // Display mode toggle
                        modeToggle
                            .padding(.horizontal, 20)
                            .padding(.bottom, 16)

                        // Signs grid or list
                        if displayMode == .grid {
                            LazyVGrid(columns: columns, spacing: 12) {
                                ForEach(signs) { sign in
                                    ZodiacCard(sign: sign) {
                                        selectedSign = sign
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                        } else {
                            LazyVStack(spacing: 10) {
                                ForEach(signs) { sign in
                                    Button {
                                        selectedSign = sign
                                    } label: {
                                        ZodiacRow(sign: sign)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                            .padding(.horizontal, 20)
                        }

                        Spacer(minLength: 100)
                    }
                }
            }
            .navigationDestination(item: $selectedSign) { sign in
                ZodiacDetailView(sign: sign)
            }
            .task {
                await loadSigns()
            }
        }
    }

    // MARK: - Header Banner

    private var headerBanner: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color(hex: "#2D0A4E"),
                    AppTheme.background
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 200)

            // Star field decoration
            GeometryReader { geo in
                ForEach(0..<20, id: \.self) { i in
                    Circle()
                        .fill(Color.white.opacity(Double.random(in: 0.2...0.6)))
                        .frame(width: CGFloat.random(in: 1...3), height: CGFloat.random(in: 1...3))
                        .position(
                            x: CGFloat.random(in: 0...geo.size.width),
                            y: CGFloat.random(in: 0...geo.size.height)
                        )
                }
            }
            .frame(height: 200)

            VStack(spacing: 10) {
                Text("✨ 黄道十二宫 ✨")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(AppTheme.gold)
                    .shadow(color: AppTheme.gold.opacity(0.5), radius: 10)
                    .scaleEffect(headerScale)
                    .onAppear {
                        withAnimation(
                            .easeInOut(duration: 2.0)
                            .repeatForever(autoreverses: true)
                        ) {
                            headerScale = 1.05
                        }
                    }

                Text("探索星座的神秘世界")
                    .font(.system(size: 14))
                    .foregroundColor(AppTheme.textSecondary)

                // Element legend
                HStack(spacing: 16) {
                    ForEach([("🔥", "火象", "火"), ("🌍", "土象", "土"), ("💨", "风象", "风"), ("💧", "水象", "水")], id: \.0) { item in
                        HStack(spacing: 4) {
                            Text(item.0).font(.system(size: 12))
                            Text(item.1)
                                .font(.system(size: 11))
                                .foregroundColor(AppTheme.elementColor(item.2))
                        }
                    }
                }
                .padding(.top, 4)
            }
        }
        .frame(height: 200)
        .clipped()
    }

    // MARK: - Mode Toggle

    private var modeToggle: some View {
        HStack {
            Text("全部星座")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(AppTheme.textPrimary)

            Spacer()

            HStack(spacing: 0) {
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        displayMode = .grid
                    }
                } label: {
                    Image(systemName: "square.grid.3x3.fill")
                        .font(.system(size: 14))
                        .foregroundColor(displayMode == .grid ? AppTheme.background : AppTheme.textMuted)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(displayMode == .grid ? AppTheme.gold : Color.clear)
                        .cornerRadius(8)
                }

                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        displayMode = .list
                    }
                } label: {
                    Image(systemName: "list.bullet")
                        .font(.system(size: 14))
                        .foregroundColor(displayMode == .list ? AppTheme.background : AppTheme.textMuted)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(displayMode == .list ? AppTheme.gold : Color.clear)
                        .cornerRadius(8)
                }
            }
            .background(AppTheme.cardBG)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(AppTheme.cardStroke, lineWidth: 1)
            )
        }
    }

    // MARK: - Load Signs

    private func loadSigns() async {
        isLoading = true
        do {
            let fetched = try await apiService.fetchAllSigns()
            withAnimation(.easeInOut) {
                signs = fetched
            }
        } catch {
            // Silently fall back to static data
            signs = ZodiacSign.all
        }
        isLoading = false
    }
}

// MARK: - Preview

#Preview {
    ZodiacListView()
        .environmentObject(APIService())
        .preferredColorScheme(.dark)
}
