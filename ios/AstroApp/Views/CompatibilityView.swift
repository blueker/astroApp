import SwiftUI

// MARK: - CompatibilityView

struct CompatibilityView: View {
    @EnvironmentObject private var apiService: APIService

    @State private var sign1: ZodiacSign = ZodiacSign.all[0]
    @State private var sign2: ZodiacSign = ZodiacSign.all[6]
    @State private var compatibility: Compatibility? = nil
    @State private var isLoading = false
    @State private var hasSearched = false
    @State private var resultOpacity: Double = 0
    @State private var heartScale: CGFloat = 1.0
    @State private var heartPulsing = false

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    topHeader
                        .padding(.bottom, 24)

                    pickerSection
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)

                    matchButton
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)

                    if isLoading {
                        loadingView
                    } else if hasSearched, let compat = compatibility {
                        resultSection(compat)
                            .opacity(resultOpacity)
                            .padding(.horizontal, 20)
                    }

                    Spacer(minLength: 100)
                }
            }
        }
    }

    // MARK: - Top Header

    private var topHeader: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#3D0A3E"), AppTheme.background],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 150)

            VStack(spacing: 8) {
                HStack(spacing: 10) {
                    Image(systemName: "heart.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(Color.pink)
                    Text("星座配对")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                }
                Text("探索两个星座之间的神秘缘分")
                    .font(.system(size: 13))
                    .foregroundColor(AppTheme.textSecondary)
            }
        }
        .frame(height: 150)
        .clipped()
    }

    // MARK: - Picker Section

    private var pickerSection: some View {
        VStack(spacing: 16) {
            // Sign 1 row
            HStack(spacing: 16) {
                signPickerCard(sign: $sign1, label: "星座一")
                    .frame(maxWidth: .infinity)

                // Heart icon in middle
                VStack(spacing: 4) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.pink)
                        .scaleEffect(heartPulsing ? 1.2 : 1.0)
                        .animation(
                            .easeInOut(duration: 0.8).repeatForever(autoreverses: true),
                            value: heartPulsing
                        )
                        .onAppear { heartPulsing = true }

                    Text("配对")
                        .font(.system(size: 10))
                        .foregroundColor(AppTheme.textMuted)
                }
                .frame(width: 50)

                signPickerCard(sign: $sign2, label: "星座二")
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private func signPickerCard(sign: Binding<ZodiacSign>, label: String) -> some View {
        Menu {
            ForEach(ZodiacSign.all) { s in
                Button {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        sign.wrappedValue = s
                    }
                } label: {
                    Text("\(s.emoji) \(s.name)")
                }
            }
        } label: {
            VStack(spacing: 8) {
                Text(sign.wrappedValue.emoji)
                    .font(.system(size: 40))
                    .shadow(color: AppTheme.accent.opacity(0.5), radius: 8)

                Text(sign.wrappedValue.symbol)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(AppTheme.gold)

                Text(sign.wrappedValue.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(AppTheme.textPrimary)

                Text(label)
                    .font(.system(size: 10))
                    .foregroundColor(AppTheme.textMuted)

                Image(systemName: "chevron.up.chevron.down")
                    .font(.system(size: 10))
                    .foregroundColor(AppTheme.textMuted)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(AppTheme.cardBG)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(AppTheme.cardStroke, lineWidth: 1)
            )
        }
    }

    // MARK: - Match Button

    private var matchButton: some View {
        Button {
            Task { await checkCompatibility() }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "sparkles")
                    .font(.system(size: 16))
                Text("开始配对测试")
                    .font(.system(size: 16, weight: .bold))
                Image(systemName: "sparkles")
                    .font(.system(size: 16))
            }
            .foregroundColor(AppTheme.background)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                LinearGradient(
                    colors: [AppTheme.gold, AppTheme.goldSoft],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(16)
            .shadow(color: AppTheme.gold.opacity(0.4), radius: 12, x: 0, y: 6)
        }
        .disabled(isLoading)
        .opacity(isLoading ? 0.6 : 1.0)
    }

    // MARK: - Result Section

    private func resultSection(_ compat: Compatibility) -> some View {
        VStack(spacing: 16) {
            // Overall score big card
            overallScoreCard(compat)

            // Detailed scores
            detailedScoresCard(compat)

            // Summary card
            summaryCard(compat)

            // Strengths / Challenges
            strengthsChallengesCard(compat)

            // Advice
            adviceCard(compat)
        }
    }

    private func overallScoreCard(_ compat: Compatibility) -> some View {
        VStack(spacing: 16) {
            // Signs at top
            HStack(spacing: 0) {
                // Sign 1
                VStack(spacing: 6) {
                    Text(sign1.emoji)
                        .font(.system(size: 44))
                    Text(sign1.name)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(AppTheme.textPrimary)
                }
                .frame(maxWidth: .infinity)

                // Score circle
                ZStack {
                    Circle()
                        .stroke(AppTheme.cardStroke, lineWidth: 3)
                        .frame(width: 90, height: 90)

                    Circle()
                        .trim(from: 0, to: CGFloat(compat.overallScore) / 100.0)
                        .stroke(
                            scoreColor(compat.overallScore),
                            style: StrokeStyle(lineWidth: 6, lineCap: .round)
                        )
                        .frame(width: 90, height: 90)
                        .rotationEffect(.degrees(-90))
                        .animation(.spring(response: 1.0, dampingFraction: 0.7), value: compat.overallScore)

                    VStack(spacing: 0) {
                        Text("\(compat.overallScore)")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(scoreColor(compat.overallScore))
                        Text("分")
                            .font(.system(size: 11))
                            .foregroundColor(AppTheme.textMuted)
                    }
                }
                .frame(width: 90)

                // Sign 2
                VStack(spacing: 6) {
                    Text(sign2.emoji)
                        .font(.system(size: 44))
                    Text(sign2.name)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(AppTheme.textPrimary)
                }
                .frame(maxWidth: .infinity)
            }

            // Score label
            Text(scoreLabel(compat.overallScore))
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(scoreColor(compat.overallScore))
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .background(scoreColor(compat.overallScore).opacity(0.15))
                .cornerRadius(20)
        }
        .cardStyle()
    }

    private func detailedScoresCard(_ compat: Compatibility) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: "chart.bar.xaxis")
                    .foregroundColor(AppTheme.gold)
                Text("各维度配对分数")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
            }

            scoreBar(label: "爱情指数", icon: "heart.fill",       score: compat.loveScore,       color: .pink)
            scoreBar(label: "友情指数", icon: "person.2.fill",    score: compat.friendshipScore, color: .cyan)
            scoreBar(label: "事业指数", icon: "briefcase.fill",   score: compat.workScore,       color: .blue)
        }
        .cardStyle()
    }

    private func scoreBar(label: String, icon: String, score: Int, color: Color) -> some View {
        VStack(spacing: 6) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 13))
                    .foregroundColor(color)
                Text(label)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(AppTheme.textSecondary)
                Spacer()
                Text("\(score)分")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(color)
            }
            AnimatedProgressBar(value: Double(score) / 100.0, color: color, height: 8)
        }
    }

    private func summaryCard(_ compat: Compatibility) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "text.bubble.fill")
                    .foregroundColor(AppTheme.accent)
                Text("配对总结")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
            }

            Text(compat.summary)
                .font(.system(size: 14))
                .foregroundColor(AppTheme.textSecondary)
                .lineSpacing(5)
        }
        .cardStyle()
    }

    private func strengthsChallengesCard(_ compat: Compatibility) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            // Strengths
            VStack(alignment: .leading, spacing: 8) {
                Label("契合之处", systemImage: "checkmark.seal.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.green)

                ForEach(compat.strengths, id: \.self) { strength in
                    HStack(spacing: 8) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                            .foregroundColor(.green.opacity(0.8))
                        Text(strength)
                            .font(.system(size: 13))
                            .foregroundColor(AppTheme.textSecondary)
                    }
                }
            }

            Divider().background(AppTheme.cardStroke)

            // Challenges
            VStack(alignment: .leading, spacing: 8) {
                Label("需要磨合", systemImage: "exclamationmark.triangle.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.orange)

                ForEach(compat.challenges, id: \.self) { challenge in
                    HStack(spacing: 8) {
                        Image(systemName: "exclamationmark.circle")
                            .font(.system(size: 10))
                            .foregroundColor(.orange.opacity(0.8))
                        Text(challenge)
                            .font(.system(size: 13))
                            .foregroundColor(AppTheme.textSecondary)
                    }
                }
            }
        }
        .cardStyle()
    }

    private func adviceCard(_ compat: Compatibility) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "heart.text.square.fill")
                .font(.system(size: 28))
                .foregroundColor(.pink)

            VStack(alignment: .leading, spacing: 4) {
                Text("相处建议")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(AppTheme.textMuted)
                Text(compat.advice)
                    .font(.system(size: 14))
                    .foregroundColor(AppTheme.textSecondary)
                    .lineSpacing(4)
            }
        }
        .cardStyle()
    }

    // MARK: - Loading View

    private var loadingView: some View {
        VStack(spacing: 16) {
            // Animated hearts
            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { i in
                    Image(systemName: "heart.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.pink.opacity(0.8))
                        .scaleEffect(isLoading ? 1.4 : 0.8)
                        .animation(
                            .easeInOut(duration: 0.5)
                            .repeatForever(autoreverses: true)
                            .delay(Double(i) * 0.15),
                            value: isLoading
                        )
                }
            }
            Text("正在计算星座缘分...")
                .font(.system(size: 14))
                .foregroundColor(AppTheme.textMuted)
        }
        .padding(.vertical, 40)
    }

    // MARK: - Helpers

    private func scoreColor(_ score: Int) -> Color {
        switch score {
        case 0..<40:  return .red
        case 40..<60: return .orange
        case 60..<80: return AppTheme.gold
        default:      return .green
        }
    }

    private func scoreLabel(_ score: Int) -> String {
        switch score {
        case 0..<40:  return "缘分较浅，需多磨合"
        case 40..<60: return "普通搭配，各有所长"
        case 60..<80: return "相性不错，互补共进"
        case 80..<90: return "高度契合，天生一对"
        default:      return "完美配对，天作之合"
        }
    }

    // MARK: - Data Loading

    private func checkCompatibility() async {
        isLoading = true
        hasSearched = false
        withAnimation(.easeOut(duration: 0.2)) {
            resultOpacity = 0
        }

        do {
            let result = try await apiService.fetchCompatibility(sign1Id: sign1.id, sign2Id: sign2.id)
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                compatibility = result
                hasSearched = true
                resultOpacity = 1
            }
        } catch {
            let fallback = Compatibility.fallback(sign1: sign1, sign2: sign2)
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                compatibility = fallback
                hasSearched = true
                resultOpacity = 1
            }
        }
        isLoading = false
    }
}

// MARK: - Preview

#Preview {
    CompatibilityView()
        .environmentObject(APIService())
        .preferredColorScheme(.dark)
}
