package handlers

import (
	"net/http"
	"strings"
	"time"

	"astroapp/backend/data"
	"astroapp/backend/models"

	"github.com/gin-gonic/gin"
)

// GetAllZodiacSigns returns a list of all 12 zodiac signs
func GetAllZodiacSigns(c *gin.Context) {
	c.JSON(http.StatusOK, gin.H{
		"success": true,
		"count":   len(data.ZodiacSigns),
		"data":    data.ZodiacSigns,
	})
}

// GetZodiacSign returns details for a specific zodiac sign by English name
func GetZodiacSign(c *gin.Context) {
	sign := strings.ToLower(c.Param("sign"))

	zodiac, found := data.ZodiacByEnglish(sign)
	if !found {
		c.JSON(http.StatusNotFound, models.ErrorResponse{
			Error:   "未找到星座",
			Message: "无效的星座名称：" + sign + "。请使用英文名称，如 aries、taurus、gemini 等。",
		})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"success": true,
		"data":    zodiac,
	})
}

// GetZodiacFromBirthday calculates the zodiac sign from a birth date
func GetZodiacFromBirthday(c *gin.Context) {
	dateStr := c.Query("date")
	if dateStr == "" {
		c.JSON(http.StatusBadRequest, models.ErrorResponse{
			Error:   "缺少参数",
			Message: "请提供 date 参数，格式为 YYYY-MM-DD，例如：?date=1990-06-15",
		})
		return
	}

	birthDate, err := time.Parse("2006-01-02", dateStr)
	if err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse{
			Error:   "日期格式错误",
			Message: "日期格式不正确，请使用 YYYY-MM-DD 格式，例如：1990-06-15",
		})
		return
	}

	month := int(birthDate.Month())
	day := birthDate.Day()

	zodiac := getZodiacByDate(month, day)

	response := models.BirthdayResponse{
		Date:        dateStr,
		Sign:        zodiac.EnglishName,
		ChineseName: zodiac.ChineseName,
		Symbol:      zodiac.Symbol,
		DateRange:   zodiac.DateRange,
		Element:     zodiac.Element,
		Description: zodiac.Description,
	}

	c.JSON(http.StatusOK, gin.H{
		"success": true,
		"data":    response,
	})
}

// getZodiacByDate returns the zodiac sign for a given month and day
// Handles cusp dates properly based on standard astrological boundaries
func getZodiacByDate(month, day int) models.ZodiacSign {
	type boundary struct {
		sign       string
		startMonth int
		startDay   int
	}

	// Ordered boundaries: each sign begins on this date (inclusive)
	boundaries := []boundary{
		{"capricorn", 1, 1},   // Jan 1 - Jan 19
		{"aquarius", 1, 20},   // Jan 20 - Feb 18
		{"pisces", 2, 19},     // Feb 19 - Mar 20
		{"aries", 3, 21},      // Mar 21 - Apr 19
		{"taurus", 4, 20},     // Apr 20 - May 20
		{"gemini", 5, 21},     // May 21 - Jun 21
		{"cancer", 6, 22},     // Jun 22 - Jul 22
		{"leo", 7, 23},        // Jul 23 - Aug 22
		{"virgo", 8, 23},      // Aug 23 - Sep 22
		{"libra", 9, 23},      // Sep 23 - Oct 23
		{"scorpio", 10, 24},   // Oct 24 - Nov 22
		{"sagittarius", 11, 23}, // Nov 23 - Dec 21
		{"capricorn", 12, 22}, // Dec 22 - Dec 31
	}

	// Convert month/day to a comparable integer (MMDD)
	current := month*100 + day

	// Find the last boundary that is <= current date
	result := "capricorn" // default fallback
	for _, b := range boundaries {
		b_val := b.startMonth*100 + b.startDay
		if current >= b_val {
			result = b.sign
		}
	}

	zodiac, _ := data.ZodiacByEnglish(result)
	return zodiac
}
