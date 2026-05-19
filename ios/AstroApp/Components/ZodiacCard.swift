import SwiftUI

// MARK: - ZodiacCard (grid thumbnail)

struct ZodiacCard: View {
    let sign: ZodiacSign
    var isSelected: Bool = false
    var action: (() -> Void)? = nil

    @State private var isPressed = false

    var body: some View {
        Button {
            action?()
        } label: {
            VStack(spacing: 8) {
                // Emoji / Symbol
                Text(sign.emoji)
                    .font(.system(size: 36))
                    .shadow(color: AppTheme.accent.opacity(0.6), radius: 8)

                // Zodiac symbol
                Text(sign.symbol)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(AppTheme.gold)

                // Name
                Text(sign.name)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(AppTheme.textPrimary)

                // Element badge
                HStack(spacing: 3) {
                    Text(sign.elementEmoji)
                        .font(.system(size: 10))
                    Text(sign.element)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(sign.elementColor)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(sign.elementColor.opacity(0.15))
                .cornerRadius(8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                ZStack {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(
                                LinearGradient(
                                    colors: [AppTheme.accent.opacity(0.5), AppTheme.accentBright.opacity(0.3)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    } else {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(AppTheme.cardBG)
                    }
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        isSelected ? AppTheme.gold : AppTheme.cardStroke,
                        lineWidth: isSelected ? 1.5 : 1
                    )
            )
            .shadow(
                color: isSelected ? AppTheme.accent.opacity(0.4) : Color.black.opacity(0.3),
                radius: isSelected ? 12 : 4,
                x: 0, y: 4
            )
            .scaleEffect(isPressed ? 0.95 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    withAnimation(.easeInOut(duration: 0.1)) { isPressed = true }
                }
                .onEnded { _ in
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { isPressed = false }
                }
        )
    }
}

// MARK: - ZodiacCard (compact row variant)

struct ZodiacRow: View {
    let sign: ZodiacSign
    var showChevron: Bool = true

    var body: some View {
        HStack(spacing: 14) {
            // Emoji circle
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [AppTheme.accent.opacity(0.3), AppTheme.backgroundAlt],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 48, height: 48)

                Text(sign.emoji)
                    .font(.system(size: 24))
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(sign.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(AppTheme.textPrimary)
                    Text(sign.symbol)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(AppTheme.gold)
                }
                Text(sign.dateRange)
                    .font(.system(size: 12))
                    .foregroundColor(AppTheme.textSecondary)
            }

            Spacer()

            // Element pill
            HStack(spacing: 3) {
                Text(sign.elementEmoji)
                    .font(.system(size: 12))
                Text(sign.element + "象")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(sign.elementColor)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(sign.elementColor.opacity(0.12))
            .cornerRadius(10)

            if showChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(AppTheme.textMuted)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(AppTheme.cardBG)
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(AppTheme.cardStroke, lineWidth: 1)
        )
    }
}

// MARK: - ZodiacSignPicker (inline sign selector)

struct ZodiacSignPicker: View {
    @Binding var selectedSign: ZodiacSign
    var label: String = "选择星座"

    var body: some View {
        Menu {
            ForEach(ZodiacSign.all) { sign in
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                        selectedSign = sign
                    }
                } label: {
                    Label("\(sign.emoji) \(sign.name)", systemImage: "")
                }
            }
        } label: {
            HStack(spacing: 10) {
                Text(selectedSign.emoji)
                    .font(.system(size: 22))

                VStack(alignment: .leading, spacing: 2) {
                    Text(label)
                        .font(.system(size: 10))
                        .foregroundColor(AppTheme.textMuted)
                    Text(selectedSign.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(AppTheme.textPrimary)
                }

                Spacer()

                Image(systemName: "chevron.up.chevron.down")
                    .font(.system(size: 12))
                    .foregroundColor(AppTheme.textMuted)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(AppTheme.cardBG)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(AppTheme.cardStroke, lineWidth: 1)
            )
        }
    }
}

// MARK: - Preview

#Preview {
    ScrollView {
        VStack(spacing: 16) {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(ZodiacSign.all.prefix(6)) { sign in
                    ZodiacCard(sign: sign)
                }
            }
            .padding()

            VStack(spacing: 8) {
                ForEach(ZodiacSign.all.prefix(3)) { sign in
                    ZodiacRow(sign: sign)
                }
            }
            .padding()
        }
    }
    .background(AppTheme.background)
    .preferredColorScheme(.dark)
}
