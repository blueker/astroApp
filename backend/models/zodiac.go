package models

// ZodiacSign holds all metadata about a zodiac sign
type ZodiacSign struct {
	ID             int      `json:"id"`
	EnglishName    string   `json:"english_name"`
	ChineseName    string   `json:"chinese_name"`
	Symbol         string   `json:"symbol"`
	StartMonth     int      `json:"start_month"`
	StartDay       int      `json:"start_day"`
	EndMonth       int      `json:"end_month"`
	EndDay         int      `json:"end_day"`
	DateRange      string   `json:"date_range"`
	Element        string   `json:"element"`        // 火/土/风/水
	ElementEmoji   string   `json:"element_emoji"`  // 🔥/🌍/💨/💧
	RulingPlanet   string   `json:"ruling_planet"`  // 守护星
	Traits         []string `json:"traits"`         // 性格特点
	Strengths      []string `json:"strengths"`      // 优点
	Weaknesses     []string `json:"weaknesses"`     // 缺点
	LuckyNumbers   []int    `json:"lucky_numbers"`  // 幸运数字
	LuckyColors    []string `json:"lucky_colors"`   // 幸运颜色
	LuckyDays      []string `json:"lucky_days"`     // 幸运日
	CompatibleWith []string `json:"compatible_with"` // 相配星座
	Description    string   `json:"description"`    // 综合描述
}

// HoroscopeResponse is the response for /api/horoscope/:sign/today
type HoroscopeResponse struct {
	Sign        string         `json:"sign"`
	ChineseName string         `json:"chinese_name"`
	Date        string         `json:"date"`
	Overall     int            `json:"overall"`   // 1-5 stars
	Love        int            `json:"love"`
	Career      int            `json:"career"`
	Wealth      int            `json:"wealth"`
	Health      int            `json:"health"`
	Description string         `json:"description"`
	LuckyNumber int            `json:"lucky_number"`
	LuckyColor  string         `json:"lucky_color"`
	Advice      string         `json:"advice"`
}

// CompatibilityResponse is the response for /api/compatibility/:sign1/:sign2
type CompatibilityResponse struct {
	Sign1       string `json:"sign1"`
	Sign2       string `json:"sign2"`
	Chinese1    string `json:"chinese1"`
	Chinese2    string `json:"chinese2"`
	Score       int    `json:"score"`       // 0-100
	Level       string `json:"level"`       // 天作之合/相辅相成/普通/需要努力
	LoveScore   int    `json:"love_score"`
	FriendScore int    `json:"friend_score"`
	WorkScore   int    `json:"work_score"`
	Analysis    string `json:"analysis"`
	Tips        string `json:"tips"`
}

// BirthdayResponse is the response for /api/birthday
type BirthdayResponse struct {
	Date        string `json:"date"`
	Sign        string `json:"sign"`
	ChineseName string `json:"chinese_name"`
	Symbol      string `json:"symbol"`
	DateRange   string `json:"date_range"`
	Element     string `json:"element"`
	Description string `json:"description"`
}

// FortuneRequest is the request body for POST /api/fortune
type FortuneRequest struct {
	Sign     string `json:"sign" binding:"required"`
	Question string `json:"question"`
	Aspect   string `json:"aspect"` // love/career/wealth/health/general
}

// FortuneResponse is the response for POST /api/fortune
type FortuneResponse struct {
	Sign        string `json:"sign"`
	ChineseName string `json:"chinese_name"`
	Aspect      string `json:"aspect"`
	Fortune     string `json:"fortune"`
	Advice      string `json:"advice"`
	LuckySymbol string `json:"lucky_symbol"`
}

// ErrorResponse is a standard error response
type ErrorResponse struct {
	Error   string `json:"error"`
	Message string `json:"message"`
}
