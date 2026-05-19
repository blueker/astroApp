import SwiftUI

// MARK: - StarRatingView

struct StarRatingView: View {
    let score: Int          // 1-5
    var maxScore: Int = 5
    var starSize: CGFloat = 18
    var filledColor: Color = AppTheme.gold
    var emptyColor: Color  = AppTheme.textMuted
    var animated: Bool = true

    @State private var animatedScore: Int = 0

    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...maxScore, id: \.self) { index in
                Image(systemName: index <= animatedScore ? "star.fill" : "star")
                    .font(.system(size: starSize))
                    .foregroundColor(index <= animatedScore ? filledColor : emptyColor)
                    .scaleEffect(index <= animatedScore ? 1.1 : 1.0)
                    .animation(
                        animated
                            ? .spring(response: 0.3, dampingFraction: 0.6)
                                .delay(Double(index) * 0.08)
                            : .none,
                        value: animatedScore
                    )
            }
        }
        .onAppear {
            if animated {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    animatedScore = score
                }
            } else {
                animatedScore = score
            }
        }
        .onChange(of: score) { newValue in
            animatedScore = 0
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                animatedScore = newValue
            }
        }
    }
}

// MARK: - ScoreRowView

struct ScoreRowView: View {
    let label: String
    let icon: String
    let score: StarScore
    var iconColor: Color = AppTheme.gold

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(iconColor)
                .frame(width: 24)

            Text(label)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(AppTheme.textSecondary)
                .frame(width: 50, alignment: .leading)

            StarRatingView(score: score.score, starSize: 14)

            Spacer()

            Text(score.description)
                .font(.system(size: 12))
                .foregroundColor(AppTheme.textMuted)
                .lineLimit(1)
        }
    }
}

// MARK: - AnimatedProgressBar

struct AnimatedProgressBar: View {
    let value: Double        // 0.0 - 1.0
    var color: Color = AppTheme.accent
    var height: CGFloat = 8
    var animated: Bool = true

    @State private var animatedValue: Double = 0

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(AppTheme.cardStroke)
                    .frame(height: height)

                RoundedRectangle(cornerRadius: height / 2)
                    .fill(
                        LinearGradient(
                            colors: [color, color.opacity(0.7)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(
                        width: geometry.size.width * CGFloat(animatedValue),
                        height: height
                    )
                    .animation(
                        animated
                            ? .spring(response: 0.8, dampingFraction: 0.7)
                            : .none,
                        value: animatedValue
                    )
            }
        }
        .frame(height: height)
        .onAppear {
            if animated {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    animatedValue = value
                }
            } else {
                animatedValue = value
            }
        }
        .onChange(of: value) { newValue in
            animatedValue = 0
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                animatedValue = newValue
            }
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 24) {
        StarRatingView(score: 4)
        StarRatingView(score: 2, filledColor: .pink)
        AnimatedProgressBar(value: 0.75)
            .frame(height: 8)
            .padding(.horizontal)
        ScoreRowView(
            label: "爱情",
            icon: "heart.fill",
            score: StarScore(score: 4, description: "感情顺利"),
            iconColor: .pink
        )
    }
    .padding()
    .background(AppTheme.background)
    .preferredColorScheme(.dark)
}
