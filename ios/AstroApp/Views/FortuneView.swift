import SwiftUI

// MARK: - FortuneView

struct FortuneView: View {
    @EnvironmentObject private var apiService: APIService

    @State private var selectedSign: ZodiacSign = ZodiacSign.all[0]
    @State private var selectedAspect: FortuneAspect = .general
    @State private var questionText: String = ""
    @State private var fortune: Fortune? = nil
    @State private var isLoading = false
    @State private var resultOpacity: Double = 0
    @State private var resultOffset: CGFloat = 30
    @State private var crystalBallScale: CGFloat = 1.0
    @State private var crystalGlowing = false
    @FocusState private var isKeyboardFocused: Bool

    private let characterLimit = 100

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    topHeader
                        .padding(.bottom, 24)

                    inputSection
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)

                    askButton
                        .padding(.horizontal, 20)
                        .padding(.bottom, 28)

                    if isLoading {
                        loadingOracle
                            .padding(.horizontal, 20)
                    } else if let fortune = fortune {
                        fortuneResultSection(fortune)
                            .opacity(resultOpacity)
                            .offset(y: resultOffset)
                            .padding(.horizontal, 20)
                    }

                    Spacer(minLength: 100)
                }
            }
            .onTapGesture { isKeyboardFocused = false }
        }
    }

    // MARK: - Top Header

    private var topHeader: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#1E0035"), AppTheme.background],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 200)

            VStack(spacing: 12) {
                // Crystal ball
                ZStack {
                    // Outer glow
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    AppTheme.accentBright.opacity(crystalGlowing ? 0.4 : 0.2),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 20,
                                endRadius: 50
                            )
                        )
                        .frame(width: 100, height: 100)
                        .animation(
                            .easeInOut(duration: 1.8).repeatForever(autoreverses: true),
                            value: crystalGlowing
                        )

                    // Crystal ball body
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color.white.opacity(0.2),
                                    AppTheme.accent.opacity(0.6),
                                    Color(hex: "#1E0035").opacity(0.9)
                                ],
                                center: UnitPoint(x: 0.35, y: 0.35),
                                startRadius: 5,
                                endRadius: 35
                            )
                        )
                        .frame(width: 68, height: 68)
                        .overlay(
                            Circle().stroke(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.4), AppTheme.accent.opacity(0.2)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                        )
                        .shadow(color: AppTheme.accent.opacity(0.6), radius: 16)
                        .scaleEffect(crystalBallScale)
                        .animation(
                            .easeInOut(duration: 2.2).repeatForever(autoreverses: true),
                            value: crystalBallScale
                        )

                    Text("🔮")
                        .font(.system(size: 28))
                }
                .onAppear {
                    crystalGlowing = true
                    crystalBallScale = 1.05
                }

                Text("AI 占星测运")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)

                Text("提问宇宙，聆听星辰的智慧")
                    .font(.system(size: 12))
                    .foregroundColor(AppTheme.textSecondary)
            }
        }
        .frame(height: 200)
        .clipped()
    }

    // MARK: - Input Section

    private var inputSection: some View {
        VStack(spacing: 16) {
            // Sign picker
            signPickerRow

            // Aspect picker
            aspectPickerRow

            // Question text field
            questionField
        }
    }

    private var signPickerRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("选择星座", systemImage: "sparkles")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(AppTheme.textSecondary)

            ZodiacSignPicker(selectedSign: $selectedSign, label: "选择你的星座")
        }
    }

    private var aspectPickerRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("运势方向", systemImage: "scope")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(AppTheme.textSecondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(FortuneAspect.allCases, id: \.rawValue) { aspect in
                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                selectedAspect = aspect
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Text(aspect.emoji)
                                    .font(.system(size: 14))
                                Text(aspect.displayName)
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(
                                        selectedAspect == aspect ? AppTheme.background : AppTheme.textSecondary
                                    )
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(
                                selectedAspect == aspect
                                    ? AppTheme.gold
                                    : AppTheme.cardBG
                            )
                            .cornerRadius(20)
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(
                                        selectedAspect == aspect ? AppTheme.gold : AppTheme.cardStroke,
                                        lineWidth: 1
                                    )
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 2)
            }
        }
    }

    private var questionField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("提出你的问题（选填）", systemImage: "questionmark.bubble.fill")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(AppTheme.textSecondary)

            ZStack(alignment: .bottomTrailing) {
                ZStack(alignment: .topLeading) {
                    TextEditor(text: $questionText)
                        .focused($isKeyboardFocused)
                        .scrollContentBackground(.hidden)
                        .background(Color.clear)
                        .foregroundColor(AppTheme.textPrimary)
                        .font(.system(size: 14))
                        .frame(minHeight: 90, maxHeight: 140)
                        .onChange(of: questionText) { newValue in
                            if newValue.count > characterLimit {
                                questionText = String(newValue.prefix(characterLimit))
                            }
                        }

                    if questionText.isEmpty {
                        Text("例如：我近期的感情运势如何？工作上会有新机遇吗？")
                            .font(.system(size: 13))
                            .foregroundColor(AppTheme.textMuted)
                            .padding(.top, 8)
                            .padding(.leading, 4)
                            .allowsHitTesting(false)
                    }
                }
                .padding(12)
                .background(AppTheme.cardBG)
                .cornerRadius(14)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(
                            isKeyboardFocused ? AppTheme.accent : AppTheme.cardStroke,
                            lineWidth: isKeyboardFocused ? 1.5 : 1
                        )
                )

                // Character count
                Text("\(questionText.count)/\(characterLimit)")
                    .font(.system(size: 10))
                    .foregroundColor(questionText.count > 80 ? AppTheme.gold : AppTheme.textMuted)
                    .padding(.trailing, 10)
                    .padding(.bottom, 8)
            }
        }
    }

    // MARK: - Ask Button

    private var askButton: some View {
        Button {
            isKeyboardFocused = false
            Task { await askFortune() }
        } label: {
            HStack(spacing: 10) {
                if isLoading {
                    ProgressView()
                        .tint(AppTheme.background)
                        .scaleEffect(0.8)
                } else {
                    Image(systemName: "wand.and.stars")
                        .font(.system(size: 18))
                }
                Text(isLoading ? "星辰正在回应..." : "请求星辰指引")
                    .font(.system(size: 17, weight: .bold))
            }
            .foregroundColor(AppTheme.background)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                Group {
                    if isLoading {
                        LinearGradient(
                            colors: [AppTheme.accent.opacity(0.6), AppTheme.accentBright.opacity(0.6)],
                            startPoint: .leading, endPoint: .trailing
                        )
                    } else {
                        LinearGradient(
                            colors: [AppTheme.accentBright, AppTheme.accent, Color(hex: "#5B1D6B")],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    }
                }
            )
            .cornerRadius(20)
            .shadow(
                color: AppTheme.accent.opacity(isLoading ? 0.2 : 0.5),
                radius: 16, x: 0, y: 8
            )
        }
        .disabled(isLoading)
        .animation(.easeInOut(duration: 0.3), value: isLoading)
    }

    // MARK: - Loading Oracle

    private var loadingOracle: some View {
        VStack(spacing: 20) {
            ZStack {
                ForEach(0..<4, id: \.self) { i in
                    Circle()
                        .stroke(AppTheme.accent.opacity(0.3), lineWidth: 1)
                        .frame(
                            width: CGFloat(50 + i * 25),
                            height: CGFloat(50 + i * 25)
                        )
                        .scaleEffect(isLoading ? 1.2 : 0.8)
                        .opacity(isLoading ? 0 : 0.5)
                        .animation(
                            .easeOut(duration: 1.2)
                            .repeatForever(autoreverses: false)
                            .delay(Double(i) * 0.25),
                            value: isLoading
                        )
                }

                Text("🔮")
                    .font(.system(size: 36))
            }
            .frame(height: 140)

            VStack(spacing: 6) {
                Text("星辰正在感应...")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(AppTheme.textSecondary)
                Text("宇宙的回答即将揭晓")
                    .font(.system(size: 12))
                    .foregroundColor(AppTheme.textMuted)
            }
        }
        .padding(.vertical, 20)
    }

    // MARK: - Fortune Result

    private func fortuneResultSection(_ fortune: Fortune) -> some View {
        VStack(spacing: 16) {
            // Header card
            resultHeaderCard(fortune)

            // Main reading card
            readingCard(fortune)

            // Advice card
            adviceCard(fortune)

            // Lucky info
            luckyInfoCard(fortune)

            // Timestamp
            timestampLabel(fortune)
        }
    }

    private func resultHeaderCard(_ fortune: Fortune) -> some View {
        HStack(spacing: 16) {
            // Aspect icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [AppTheme.accent.opacity(0.4), AppTheme.backgroundAlt],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)

                Text(fortune.aspectEnum.emoji)
                    .font(.system(size: 28))
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(selectedSign.emoji).font(.system(size: 18))
                    Text(fortune.signName)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                }
                Text(fortune.aspectEnum.displayName + " · AI 占星")
                    .font(.system(size: 12))
                    .foregroundColor(AppTheme.textMuted)
            }

            Spacer()

            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 20))
                .foregroundColor(AppTheme.gold)
        }
        .cardStyle()
    }

    private func readingCard(_ fortune: Fortune) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            // Question (if any)
            if !fortune.question.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Label("你的问题", systemImage: "bubble.left.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(AppTheme.textMuted)
                    Text(fortune.question)
                        .font(.system(size: 13))
                        .foregroundColor(AppTheme.textSecondary)
                        .italic()
                        .padding(10)
                        .background(AppTheme.backgroundAlt)
                        .cornerRadius(10)
                }
            }

            Divider().background(AppTheme.cardStroke)

            // Reading
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "wand.and.stars.inverse")
                        .foregroundColor(AppTheme.gold)
                    Text("星辰解读")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                }

                Text(fortune.reading)
                    .font(.system(size: 14))
                    .foregroundColor(AppTheme.textSecondary)
                    .lineSpacing(6)
            }
        }
        .cardStyle()
    }

    private func adviceCard(_ fortune: Fortune) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "lightbulb.max.fill")
                    .foregroundColor(AppTheme.gold)
                Text("行动指引")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
            }

            Text(fortune.advice)
                .font(.system(size: 14))
                .foregroundColor(AppTheme.textSecondary)
                .lineSpacing(6)
                .padding(12)
                .background(
                    LinearGradient(
                        colors: [AppTheme.accent.opacity(0.1), AppTheme.gold.opacity(0.06)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(AppTheme.accent.opacity(0.2), lineWidth: 1)
                )
        }
        .cardStyle()
    }

    private func luckyInfoCard(_ fortune: Fortune) -> some View {
        HStack(spacing: 0) {
            // Lucky element
            VStack(spacing: 6) {
                Image(systemName: "leaf.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.green)
                Text("幸运元素")
                    .font(.system(size: 10))
                    .foregroundColor(AppTheme.textMuted)
                Text(fortune.luckyElement)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(AppTheme.textPrimary)
            }
            .frame(maxWidth: .infinity)

            Rectangle()
                .fill(AppTheme.cardStroke)
                .frame(width: 1, height: 60)

            // Auspicious time
            VStack(spacing: 6) {
                Image(systemName: "clock.fill")
                    .font(.system(size: 20))
                    .foregroundColor(AppTheme.gold)
                Text("吉时")
                    .font(.system(size: 10))
                    .foregroundColor(AppTheme.textMuted)
                Text(fortune.auspiciousTime)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(AppTheme.textPrimary)
            }
            .frame(maxWidth: .infinity)
        }
        .cardStyle(padding: 14)
    }

    private func timestampLabel(_ fortune: Fortune) -> some View {
        HStack {
            Image(systemName: "clock.badge.checkmark")
                .font(.system(size: 11))
                .foregroundColor(AppTheme.textMuted)
            Text("占卜时间：\(fortune.timestamp)")
                .font(.system(size: 11))
                .foregroundColor(AppTheme.textMuted)
        }
        .padding(.bottom, 8)
    }

    // MARK: - Data Loading

    private func askFortune() async {
        withAnimation(.easeOut(duration: 0.2)) {
            resultOpacity = 0
            resultOffset = 30
        }
        isLoading = true
        fortune = nil

        do {
            let result = try await apiService.fetchFortune(
                signId: selectedSign.id,
                aspect: selectedAspect,
                question: questionText
            )
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                fortune = result
                resultOpacity = 1
                resultOffset = 0
            }
        } catch {
            // Construct a local fallback fortune
            let now = DateFormatter.localizedString(from: Date(), dateStyle: .medium, timeStyle: .short)
            let fallback = Fortune(
                id: UUID().uuidString,
                signId: selectedSign.id,
                signName: selectedSign.name,
                aspect: selectedAspect.rawValue,
                question: questionText,
                reading: generateLocalReading(),
                advice: generateLocalAdvice(),
                luckyElement: ["木", "火", "土", "金", "水"].randomElement() ?? "木",
                auspiciousTime: ["子时 (23-1时)", "卯时 (5-7时)", "午时 (11-13时)", "酉时 (17-19时)"].randomElement() ?? "午时",
                timestamp: now
            )
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                fortune = fallback
                resultOpacity = 1
                resultOffset = 0
            }
        }
        isLoading = false
    }

    private func generateLocalReading() -> String {
        let sign = selectedSign
        let aspect = selectedAspect
        switch aspect {
        case .love:
            return "根据星象分析，\(sign.name)近期在感情方面受到金星和月亮的双重护佑。你散发出的魅力正在吸引他人的目光，此时是建立深厚情感连接的好时机。保持真诚与开放的心态，让缘分自然流淌。"
        case .career:
            return "当前\(sign.name)的事业宫受木星扩张力量影响，工作上的努力将会获得上司或贵人的认可。建议主动承担新的挑战，你的判断力与执行力正处于高峰状态。"
        case .wealth:
            return "\(sign.name)的财帛宫显示近期有意外之财的可能。同时，务必避免冲动消费，理性规划资产配置。投资前需详加研究，谨慎决策将带来稳定回报。"
        case .health:
            return "星象提示\(sign.name)近期需特别关注作息规律，避免熬夜透支体力。适当的户外运动和冥想有助于调节身心平衡。注意饮食清淡，远离刺激性食物。"
        case .general:
            return "综合来看，\(sign.name)近期运势整体向好。守护星带来积极的能量流动，你的直觉判断十分可靠。勇敢迈出计划已久的步伐，宇宙正在为你铺路。"
        }
    }

    private func generateLocalAdvice() -> String {
        let advices = [
            "保持内心平静，以清醒的头脑应对一切变化，相信自己的力量。",
            "多与亲近之人交流，分享内心感受，他人的支持将成为你前进的动力。",
            "静心冥想，聆听内心的声音，答案往往藏在最安静的角落。",
            "不要害怕改变，顺应星象的指引，每一次转变都是成长的契机。",
            "珍惜当下的美好，感恩已经拥有的一切，丰盛的心态将吸引更多福祉。"
        ]
        return advices.randomElement() ?? advices[0]
    }
}

// MARK: - Preview

#Preview {
    FortuneView()
        .environmentObject(APIService())
        .preferredColorScheme(.dark)
}
