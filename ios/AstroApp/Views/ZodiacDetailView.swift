import SwiftUI

// MARK: - ZodiacDetailView

struct ZodiacDetailView: View {
    let sign: ZodiacSign

    @EnvironmentObject private var apiService: APIService
    @Environment(\.dismiss) private var dismiss

    @State private var appeared = false
    @State private var emojiScale: CGFloat = 0.5
    @State private var emojiRotation: Double = -20
    @State private var cardOffset: CGFloat = 60

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Hero section
                    heroSection
                        .padding(.bottom, 24)

                    // Info cards
                    VStack(spacing: 16) {
                        basicInfoCard
                        descriptionCard
                        traitsCard
                        strengthsWeaknessesCard
                        luckyInfoCard
                    }
                    .padding(.horizontal, 20)

                    Spacer(minLength: 100)
                }
            }
        }
        .navigationTitle(sign.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(AppTheme.background, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.1)) {
                emojiScale = 1.0
                emojiRotation = 0
                appeared = true
            }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.2)) {
                cardOffset = 0
            }
        }
    }

    // MARK: - Hero Section

    private var heroSection: some View {
        ZStack {
            // Radial glow background
            RadialGradient(
                colors: [
                    sign.elementColor.opacity(0.3),
                    AppTheme.background
                ],
                center: .center,
                startRadius: 40,
                endRadius: 200
            )
            .frame(height: 300)

            // Decorative rings
            ZStack {
                ForEach([180, 140, 100], id: \.self) { size in
                    Circle()
                        .stroke(sign.elementColor.opacity(0.12), lineWidth: 1)
                        .frame(width: CGFloat(size), height: CGFloat(size))
                }
            }

            VStack(spacing: 12) {
                // Main emoji
                Text(sign.emoji)
                    .font(.system(size: 80))
                    .scaleEffect(emojiScale)
                    .rotationEffect(.degrees(emojiRotation))
                    .shadow(color: sign.elementColor.opacity(0.5), radius: 20)

                // Symbol + Name
                HStack(spacing: 8) {
                    Text(sign.symbol)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(AppTheme.gold)
                    Text(sign.name)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                }

                // English name
                Text(sign.englishName)
                    .font(.system(size: 16))
                    .foregroundColor(AppTheme.textSecondary)
                    .italic()

                // Date range
                HStack(spacing: 6) {
                    Image(systemName: "calendar")
                        .font(.system(size: 12))
                        .foregroundColor(AppTheme.gold)
                    Text("\(sign.startDate) — \(sign.endDate)")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(AppTheme.textSecondary)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(AppTheme.cardBG)
                .cornerRadius(20)
                .overlay(
                    Capsule().stroke(AppTheme.cardStroke, lineWidth: 1)
                )
            }
            .opacity(appeared ? 1 : 0)
        }
        .frame(height: 300)
        .clipped()
    }

    // MARK: - Basic Info Card

    private var basicInfoCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(icon: "info.circle.fill", title: "基本信息")

            LazyVGrid(
                columns: [GridItem(.flexible()), GridItem(.flexible())],
                spacing: 12
            ) {
                infoTile(icon: sign.elementEmoji, label: "元素", value: sign.element + "象")
                infoTile(icon: "🪐", label: "守护星", value: sign.planet)
                infoTile(icon: "📅", label: "开始日", value: sign.startDate)
                infoTile(icon: "📅", label: "结束日", value: sign.endDate)
            }
        }
        .cardStyle()
        .offset(y: cardOffset)
        .opacity(appeared ? 1 : 0)
    }

    // MARK: - Description Card

    private var descriptionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(icon: "text.book.closed.fill", title: "星座简介")

            Text(sign.description)
                .font(.system(size: 14))
                .foregroundColor(AppTheme.textSecondary)
                .lineSpacing(6)
                .fixedSize(horizontal: false, vertical: true)
        }
        .cardStyle()
        .offset(y: cardOffset)
        .opacity(appeared ? 1 : 0)
    }

    // MARK: - Traits Card

    private var traitsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(icon: "person.fill.viewfinder", title: "性格特征")

            FlowLayout(spacing: 8) {
                ForEach(sign.traits, id: \.self) { trait in
                    Text(trait)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(AppTheme.textPrimary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(AppTheme.accent.opacity(0.2))
                        .cornerRadius(20)
                        .overlay(
                            Capsule().stroke(AppTheme.accent.opacity(0.4), lineWidth: 1)
                        )
                }
            }
        }
        .cardStyle()
        .offset(y: cardOffset)
        .opacity(appeared ? 1 : 0)
    }

    // MARK: - Strengths & Weaknesses Card

    private var strengthsWeaknessesCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader(icon: "scale.3d", title: "优势与劣势")

            HStack(alignment: .top, spacing: 16) {
                // Strengths
                VStack(alignment: .leading, spacing: 8) {
                    Label("优势", systemImage: "arrow.up.circle.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color.green.opacity(0.9))

                    ForEach(sign.strengths, id: \.self) { s in
                        HStack(spacing: 6) {
                            Circle()
                                .fill(Color.green.opacity(0.7))
                                .frame(width: 6, height: 6)
                            Text(s)
                                .font(.system(size: 12))
                                .foregroundColor(AppTheme.textSecondary)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                // Divider
                Rectangle()
                    .fill(AppTheme.cardStroke)
                    .frame(width: 1)

                // Weaknesses
                VStack(alignment: .leading, spacing: 8) {
                    Label("劣势", systemImage: "arrow.down.circle.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color.red.opacity(0.8))

                    ForEach(sign.weaknesses, id: \.self) { w in
                        HStack(spacing: 6) {
                            Circle()
                                .fill(Color.red.opacity(0.7))
                                .frame(width: 6, height: 6)
                            Text(w)
                                .font(.system(size: 12))
                                .foregroundColor(AppTheme.textSecondary)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .cardStyle()
        .offset(y: cardOffset)
        .opacity(appeared ? 1 : 0)
    }

    // MARK: - Lucky Info Card

    private var luckyInfoCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(icon: "4.alt.circle.fill", title: "幸运信息")

            // Lucky numbers
            VStack(alignment: .leading, spacing: 8) {
                Label("幸运数字", systemImage: "number.circle.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(AppTheme.gold)

                HStack(spacing: 10) {
                    ForEach(sign.luckyNumbers, id: \.self) { num in
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient.goldAccent
                                )
                                .frame(width: 36, height: 36)
                            Text("\(num)")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(AppTheme.background)
                        }
                    }
                }
            }

            Divider().background(AppTheme.cardStroke)

            // Lucky colors
            VStack(alignment: .leading, spacing: 8) {
                Label("幸运颜色", systemImage: "paintpalette.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(AppTheme.gold)

                HStack(spacing: 10) {
                    ForEach(sign.luckyColors, id: \.self) { color in
                        Text(color)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(AppTheme.textPrimary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(AppTheme.accent.opacity(0.2))
                            .cornerRadius(12)
                    }
                }
            }

            Divider().background(AppTheme.cardStroke)

            // Lucky days
            VStack(alignment: .leading, spacing: 8) {
                Label("幸运日", systemImage: "calendar.badge.checkmark")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(AppTheme.gold)

                HStack(spacing: 10) {
                    ForEach(sign.luckyDays, id: \.self) { day in
                        Text(day)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(AppTheme.gold)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 5)
                            .background(AppTheme.gold.opacity(0.15))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(AppTheme.gold.opacity(0.3), lineWidth: 1)
                            )
                    }
                }
            }
        }
        .cardStyle()
        .offset(y: cardOffset)
        .opacity(appeared ? 1 : 0)
    }

    // MARK: - Helpers

    private func sectionHeader(icon: String, title: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(AppTheme.gold)
            Text(title)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)
        }
    }

    private func infoTile(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 10) {
            Text(icon)
                .font(.system(size: 20))
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 10))
                    .foregroundColor(AppTheme.textMuted)
                Text(value)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(AppTheme.textPrimary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(AppTheme.backgroundAlt)
        .cornerRadius(10)
    }
}

// MARK: - FlowLayout (wrapping HStack)

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.replacingUnspecifiedDimensions().width, subviews: subviews, spacing: spacing)
        return result.bounds
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, frame) in result.frames.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY), proposal: .unspecified)
        }
    }

    struct FlowResult {
        var bounds = CGSize.zero
        var frames = [CGRect]()

        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var lineHeight: CGFloat = 0
            var maxX: CGFloat = 0

            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                if x + size.width > maxWidth, x > 0 {
                    x = 0
                    y += lineHeight + spacing
                    lineHeight = 0
                }
                frames.append(CGRect(origin: CGPoint(x: x, y: y), size: size))
                x += size.width + spacing
                lineHeight = max(lineHeight, size.height)
                maxX = max(maxX, x)
            }
            bounds = CGSize(width: maxX, height: y + lineHeight)
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        ZodiacDetailView(sign: ZodiacSign.all[0])
            .environmentObject(APIService())
    }
    .preferredColorScheme(.dark)
}
