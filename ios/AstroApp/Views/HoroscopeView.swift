import SwiftUI

// MARK: - HoroscopeView

struct HoroscopeView: View {
    @EnvironmentObject private var apiService: APIService

    @State private var selectedSign: ZodiacSign = ZodiacSign.all[0]
    @State private var horoscope: Horoscope? = nil
    @State private var isLoading = false
    @State private var errorMessage: String? = nil
    @State private var contentOpacity: Double = 0
    @State private var cardOffset: CGFloat = 30

    private var todayString: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy年MM月dd日"
        f.locale = Locale(identifier: "zh_CN")
        return f.string(from: Date())
    }

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Top header
                    topHeader
                        .padding(.bottom, 20)

                    // Sign picker
                    signPicker
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)

                    // Content area
                    if isLoading {
                        loadingView
                            .padding(.top, 40)
                    } else if let horoscope = horoscope {
                        horoscopeContent(horoscope)
                            .opacity(contentOpacity)
                            .offset(y: cardOffset)
                    } else if let error = errorMessage {
                        errorView(error)
                            .padding(.top, 40)
                    }

                    Spacer(minLength: 100)
                }
            }
        }
        .task(id: selectedSign.id) {
            await loadHoroscope()
        }
    }

    // MARK: - Top Header

    private var topHeader: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#2D0A4E"), AppTheme.background],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 150)

            VStack(spacing: 6) {
                HStack(spacing: 8) {
                    Image(systemName: "sun.max.fill")
                        .font(.system(size: 22))
                        .foregroundColor(AppTheme.gold)
                        .rotationEffect(.degrees(isLoading ? 360 : 0))
                        .animation(
                            isLoading
                                ? .linear(duration: 2).repeatForever(autoreverses: false)
                                : .default,
                            value: isLoading
                        )

                    Text("今日运势")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                }
                Text(todayString)
                    .font(.system(size: 13))
                    .foregroundColor(AppTheme.textSecondary)
            }
        }
        .frame(height: 150)
        .clipped()
    }

    // MARK: - Sign Picker

    private var signPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(ZodiacSign.all) { sign in
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                            selectedSign = sign
                        }
                    } label: {
                        VStack(spacing: 4) {
                            Text(sign.emoji)
                                .font(.system(size: selectedSign.id == sign.id ? 26 : 22))
                            Text(sign.name)
                                .font(.system(size: 11, weight: selectedSign.id == sign.id ? .semibold : .regular))
                                .foregroundColor(
                                    selectedSign.id == sign.id ? AppTheme.gold : AppTheme.textMuted
                                )
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(
                            selectedSign.id == sign.id
                                ? AppTheme.accent.opacity(0.3)
                                : Color.clear
                        )
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(
                                    selectedSign.id == sign.id ? AppTheme.gold.opacity(0.5) : Color.clear,
                                    lineWidth: 1
                                )
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal, 4)
        }
    }

    // MARK: - Horoscope Content

    private func horoscopeContent(_ h: Horoscope) -> some View {
        VStack(spacing: 16) {
            // Main summary card
            summaryCard(h)

            // Score cards
            scoresCard(h)

            // Description card
            descriptionCard(h)

            // Lucky info card
            luckyCard(h)

            // Advice card
            adviceCard(h)
        }
        .padding(.horizontal, 20)
    }

    private func summaryCard(_ h: Horoscope) -> some View {
        VStack(spacing: 14) {
            // Sign header
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [AppTheme.accent.opacity(0.5), AppTheme.cardBG],
                                center: .center,
                                startRadius: 10,
                                endRadius: 35
                            )
                        )
                        .frame(width: 70, height: 70)

                    Text(selectedSign.emoji)
                        .font(.system(size: 36))
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(selectedSign.symbol)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(AppTheme.gold)
                        Text(selectedSign.name)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(AppTheme.textPrimary)
                    }
                    Text(h.date)
                        .font(.system(size: 12))
                        .foregroundColor(AppTheme.textSecondary)
                    Text("今日运势指数")
                        .font(.system(size: 11))
                        .foregroundColor(AppTheme.textMuted)
                }

                Spacer()
            }

            Divider().background(AppTheme.cardStroke)

            // Overall summary
            Text(h.overall)
                .font(.system(size: 14))
                .foregroundColor(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(5)
        }
        .cardStyle()
    }

    private func scoresCard(_ h: Horoscope) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .foregroundColor(AppTheme.gold)
                Text("各项运势")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
            }

            ScoreRowView(label: "爱情", icon: "heart.fill",       score: h.love,   iconColor: .pink)
            ScoreRowView(label: "事业", icon: "briefcase.fill",   score: h.career, iconColor: .blue)
            ScoreRowView(label: "财富", icon: "yensign.circle.fill", score: h.wealth, iconColor: AppTheme.gold)
            ScoreRowView(label: "健康", icon: "cross.circle.fill", score: h.health, iconColor: .green)
        }
        .cardStyle()
    }

    private func descriptionCard(_ h: Horoscope) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "quote.opening")
                    .foregroundColor(AppTheme.accent)
                Text("今日详解")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
            }

            Text(h.description)
                .font(.system(size: 14))
                .foregroundColor(AppTheme.textSecondary)
                .lineSpacing(6)
        }
        .cardStyle()
    }

    private func luckyCard(_ h: Horoscope) -> some View {
        HStack(spacing: 0) {
            // Lucky color
            VStack(spacing: 8) {
                Image(systemName: "paintpalette.fill")
                    .font(.system(size: 22))
                    .foregroundColor(AppTheme.gold)
                Text("幸运颜色")
                    .font(.system(size: 11))
                    .foregroundColor(AppTheme.textMuted)
                Text(h.luckyColor)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(AppTheme.textPrimary)
            }
            .frame(maxWidth: .infinity)

            Rectangle()
                .fill(AppTheme.cardStroke)
                .frame(width: 1, height: 60)

            // Lucky number
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(LinearGradient.goldAccent)
                        .frame(width: 36, height: 36)
                    Text("\(h.luckyNumber)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(AppTheme.background)
                }
                Text("幸运数字")
                    .font(.system(size: 11))
                    .foregroundColor(AppTheme.textMuted)
            }
            .frame(maxWidth: .infinity)
        }
        .cardStyle(padding: 14)
    }

    private func adviceCard(_ h: Horoscope) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(AppTheme.gold)
                Text("今日建议")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
            }

            Text(h.advice)
                .font(.system(size: 14))
                .foregroundColor(AppTheme.textSecondary)
                .lineSpacing(6)
                .padding(12)
                .background(AppTheme.accent.opacity(0.08))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(AppTheme.accent.opacity(0.2), lineWidth: 1)
                )
        }
        .cardStyle()
    }

    // MARK: - Loading / Error Views

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .tint(AppTheme.gold)
                .scaleEffect(1.5)
            Text("正在获取今日运势...")
                .font(.system(size: 14))
                .foregroundColor(AppTheme.textMuted)
        }
    }

    private func errorView(_ message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "wifi.slash")
                .font(.system(size: 40))
                .foregroundColor(AppTheme.textMuted)
            Text("获取运势失败")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(AppTheme.textSecondary)
            Text(message)
                .font(.system(size: 13))
                .foregroundColor(AppTheme.textMuted)
                .multilineTextAlignment(.center)
            Button("重试") {
                Task { await loadHoroscope() }
            }
            .font(.system(size: 14, weight: .semibold))
            .foregroundColor(AppTheme.gold)
            .padding(.horizontal, 24)
            .padding(.vertical, 10)
            .background(AppTheme.gold.opacity(0.15))
            .cornerRadius(20)
        }
        .padding(24)
    }

    // MARK: - Data Loading

    private func loadHoroscope() async {
        withAnimation(.easeOut(duration: 0.2)) {
            contentOpacity = 0
            cardOffset = 30
        }
        isLoading = true
        errorMessage = nil

        do {
            let result = try await apiService.fetchHoroscope(signId: selectedSign.id)
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                horoscope = result
                contentOpacity = 1
                cardOffset = 0
            }
        } catch {
            // Use fallback data
            let fallback = Horoscope.fallback(for: selectedSign.id)
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                horoscope = fallback
                contentOpacity = 1
                cardOffset = 0
            }
        }
        isLoading = false
    }
}

// MARK: - Preview

#Preview {
    HoroscopeView()
        .environmentObject(APIService())
        .preferredColorScheme(.dark)
}
