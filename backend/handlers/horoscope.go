package handlers

import (
	"fmt"
	"net/http"
	"strings"
	"time"

	"astroapp/backend/data"
	"astroapp/backend/models"

	"github.com/gin-gonic/gin"
)

// GetTodayHoroscope returns today's horoscope for a given zodiac sign
func GetTodayHoroscope(c *gin.Context) {
	sign := strings.ToLower(c.Param("sign"))

	zodiac, found := data.ZodiacByEnglish(sign)
	if !found {
		c.JSON(http.StatusNotFound, models.ErrorResponse{
			Error:   "未找到星座",
			Message: "无效的星座名称：" + sign + "。请使用英文名称，如 aries、taurus、gemini 等。",
		})
		return
	}

	now := time.Now()
	// Use day of year as seed for deterministic but daily-varied output
	dayOfYear := now.YearDay()
	// Use sign ID and day of year to create varied but deterministic ratings
	seed := (zodiac.ID * 37) + (dayOfYear * 13)

	love := deterministicRating(seed, 1, 1, 5)
	career := deterministicRating(seed, 2, 1, 5)
	wealth := deterministicRating(seed, 3, 1, 5)
	health := deterministicRating(seed, 4, 1, 5)
	overall := (love + career + wealth + health + 2) / 4 // weighted average rounded up slightly

	if overall < 1 {
		overall = 1
	}
	if overall > 5 {
		overall = 5
	}

	// Pick a description template based on day + sign
	descriptions := data.HoroscopeDescriptions[sign]
	descIndex := (dayOfYear + zodiac.ID) % len(descriptions)
	description := descriptions[descIndex]

	// Pick lucky number and color for today
	luckyNumbers := zodiac.LuckyNumbers
	luckyNumIndex := (dayOfYear + zodiac.ID*7) % len(luckyNumbers)
	luckyNumber := luckyNumbers[luckyNumIndex]

	luckyColors := zodiac.LuckyColors
	luckyColorIndex := (dayOfYear + zodiac.ID*3) % len(luckyColors)
	luckyColor := luckyColors[luckyColorIndex]

	advice := generateDailyAdvice(sign, overall, dayOfYear)

	response := models.HoroscopeResponse{
		Sign:        zodiac.EnglishName,
		ChineseName: zodiac.ChineseName,
		Date:        now.Format("2006-01-02"),
		Overall:     overall,
		Love:        love,
		Career:      career,
		Wealth:      wealth,
		Health:      health,
		Description: description,
		LuckyNumber: luckyNumber,
		LuckyColor:  luckyColor,
		Advice:      advice,
	}

	c.JSON(http.StatusOK, gin.H{
		"success": true,
		"data":    response,
	})
}

// deterministicRating generates a rating 1-5 based on seed and an offset
// This ensures different aspects get different values but remain consistent for the same day
func deterministicRating(seed, offset, min, max int) int {
	// Simple deterministic hash
	val := (seed*offset + seed + offset*17) % (max - min + 1)
	if val < 0 {
		val = -val
	}
	return val + min
}

// generateDailyAdvice creates a daily advice string based on overall rating
func generateDailyAdvice(sign string, overall, dayOfYear int) string {
	highAdvice := []string{
		"今日星象大吉，把握难得的好运，主动出击，好事成双。",
		"天时地利人和，你的努力今日将结出丰硕的果实。",
		"吉星高照，自信前行，你的光芒今日无可阻挡。",
		"宇宙的能量与你同在，相信自己，一切皆有可能。",
		"好运如影随形，放开手脚大胆去做，成功在向你招手。",
	}

	midAdvice := []string{
		"今日平稳顺遂，按部就班地推进计划，积累方能致远。",
		"保持平常心，不急不躁，平凡中蕴藏着不平凡的机遇。",
		"稳中求进，今日适合夯实基础，为未来的腾飞做好准备。",
		"顺其自然，不强求、不放弃，当下的努力都是值得的。",
		"平衡是今日的主旋律，照顾好工作与生活的方方面面。",
	}

	lowAdvice := []string{
		"今日需多加谨慎，凡事三思而后行，避免冲动决策。",
		"低谷时期正是蓄力的好时机，静心修炼，等待时机。",
		"遇到挫折不必气馁，每一次磨砺都让你更加强大。",
		"今日宜静不宜动，保持耐心，风雨过后必有彩虹。",
		"整理心情，调整状态，明天的太阳会更加灿烂。",
	}

	idx := dayOfYear % 5
	if overall >= 4 {
		return highAdvice[idx]
	} else if overall >= 3 {
		return midAdvice[idx]
	}
	return lowAdvice[idx]
}

// GetStarRatingString converts numeric rating to star string for display
func GetStarRatingString(rating int) string {
	stars := ""
	for i := 0; i < rating; i++ {
		stars += "★"
	}
	for i := rating; i < 5; i++ {
		stars += "☆"
	}
	return fmt.Sprintf("%s (%d/5)", stars, rating)
}
