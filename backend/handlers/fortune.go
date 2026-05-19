package handlers

import (
	"bytes"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"os"
	"strings"
	"time"

	"astroapp/backend/data"
	"astroapp/backend/models"

	"github.com/gin-gonic/gin"
)

// Anthropic API request/response structures
type anthropicMessage struct {
	Role    string `json:"role"`
	Content string `json:"content"`
}

type anthropicRequest struct {
	Model     string             `json:"model"`
	MaxTokens int                `json:"max_tokens"`
	System    string             `json:"system"`
	Messages  []anthropicMessage `json:"messages"`
}

type anthropicContentBlock struct {
	Type string `json:"type"`
	Text string `json:"text"`
}

type anthropicResponse struct {
	ID      string                  `json:"id"`
	Content []anthropicContentBlock `json:"content"`
	Model   string                  `json:"model"`
	Error   *anthropicError         `json:"error,omitempty"`
}

type anthropicError struct {
	Type    string `json:"type"`
	Message string `json:"message"`
}

// PostFortune handles AI fortune telling via Claude API
func PostFortune(c *gin.Context) {
	var req models.FortuneRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse{
			Error:   "请求格式错误",
			Message: "请提供有效的JSON请求体，包含 sign 字段。示例：{\"sign\": \"aries\", \"question\": \"今年感情运如何？\", \"aspect\": \"love\"}",
		})
		return
	}

	sign := strings.ToLower(req.Sign)
	zodiac, found := data.ZodiacByEnglish(sign)
	if !found {
		c.JSON(http.StatusNotFound, models.ErrorResponse{
			Error:   "未找到星座",
			Message: "无效的星座名称：" + req.Sign + "。请使用英文名称，如 aries、taurus 等。",
		})
		return
	}

	// Normalize aspect
	aspect := strings.ToLower(req.Aspect)
	if aspect == "" {
		aspect = "general"
	}
	validAspects := map[string]bool{
		"love": true, "career": true, "wealth": true,
		"health": true, "general": true,
	}
	if !validAspects[aspect] {
		aspect = "general"
	}

	aspectChinese := getAspectChinese(aspect)

	apiKey := os.Getenv("ANTHROPIC_API_KEY")
	var fortune, advice, luckySymbol string

	if apiKey == "" {
		// Return a mock fortune if no API key is configured
		fortune, advice, luckySymbol = generateMockFortune(zodiac, aspect, req.Question)
	} else {
		var err error
		fortune, advice, luckySymbol, err = callClaudeAPI(apiKey, zodiac, aspect, aspectChinese, req.Question)
		if err != nil {
			// Fallback to mock on API error
			fortune, advice, luckySymbol = generateMockFortune(zodiac, aspect, req.Question)
		}
	}

	response := models.FortuneResponse{
		Sign:        zodiac.EnglishName,
		ChineseName: zodiac.ChineseName,
		Aspect:      aspectChinese,
		Fortune:     fortune,
		Advice:      advice,
		LuckySymbol: luckySymbol,
	}

	c.JSON(http.StatusOK, gin.H{
		"success": true,
		"data":    response,
	})
}

// callClaudeAPI calls the Anthropic Claude API for a fortune reading
func callClaudeAPI(apiKey string, zodiac models.ZodiacSign, aspect, aspectChinese, question string) (string, string, string, error) {
	systemPrompt := `你是一位神秘而智慧的星座命理大师，拥有深邃的占星学知识和对宇宙能量的深刻理解。
你的预言充满诗意、神秘感和东方哲学智慧。
每次占卜都要结合星座特质、当前星象能量，给出真实、有深度的指引。
用优美流畅的中文回应，语气神秘而充满智慧，像古老的预言一般。
回应要分为"命运解读"和"行动指引"两部分。`

	today := time.Now().Format("2006年01月02日")
	var userMessage string

	if question != "" {
		userMessage = fmt.Sprintf(
			"今天是%s。我是%s（%s），守护星为%s，属于%s元素。"+
				"我想了解关于【%s】方面的运势，我的问题是：%s。"+
				"请给我一个深刻的星座占卜预言，包含命运解读（约100字）和具体的行动指引（约50字）。"+
				"最后给我一个幸运符号（一个汉字或符文）。",
			today, zodiac.ChineseName, zodiac.Symbol, zodiac.RulingPlanet,
			zodiac.Element, aspectChinese, question,
		)
	} else {
		userMessage = fmt.Sprintf(
			"今天是%s。我是%s（%s），守护星为%s，属于%s元素。"+
				"请给我关于【%s】方面的星座占卜预言，包含命运解读（约100字）和具体的行动指引（约50字）。"+
				"最后给我一个幸运符号（一个汉字或符文）。",
			today, zodiac.ChineseName, zodiac.Symbol, zodiac.RulingPlanet,
			zodiac.Element, aspectChinese,
		)
	}

	reqBody := anthropicRequest{
		Model:     "claude-haiku-4-5-20251001",
		MaxTokens: 500,
		System:    systemPrompt,
		Messages: []anthropicMessage{
			{Role: "user", Content: userMessage},
		},
	}

	reqJSON, err := json.Marshal(reqBody)
	if err != nil {
		return "", "", "", fmt.Errorf("failed to marshal request: %w", err)
	}

	httpReq, err := http.NewRequest("POST", "https://api.anthropic.com/v1/messages", bytes.NewBuffer(reqJSON))
	if err != nil {
		return "", "", "", fmt.Errorf("failed to create request: %w", err)
	}

	httpReq.Header.Set("Content-Type", "application/json")
	httpReq.Header.Set("x-api-key", apiKey)
	httpReq.Header.Set("anthropic-version", "2023-06-01")

	client := &http.Client{Timeout: 30 * time.Second}
	resp, err := client.Do(httpReq)
	if err != nil {
		return "", "", "", fmt.Errorf("HTTP request failed: %w", err)
	}
	defer resp.Body.Close()

	body, err := io.ReadAll(resp.Body)
	if err != nil {
		return "", "", "", fmt.Errorf("failed to read response: %w", err)
	}

	var apiResp anthropicResponse
	if err := json.Unmarshal(body, &apiResp); err != nil {
		return "", "", "", fmt.Errorf("failed to parse response: %w", err)
	}

	if apiResp.Error != nil {
		return "", "", "", fmt.Errorf("API error: %s", apiResp.Error.Message)
	}

	if len(apiResp.Content) == 0 {
		return "", "", "", fmt.Errorf("empty response from API")
	}

	fullText := apiResp.Content[0].Text
	fortune, advice, luckySymbol := parseFortuneResponse(fullText)
	return fortune, advice, luckySymbol, nil
}

// parseFortuneResponse splits the Claude response into fortune, advice and lucky symbol
func parseFortuneResponse(text string) (string, string, string) {
	// Try to extract sections from the response
	fortune := text
	advice := ""
	luckySymbol := "✨"

	// Look for action guidance section
	adviceMarkers := []string{"行动指引", "建议", "指引", "行动"}
	for _, marker := range adviceMarkers {
		if idx := strings.Index(text, marker); idx != -1 {
			// Split at marker
			parts := strings.SplitN(text[idx:], "\n", 2)
			if len(parts) >= 1 {
				// Everything before is the fortune
				fortune = strings.TrimSpace(text[:idx])
				if len(parts) == 2 {
					advice = strings.TrimSpace(parts[1])
				} else {
					advice = strings.TrimSpace(parts[0][len(marker):])
				}
				break
			}
		}
	}

	// Try to extract lucky symbol (last line or after "幸运符号")
	lines := strings.Split(text, "\n")
	for i := len(lines) - 1; i >= 0; i-- {
		line := strings.TrimSpace(lines[i])
		if strings.Contains(line, "幸运符号") || strings.Contains(line, "幸运") {
			// Extract the symbol from the line
			for _, char := range line {
				r := rune(char)
				// Chinese characters or special symbols
				if (r >= 0x4E00 && r <= 0x9FFF) || r == '✨' || r == '⭐' || r == '🌟' {
					luckySymbol = string(r)
					break
				}
			}
			break
		}
	}

	// Clean up
	if fortune == "" {
		fortune = text
	}
	if advice == "" {
		advice = "顺应星象的指引，用心感受内心的声音，相信自己的力量。"
	}

	return fortune, advice, luckySymbol
}

// generateMockFortune creates a mock fortune when no API key is available
func generateMockFortune(zodiac models.ZodiacSign, aspect, question string) (string, string, string) {
	aspectChinese := getAspectChinese(aspect)

	fortunes := map[string]map[string]string{
		"love": {
			"aries":       "火星的炽热能量在爱情领域熊熊燃烧，你的热情如同初升的太阳，无法被忽视。月圆之时，命中注定的缘分将在不经意间降临。敞开你的心扉，爱的光芒正向你奔涌而来。宇宙已将两颗心的频率调至同一轨道，相遇只是时间问题。",
			"taurus":       "金星轻柔地触碰你的心弦，爱情的音符在空气中流淌。你对美好感情的珍视与坚守，终将感动上苍。那个懂得欣赏你内心芬芳的人，正在命运的花园中悄悄接近。用你独有的温柔与耐心，等待这份来之不易的深情。",
			"gemini":       "水星在爱情宫位闪耀，你的语言魅力是最强大的武器。一次真诚的对话，将开启一段美好的情缘。放下心中那把过于理性的尺，让感性的浪潮温柔地将你淹没。命运早已在某个转角处，为你安排了一场浪漫的邂逅。",
			"cancer":       "月之女神将爱的祝福洒在你的身上，感情运势随月相涌动。你深藏的温柔是最动人的力量，无需言语，你的爱意已穿透对方的心防。珍视那些无声的时刻，最深的爱往往藏在最平凡的日常之中。",
			"leo":          "太阳之子，爱情正向你大步走来！你的自信与热情是无法抵挡的吸引力。今日星象显示，一段令人心动的缘分正在萌芽。大方地迈出第一步，宇宙支持勇敢者追求爱情。你值得最美好的爱，而它也正在寻找你。",
			"virgo":        "水星细腻的能量在感情中播下温柔的种子。不必苛求完美，爱情的美好恰恰在于那些不完美的细节。学会放下心中的标准，用欣赏而非挑剔的眼光看待感情。那颗真心在等待你的接纳，宇宙已为你们编织了共同的故事。",
			"libra":        "金星在天秤宫位流淌，爱情如音乐般和谐悦耳。你对美与平衡的追求，将引来同频共振的灵魂。不必再犹豫，那道天平已倾向了爱情的方向。两颗心的相遇，是宇宙最精妙的安排，顺应这份缘分，让爱自然流淌。",
			"scorpio":      "冥王星深邃的能量在爱情中引发蜕变。那份深入灵魂的爱，正在穿越重重迷雾向你走来。放下防备，让那面坚硬的外壳轻轻融化。真正的爱不惧深渊，只有勇于付出的心，才能接住命运给予的礼物。",
			"sagittarius":  "木星的祝福让爱情充满了冒险的色彩。一次远行或偶然的相遇，将成为爱情故事的开篇。你对自由的渴望与对爱的热情并不矛盾，真正的伴侣将是你最好的旅伴。放开步伐，爱情在远方等待着那个勇敢的你。",
			"capricorn":    "土星虽以严肃著称，却在此刻为你送上迟来但珍贵的礼物。你的真诚与坚守，终将打动那颗值得拥有的心。感情如磐石，需要时间打磨才能焕发光华。耐心等待，命运不会辜负每一个用心经营爱情的人。",
			"aquarius":     "天王星带来的缘分总是出人意料，爱情在你最意想不到的时刻悄然降临。你对人类的关怀与独特的灵魂，正在吸引一个能理解你内心世界的人。不要因为与众不同而设防，真爱欣赏的恰恰是那个独一无二的你。",
			"pisces":       "海王星的神秘光芒在爱情海洋中荡漾。你的敏感与直觉，早已感受到那份将至的深情。梦与现实在此刻交融，那个出现在你梦境与思念中的人，或许比你想象的更近。跟随内心的感应，那是宇宙在为你指路。",
		},
		"career": {
			"aries":        "火星的推进力在事业宫位全速燃烧，你的雄心与行动力将开辟出一条全新的道路。大胆提出你的想法，此刻的勇气将化为日后的成就。机会已经出现，只待你迈出那决定性的一步。天将降大任，正是你闪耀的时候。",
			"taurus":        "金牛的稳健在事业中彰显力量，你脚踏实地的努力正在厚积薄发。那份精心准备的成果，将在近期得到应有的认可与回报。保持你的节奏，不为外界的喧嚣所动摇。星象显示，贵人将在关键时刻助你一臂之力。",
			"gemini":        "水星的灵动能量在事业领域大放光彩，你的沟通与创意是今日最强的武器。一个新的想法或合作机会，将打开意想不到的大门。善用你的人脉，信息的流通是成功的关键。此刻的每一次对话，都可能成为改变命运的契机。",
			"cancer":        "月亮女神照耀事业之路，你的直觉将引领你做出正确的决策。那些关于工作的直觉感受，值得认真倾听。你对团队的关怀与体贴，将建立起难以撼动的信任关系。正是这份无形的力量，将为你的事业带来最坚实的支撑。",
			"leo":           "太阳在你的事业宫位光芒四射，展示才华的时刻已经到来。不必谦虚，你的能力配得上最耀眼的舞台。领导力将在近期得到充分的发挥，团队因你而士气高涨。宇宙已将聚光灯打在你身上，自信地接受属于你的荣耀。",
			"virgo":         "水星的精准能量在工作中如虎添翼，你的细心与分析力是无可取代的资产。那个长期耕耘的项目，即将迎来收获的时刻。你的专业性将获得上级的高度认可，晋升的曙光已在地平线升起。坚持你的标准，完美将为你带来最丰厚的回报。",
			"libra":         "金星与天秤的能量在职场中创造和谐的氛围，你的协调能力是稀缺的才华。合作项目将进展顺利，人际关系的良性循环将带来意外的机遇。公平正直的处事风格，是你最好的职业名片。宇宙认可你的付出，好运正在向你靠近。",
			"scorpio":       "冥王星的深邃力量在事业中发挥变革性影响。那些隐藏在表面之下的机遇，只有你的洞察力能够发现。一次深度的分析将揭示出改变局面的关键，把握这个时机。你的坚韧与智慧，将在这场无声的博弈中取得决定性的胜利。",
			"sagittarius":   "木星的扩张能量在事业宫位大展宏图，国际化或跨领域的机会正在向你敞开。放开视野，那些看似遥不可及的目标，此刻已近在眼前。你的热情与乐观是最强大的引擎，将推动事业达到新的高度。大格局思维是你今日最宝贵的礼物。",
			"capricorn":     "土星的祝福降临在最勤勉的摩羯身上，你多年的努力将迎来质的飞跃。那个目标不再遥远，成功的阶梯已延伸到你的脚下。稳健的策略加上坚定的执行，没有什么能阻挡你攀向顶峰。宇宙认可的，是那些从不放弃的灵魂。",
			"aquarius":      "天王星的革新力量在你的事业中引发深刻变革。那个大胆的想法，正是时代需要的答案。打破常规，用你超前的视野引领潮流，创新将成为你事业腾飞的翅膀。那些不理解你的人，终将成为你成功的见证者。",
			"pisces":        "海王星的创造能量在事业中化为独特的灵感泉源。艺术、创意或灵性相关的领域，正向你散发着神秘的召唤。相信直觉带来的灵感，它们是宇宙给予的礼物。你的独特视角将成为最宝贵的竞争优势，让才华在这个时代绽放。",
		},
		"wealth": {
			"aries":        "火星的激进能量带来财运爆发的机会，大胆的投资决策将带来丰厚回报。命运女神正对你微笑，抓住这稍纵即逝的财富时机。但切记不可贪心，见好就收，方能将好运转化为真实的财富。",
			"taurus":        "金牛的理财天赋在金星光芒的照耀下熠熠生辉，稳健的积累正在悄然化为可观的财富。那笔期待已久的收益，即将以令你惊喜的方式到来。坚守价值投资的原则，时间是你最好的盟友。",
			"gemini":        "水星的灵动信息流让你在财运上总能捷足先登。一条来自意想不到渠道的消息，将带来不可错过的财富机会。保持信息敏感度，那条改变财运的线索就藏在日常对话中。",
			"cancer":        "月亮的守护让财运如潮水般涌来。家庭相关的投资或储蓄计划，此刻值得认真考虑。你的直觉在财务上同样准确，那个心中一直在意的决定，或许正是最佳时机。",
			"leo":           "太阳的金色光芒在财运宫位熠熠生辉，意外之财有可能以最戏剧化的方式降临。你的创造力和个人魅力，正是将才华变现的最好工具。相信自己的价值，不要低估你能力所能带来的财富。",
			"virgo":         "水星精密的能量在财务管理上大显身手，你的精细规划将带来可观的财务增长。那个一直犹豫的理财方案，经过你仔细的分析，已经到了可以行动的时刻。稳健而智慧的选择，将为你带来长期的财务安全感。",
			"libra":         "金星的恩泽让财运在和谐中稳步提升，合作与共赢是今日财富增长的主旋律。一个合伙机会或联名项目，将带来超出预期的收益。保持公平的财务关系，好的声誉将为你带来源源不断的财富。",
			"scorpio":       "冥王星揭开财富的神秘面纱，那些隐藏的资产或被遗忘的收益，将在近期浮出水面。深度研究和独到的眼光，将引导你发现别人看不见的投资机会。信任你的直觉，那正是宇宙在为你指引财富之路。",
			"sagittarius":   "木星的丰盛能量在财运上大展神威，机遇比你想象的更多更广。与外国或远方相关的财务事项，将带来意外的惊喜。你的乐观和勇气，正是打开财富大门的钥匙。宇宙的丰盛正等待着你去领取。",
			"capricorn":     "土星认可你长期以来的财务纪律，丰厚的回报已在路上。那个稳健的长期投资计划，正在以你意想不到的速度增值。坚守价值，抵制诱惑，真正的财富属于那些懂得等待的人。",
			"aquarius":      "天王星带来财运上的意外转机，那些新兴领域或科技投资，将成为你财富增长的新引擎。打破传统思维，财富的新大陆正在等待那些有远见的探索者。你与众不同的视角，正是发现财富机遇的独特优势。",
			"pisces":        "海王星的神秘能量在财运中化为创意变现的灵感。艺术、创意或直觉相关的财务决策，今日受到宇宙的特别眷顾。倾听内心的声音，那里藏着通向财富的密码。善用你的直觉，它将引领你找到属于你的宝藏。",
		},
		"health": {
			"default": "宇宙的能量正在为你的身心注入活力。今日，专注于内在的平衡是最重要的事。你的身体是灵魂的圣殿，给予它应有的关爱与呵护。适度的休息与运动，将让你的能量场焕然一新，以最佳的状态迎接生命中的每一个美好。",
		},
		"general": {
			"default": "群星聚首，宇宙的智慧正在通过这次占卜向你传递。此刻，你站在命运的交叉路口，每一个选择都将书写全新的篇章。顺应内心真实的呼唤，那正是星辰为你编排的旅程。相信自己，因为宇宙从未随机，你的出现，本身就是这个世界最美的答案。",
		},
	}

	var fortune string
	if aspectMap, ok := fortunes[aspect]; ok {
		if f, ok := aspectMap[zodiac.EnglishName]; ok {
			fortune = f
		} else if f, ok := aspectMap["default"]; ok {
			fortune = f
		}
	}

	if fortune == "" {
		fortune = fmt.Sprintf(
			"宇宙的星光照耀着%s的每一步旅程。%s守护星%s正以其独特的能量为你指引方向。"+
				"在%s方面，机遇与挑战并存，用你天生的智慧与勇气，在命运编织的画布上描绘属于你的精彩。",
			zodiac.ChineseName, zodiac.ChineseName, zodiac.RulingPlanet, getAspectChinese(aspect),
		)
	}

	adviceTexts := map[string]string{
		"love":    "敞开心扉，真诚地表达内心感受。爱需要勇气，也需要智慧。",
		"career":  "专注于当下，每一步踏实的努力都是通向成功的阶梯。",
		"wealth":  "理性与直觉并重，在风险与机遇之间找到属于你的平衡点。",
		"health":  "聆听身体的声音，规律作息与内心平静是最好的养生之道。",
		"general": "顺应自然的节律，相信自己，宇宙自有最好的安排。",
	}

	advice := adviceTexts[aspect]
	if advice == "" {
		advice = "顺应星象的指引，用心感受内心的声音，相信自己的力量。"
	}

	luckySymbols := map[string]string{
		"aries": "犁", "taurus": "花", "gemini": "风", "cancer": "月",
		"leo": "日", "virgo": "麦", "libra": "秤", "scorpio": "蝎",
		"sagittarius": "弓", "capricorn": "山", "aquarius": "水", "pisces": "鱼",
	}

	luckySymbol := luckySymbols[zodiac.EnglishName]
	if luckySymbol == "" {
		luckySymbol = "✨"
	}

	return fortune, advice, luckySymbol
}

// getAspectChinese converts English aspect to Chinese
func getAspectChinese(aspect string) string {
	aspects := map[string]string{
		"love":    "感情运",
		"career":  "事业运",
		"wealth":  "财富运",
		"health":  "健康运",
		"general": "综合运势",
	}
	if chinese, ok := aspects[aspect]; ok {
		return chinese
	}
	return "综合运势"
}
