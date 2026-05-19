package handlers

import (
	"fmt"
	"net/http"
	"strings"

	"astroapp/backend/data"
	"astroapp/backend/models"

	"github.com/gin-gonic/gin"
)

// GetCompatibility returns compatibility between two zodiac signs
func GetCompatibility(c *gin.Context) {
	sign1 := strings.ToLower(c.Param("sign1"))
	sign2 := strings.ToLower(c.Param("sign2"))

	zodiac1, found1 := data.ZodiacByEnglish(sign1)
	if !found1 {
		c.JSON(http.StatusNotFound, models.ErrorResponse{
			Error:   "未找到星座",
			Message: "无效的星座名称：" + sign1 + "。请使用英文名称，如 aries、taurus 等。",
		})
		return
	}

	zodiac2, found2 := data.ZodiacByEnglish(sign2)
	if !found2 {
		c.JSON(http.StatusNotFound, models.ErrorResponse{
			Error:   "未找到星座",
			Message: "无效的星座名称：" + sign2 + "。请使用英文名称，如 aries、taurus 等。",
		})
		return
	}

	score := calculateCompatibilityScore(zodiac1, zodiac2)
	loveScore := calculateLoveScore(zodiac1, zodiac2)
	friendScore := calculateFriendScore(zodiac1, zodiac2)
	workScore := calculateWorkScore(zodiac1, zodiac2)

	level := getCompatibilityLevel(score)
	analysis, tips := getCompatibilityAnalysis(zodiac1, zodiac2, score)

	response := models.CompatibilityResponse{
		Sign1:       zodiac1.EnglishName,
		Sign2:       zodiac2.EnglishName,
		Chinese1:    zodiac1.ChineseName,
		Chinese2:    zodiac2.ChineseName,
		Score:       score,
		Level:       level,
		LoveScore:   loveScore,
		FriendScore: friendScore,
		WorkScore:   workScore,
		Analysis:    analysis,
		Tips:        tips,
	}

	c.JSON(http.StatusOK, gin.H{
		"success": true,
		"data":    response,
	})
}

// calculateCompatibilityScore computes the overall compatibility score (0-100)
func calculateCompatibilityScore(z1, z2 models.ZodiacSign) int {
	// Base score from element compatibility
	elementScore := 50
	if elemMap, ok := data.ElementCompatibility[z1.Element]; ok {
		if score, ok := elemMap[z2.Element]; ok {
			elementScore = score
		}
	}

	// Bonus for traditionally compatible signs
	compatBonus := 0
	for _, compatSign := range z1.CompatibleWith {
		if compatSign == z2.EnglishName {
			compatBonus = 15
			break
		}
	}

	// Check reverse compatibility too
	if compatBonus == 0 {
		for _, compatSign := range z2.CompatibleWith {
			if compatSign == z1.EnglishName {
				compatBonus = 10
				break
			}
		}
	}

	// Penalty for same sign (can work but challenging)
	samePenalty := 0
	if z1.EnglishName == z2.EnglishName {
		samePenalty = 5
	}

	// Ruling planet harmony bonus
	planetBonus := calculatePlanetBonus(z1.RulingPlanet, z2.RulingPlanet)

	total := elementScore + compatBonus - samePenalty + planetBonus
	if total > 100 {
		total = 100
	}
	if total < 10 {
		total = 10
	}
	return total
}

// calculatePlanetBonus gives bonus points for harmonious ruling planet combinations
func calculatePlanetBonus(p1, p2 string) int {
	harmoniousPairs := map[string][]string{
		"太阳":  {"月亮", "木星", "金星"},
		"月亮":  {"太阳", "金星", "海王星"},
		"水星":  {"水星", "天王星", "金星"},
		"金星":  {"太阳", "月亮", "水星", "木星"},
		"火星":  {"木星", "太阳"},
		"木星":  {"太阳", "火星", "金星"},
		"土星":  {"土星", "冥王星"},
		"天王星": {"水星", "土星"},
		"海王星": {"月亮", "冥王星"},
		"冥王星": {"土星", "海王星"},
	}

	if compatible, ok := harmoniousPairs[p1]; ok {
		for _, planet := range compatible {
			if planet == p2 {
				return 8
			}
		}
	}
	return 0
}

// calculateLoveScore gives a love-specific score
func calculateLoveScore(z1, z2 models.ZodiacSign) int {
	base := calculateCompatibilityScore(z1, z2)
	// Love is more influenced by element compatibility (emotion-driven)
	elementScore := 0
	if elemMap, ok := data.ElementCompatibility[z1.Element]; ok {
		if score, ok := elemMap[z2.Element]; ok {
			elementScore = score
		}
	}
	// Weight love more toward element compatibility
	loveScore := (base*2 + elementScore) / 3
	if loveScore > 100 {
		loveScore = 100
	}
	return loveScore
}

// calculateFriendScore gives a friendship-specific score
func calculateFriendScore(z1, z2 models.ZodiacSign) int {
	base := calculateCompatibilityScore(z1, z2)
	// Friendship benefits from wind element pairings and fire/wind combos
	bonus := 0
	if z1.Element == "风" || z2.Element == "风" {
		bonus = 5
	}
	friendScore := base + bonus
	if friendScore > 100 {
		friendScore = 100
	}
	return friendScore
}

// calculateWorkScore gives a work compatibility score
func calculateWorkScore(z1, z2 models.ZodiacSign) int {
	base := calculateCompatibilityScore(z1, z2)
	// Work compatibility benefits from complementary elements (fire+earth, water+earth)
	bonus := 0
	if (z1.Element == "火" && z2.Element == "土") || (z1.Element == "土" && z2.Element == "火") {
		bonus = 8
	} else if (z1.Element == "水" && z2.Element == "土") || (z1.Element == "土" && z2.Element == "水") {
		bonus = 6
	}
	workScore := base + bonus
	if workScore > 100 {
		workScore = 100
	}
	return workScore
}

// getCompatibilityLevel returns a Chinese level label based on score
func getCompatibilityLevel(score int) string {
	switch {
	case score >= 85:
		return "天作之合 ✨"
	case score >= 70:
		return "相辅相成 💕"
	case score >= 55:
		return "普通相配 🌸"
	case score >= 40:
		return "需要努力 🌱"
	default:
		return "挑战重重 ⚡"
	}
}

// getCompatibilityAnalysis returns detailed analysis and tips based on element pairing
func getCompatibilityAnalysis(z1, z2 models.ZodiacSign, score int) (string, string) {
	// Build element key (sorted to avoid duplication)
	elemKey := z1.Element + z2.Element
	// Try reverse too
	reverseKey := z2.Element + z1.Element

	var analysis, tips string

	if info, ok := data.CompatibilityAnalysis[elemKey]; ok {
		analysis = info["analysis"]
		tips = info["tips"]
	} else if info, ok := data.CompatibilityAnalysis[reverseKey]; ok {
		analysis = info["analysis"]
		tips = info["tips"]
	} else {
		// Fallback generic analysis
		analysis = fmt.Sprintf(
			"%s与%s的相遇是命运的安排。不同的星座特质带来独特的化学反应，理解与包容是一切美好关系的基础。",
			z1.ChineseName, z2.ChineseName,
		)
		tips = "保持真诚的沟通，尊重彼此的差异，用爱心和耐心经营这段关系。"
	}

	// Enrich analysis with sign-specific details
	analysis = fmt.Sprintf(
		"%s（%s）与%s（%s）的配对综合指数为 %d 分。%s",
		z1.ChineseName, z1.Symbol,
		z2.ChineseName, z2.Symbol,
		score,
		analysis,
	)

	return analysis, tips
}
