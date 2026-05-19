import SwiftUI

// MARK: - HomeView (Main Tab Container)

struct HomeView: View {
    @EnvironmentObject private var apiService: APIService
    @State private var selectedTab: Tab = .zodiac

    enum Tab: Int, CaseIterable {
        case zodiac        // 星座
        case horoscope     // 今日运势
        case compatibility // 星座配对
        case fortune       // AI测运
        case birthday      // 生日查询

        var title: String {
            switch self {
            case .zodiac:        return "星座"
            case .horoscope:     return "今日运势"
            case .compatibility: return "星座配对"
            case .fortune:       return "AI测运"
            case .birthday:      return "生日查询"
            }
        }

        var icon: String {
            switch self {
            case .zodiac:        return "sparkles"
            case .horoscope:     return "sun.max.fill"
            case .compatibility: return "heart.circle.fill"
            case .fortune:       return "wand.and.stars"
            case .birthday:      return "gift.fill"
            }
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            // Background
            AppTheme.background
                .ignoresSafeArea()

            // Tab content
            TabView(selection: $selectedTab) {
                ZodiacListView()
                    .tag(Tab.zodiac)

                HoroscopeView()
                    .tag(Tab.horoscope)

                CompatibilityView()
                    .tag(Tab.compatibility)

                FortuneView()
                    .tag(Tab.fortune)

                BirthdayView()
                    .tag(Tab.birthday)
            }
            // Hide system tab bar; we use custom one
            .tabViewStyle(.page(indexDisplayMode: .never))

            // Custom tab bar
            CustomTabBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

// MARK: - Custom Tab Bar

struct CustomTabBar: View {
    @Binding var selectedTab: HomeView.Tab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(HomeView.Tab.allCases, id: \.rawValue) { tab in
                TabBarItem(
                    tab: tab,
                    isSelected: selectedTab == tab
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = tab
                    }
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 10)
        .padding(.bottom, 28) // safe area
        .background(
            ZStack {
                // frosted glass effect
                AppTheme.backgroundAlt
                LinearGradient(
                    colors: [AppTheme.accent.opacity(0.15), Color.clear],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            .overlay(
                Rectangle()
                    .fill(AppTheme.cardStroke)
                    .frame(height: 1),
                alignment: .top
            )
        )
    }
}

// MARK: - TabBarItem

struct TabBarItem: View {
    let tab: HomeView.Tab
    let isSelected: Bool
    let action: () -> Void

    @State private var bouncing = false

    var body: some View {
        Button(action: {
            bouncing = true
            action()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                bouncing = false
            }
        }) {
            VStack(spacing: 4) {
                ZStack {
                    if isSelected {
                        Circle()
                            .fill(AppTheme.accent.opacity(0.25))
                            .frame(width: 40, height: 40)
                    }

                    Image(systemName: tab.icon)
                        .font(.system(size: 20, weight: isSelected ? .semibold : .regular))
                        .foregroundColor(isSelected ? AppTheme.gold : AppTheme.textMuted)
                        .scaleEffect(bouncing ? 1.3 : 1.0)
                        .animation(
                            .spring(response: 0.3, dampingFraction: 0.5),
                            value: bouncing
                        )
                }
                .frame(height: 40)

                Text(tab.title)
                    .font(.system(size: 10, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? AppTheme.gold : AppTheme.textMuted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Preview

#Preview {
    HomeView()
        .environmentObject(APIService())
        .preferredColorScheme(.dark)
}
