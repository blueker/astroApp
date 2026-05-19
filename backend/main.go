package main

import (
	"log"
	"net/http"
	"time"

	"astroapp/backend/handlers"

	"github.com/gin-gonic/gin"
)

func main() {
	// Set Gin to release mode in production
	// gin.SetMode(gin.ReleaseMode)

	router := gin.New()

	// Logger middleware with custom format
	router.Use(gin.LoggerWithFormatter(func(param gin.LogFormatterParams) string {
		return param.TimeStamp.Format(time.RFC3339) + " | " +
			param.Method + " " + param.Path +
			" | " + param.ClientIP +
			" | " + param.Latency.String() +
			" | " + http.StatusText(param.StatusCode) +
			"\n"
	}))

	// Recovery middleware recovers from panics and writes 500
	router.Use(gin.Recovery())

	// CORS middleware to allow mobile apps and web clients to connect
	router.Use(corsMiddleware())

	// API routes
	api := router.Group("/api")
	{
		// Zodiac signs
		api.GET("/zodiac", handlers.GetAllZodiacSigns)
		api.GET("/zodiac/:sign", handlers.GetZodiacSign)

		// Horoscope
		api.GET("/horoscope/:sign/today", handlers.GetTodayHoroscope)

		// Compatibility
		api.GET("/compatibility/:sign1/:sign2", handlers.GetCompatibility)

		// Birthday zodiac calculator
		api.GET("/birthday", handlers.GetZodiacFromBirthday)

		// AI Fortune telling
		api.POST("/fortune", handlers.PostFortune)
	}

	// Health check endpoint
	router.GET("/health", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{
			"status":  "ok",
			"message": "星座运势服务运行正常 ✨",
			"time":    time.Now().Format("2006-01-02 15:04:05"),
		})
	})

	// 404 handler
	router.NoRoute(func(c *gin.Context) {
		c.JSON(http.StatusNotFound, gin.H{
			"error":   "路由未找到",
			"message": "请检查API路径是否正确",
		})
	})

	log.Println("🌟 星座运势后端服务启动中...")
	log.Println("📡 监听端口: 8080")
	log.Println("🔮 API 端点:")
	log.Println("   GET  /api/zodiac                     - 获取所有星座")
	log.Println("   GET  /api/zodiac/:sign               - 获取指定星座详情")
	log.Println("   GET  /api/horoscope/:sign/today      - 获取今日运势")
	log.Println("   GET  /api/compatibility/:s1/:s2      - 获取星座配对")
	log.Println("   GET  /api/birthday?date=YYYY-MM-DD   - 生日查星座")
	log.Println("   POST /api/fortune                    - AI占卜")

	if err := router.Run(":8080"); err != nil {
		log.Fatalf("服务启动失败: %v", err)
	}
}

// corsMiddleware sets CORS headers to allow cross-origin requests from mobile and web clients
func corsMiddleware() gin.HandlerFunc {
	return func(c *gin.Context) {
		c.Header("Access-Control-Allow-Origin", "*")
		c.Header("Access-Control-Allow-Methods", "GET, POST, PUT, PATCH, DELETE, OPTIONS")
		c.Header("Access-Control-Allow-Headers", "Origin, Content-Type, Accept, Authorization, X-Requested-With")
		c.Header("Access-Control-Expose-Headers", "Content-Length")
		c.Header("Access-Control-Max-Age", "86400")

		// Handle preflight OPTIONS request
		if c.Request.Method == http.MethodOptions {
			c.AbortWithStatus(http.StatusNoContent)
			return
		}

		c.Next()
	}
}
