import SwiftUI

// MARK: - BirthdayView

struct BirthdayView: View {
    @EnvironmentObject private var apiService: APIService

    @State private var selectedDate: Date = {
        // Default to today but year set to 2000
        var comps = Calendar.current.dateComponents([.month, .day], from: Date())
        comps.year = 2000
        return Calendar.current.date(from: comps) ?? Date()
    }()

    @State private var revealedSign: ZodiacSign? = nil
    @State private var isLoading = false
    @State private var revealScale: CGFloat = 0.1
    @State private var revealOpacity: Double = 0
    @State private var revealRotation: Double = -30
    @State private var starburstScale: CGFloat = 0.1
    @State private var starburstOpacity: Double = 0
    @State private var buttonPulse = false
    @State private var confettiTrigger = false

    private let maxDate = Date()
    private let minDate: Date = {
        var comps = DateComponents(); comps.year = 1920; comps.month = 1; comps.day = 1
        return Calendar.current.date(from: comps) ?? Date()
    }()

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Header
                    topHeader
                        .padding(.bottom, 28)

                    // Date picker card
                    datePickerCard
                        .padding(.horizontal, 20)
                        .padding(.bottom, 28)

                    // Reveal button
                    revealButton
                        .padding(.horizontal, 20)
                        .padding(.bottom, 32)

                    // Result
                    if let sign = revealedSign {
                        revealSection(sign)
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
                colors: [Color(hex: "#1A0A3E"), AppTheme.background],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 160)

            // Floating gift emoji
            VStack(spacing: 10) {
                Text("🎂")
                    .font(.system(size: 48))
                    .shadow(color: AppTheme.gold.opacity(0.4), radius: 12)
                    .scaleEffect(buttonPulse ? 1.05 : 1.0)
                    .animation(
                        .easeInOut(duration: 2.0).repeatForever(autoreverses: true),
                        value: buttonPulse
                    )
                    .onAppear { buttonPulse = true }

                Text("生日查询星座")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)

                Text("输入你的生日，发现你的守护星座")
                    .font(.system(size: 13))
                    .foregroundColor(AppTheme.textSecondary)
            }
        }
        .frame(height: 160)
        .clipped()
    }

    // MARK: - Date Picker Card

    private var datePickerCard: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "calendar.circle.fill")
                    .foregroundColor(AppTheme.gold)
                Text("选择生日")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
                Text(formattedDate)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(AppTheme.gold)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(AppTheme.gold.opacity(0.12))
                    .cornerRadius(10)
            }

            DatePicker(
                "",
                selection: $selectedDate,
                in: minDate...maxDate,
                displayedComponents: [.date]
            )
            .datePickerStyle(.graphical)
            .accentColor(AppTheme.gold)
            .colorScheme(.dark)
            .onChange(of: selectedDate) { _ in
                // Reset reveal when date changes
                withAnimation(.easeOut(duration: 0.25)) {
                    revealOpacity = 0
                    revealScale = 0.1
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    revealedSign = nil
                }
            }
        }
        .cardStyle()
    }

    // MARK: - Reveal Button

    private var revealButton: some View {
        Button {
            triggerReveal()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "sparkles")
                    .font(.system(size: 18))
                Text(isLoading ? "查询中..." : "查看我的星座")
                    .font(.system(size: 17, weight: .bold))
                if !isLoading {
                    Image(systemName: "sparkles")
                        .font(.system(size: 18))
                }
            }
            .foregroundColor(AppTheme.background)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                LinearGradient(
                    colors: [
                        Color(hex: "#9B3DAB"),
                        Color(hex: "#7B2D8B"),
                        Color(hex: "#5B1D6B")
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(20)
            .shadow(color: AppTheme.accent.opacity(0.5), radius: 16, x: 0, y: 8)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(AppTheme.gold.opacity(0.3), lineWidth: 1)
            )
        }
        .disabled(isLoading)
        .scaleEffect(isLoading ? 0.97 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isLoading)
    }

    // MARK: - Reveal Section

    private func revealSection(_ sign: ZodiacSign) -> some View {
        VStack(spacing: 20) {
            // Starburst reveal animation
            ZStack {
                // Glow rings
                ForEach([200, 160, 120], id: \.self) { size in
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [AppTheme.gold.opacity(0.3), AppTheme.accent.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                        .frame(width: CGFloat(size), height: CGFloat(size))
                        .scaleEffect(starburstScale)
                        .opacity(starburstOpacity)
                }

                // Sign card
                VStack(spacing: 12) {
                    Text(sign.emoji)
                        .font(.system(size: 72))
                        .shadow(color: sign.elementColor.opacity(0.6), radius: 20)

                    Text(sign.symbol)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(AppTheme.gold)

                    Text(sign.name)
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)

                    Text(sign.englishName)
                        .font(.system(size: 16))
                        .italic()
                        .foregroundColor(AppTheme.textSecondary)
                }
                .scaleEffect(revealScale)
                .rotationEffect(.degrees(revealRotation))
                .opacity(revealOpacity)
            }
            .frame(height: 240)

            // Info card
            if revealOpacity > 0.5 {
                signInfoCards(sign)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }

    private func signInfoCards(_ sign: ZodiacSign) -> some View {
        VStack(spacing: 14) {
            // Date range + Element
            HStack(spacing: 12) {
                infoTile(
                    icon: "📅",
                    title: "出生日期范围",
                    value: "\(sign.startDate) — \(sign.endDate)"
                )
                infoTile(
                    icon: sign.elementEmoji,
                    title: "元素",
                    value: sign.element + "象"
                )
            }

            // Planet
            infoTileWide(icon: "🪐", title: "守护星", value: sign.planet)

            // Traits
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("✨")
                    Text("性格特征")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                }

                FlowLayout(spacing: 8) {
                    ForEach(sign.traits, id: \.self) { trait in
                        Text(trait)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(AppTheme.gold)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(AppTheme.gold.opacity(0.1))
                            .cornerRadius(16)
                            .overlay(Capsule().stroke(AppTheme.gold.opacity(0.3), lineWidth: 1))
                    }
                }
            }
            .cardStyle()

            // Description
            VStack(alignment: .leading, spacing: 8) {
                Text("🌟 星座解读")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                Text(sign.description)
                    .font(.system(size: 13))
                    .foregroundColor(AppTheme.textSecondary)
                    .lineSpacing(5)
            }
            .cardStyle()

            // Share / Save area
            HStack(spacing: 12) {
                Image(systemName: "star.fill")
                    .foregroundColor(AppTheme.gold)
                Text("你是 \(sign.name)！")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(AppTheme.gold)
                Spacer()
                Text(sign.symbol)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(AppTheme.accent)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                LinearGradient(
                    colors: [AppTheme.gold.opacity(0.1), AppTheme.accent.opacity(0.1)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(AppTheme.gold.opacity(0.2), lineWidth: 1)
            )
        }
    }

    private func infoTile(icon: String, title: String, value: String) -> some View {
        VStack(spacing: 6) {
            Text(icon).font(.system(size: 22))
            Text(title)
                .font(.system(size: 10))
                .foregroundColor(AppTheme.textMuted)
            Text(value)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(AppTheme.textPrimary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(AppTheme.cardBG)
        .cornerRadius(14)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(AppTheme.cardStroke, lineWidth: 1))
    }

    private func infoTileWide(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 14) {
            Text(icon).font(.system(size: 26))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 11))
                    .foregroundColor(AppTheme.textMuted)
                Text(value)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(AppTheme.textPrimary)
            }
            Spacer()
        }
        .cardStyle(padding: 14)
    }

    // MARK: - Computed Properties

    private var formattedDate: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "M月d日"
        return f.string(from: selectedDate)
    }

    // MARK: - Trigger Reveal

    private func triggerReveal() {
        isLoading = true
        revealedSign = nil
        revealScale = 0.1
        revealOpacity = 0
        revealRotation = -30
        starburstScale = 0.1
        starburstOpacity = 0

        Task {
            let calendar = Calendar.current
            let month = calendar.component(.month, from: selectedDate)
            let day   = calendar.component(.day,   from: selectedDate)

            var sign: ZodiacSign?
            do {
                sign = try await apiService.fetchZodiacForBirthday(month: month, day: day)
            } catch {
                sign = ZodiacSign.fromDate(selectedDate)
            }

            isLoading = false

            guard let foundSign = sign else { return }

            revealedSign = foundSign

            // Animate starburst
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                starburstScale = 1.0
                starburstOpacity = 1.0
            }

            // Animate sign card with delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
                    revealScale = 1.0
                    revealOpacity = 1.0
                    revealRotation = 0
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    BirthdayView()
        .environmentObject(APIService())
        .preferredColorScheme(.dark)
}
