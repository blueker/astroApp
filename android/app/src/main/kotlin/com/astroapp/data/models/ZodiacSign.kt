package com.astroapp.data.models

import com.google.gson.annotations.SerializedName

data class ZodiacSign(
    @SerializedName("id") val id: Int,
    @SerializedName("name") val name: String,
    @SerializedName("chineseName") val chineseName: String,
    @SerializedName("symbol") val symbol: String,
    @SerializedName("emoji") val emoji: String,
    @SerializedName("element") val element: String,
    @SerializedName("elementChinese") val elementChinese: String,
    @SerializedName("rulingPlanet") val rulingPlanet: String,
    @SerializedName("rulingPlanetChinese") val rulingPlanetChinese: String,
    @SerializedName("dateRange") val dateRange: String,
    @SerializedName("description") val description: String,
    @SerializedName("traits") val traits: List<String>,
    @SerializedName("strengths") val strengths: List<String>,
    @SerializedName("weaknesses") val weaknesses: List<String>,
    @SerializedName("luckyNumbers") val luckyNumbers: List<Int>,
    @SerializedName("luckyColors") val luckyColors: List<String>,
    @SerializedName("luckyDays") val luckyDays: List<String>,
    @SerializedName("compatibleSigns") val compatibleSigns: List<String>,
    @SerializedName("incompatibleSigns") val incompatibleSigns: List<String>
)

data class ZodiacListResponse(
    @SerializedName("signs") val signs: List<ZodiacSign>,
    @SerializedName("total") val total: Int
)

// Helper to map English sign names to emojis for offline fallback
val zodiacEmojiMap = mapOf(
    "aries" to "♈",
    "taurus" to "♉",
    "gemini" to "♊",
    "cancer" to "♋",
    "leo" to "♌",
    "virgo" to "♍",
    "libra" to "♎",
    "scorpio" to "♏",
    "sagittarius" to "♐",
    "capricorn" to "♑",
    "aquarius" to "♒",
    "pisces" to "♓"
)

val zodiacChineseNames = mapOf(
    "aries" to "白羊座",
    "taurus" to "金牛座",
    "gemini" to "双子座",
    "cancer" to "巨蟹座",
    "leo" to "狮子座",
    "virgo" to "处女座",
    "libra" to "天秤座",
    "scorpio" to "天蝎座",
    "sagittarius" to "射手座",
    "capricorn" to "摩羯座",
    "aquarius" to "水瓶座",
    "pisces" to "双鱼座"
)

val allZodiacSigns = listOf(
    "aries", "taurus", "gemini", "cancer", "leo", "virgo",
    "libra", "scorpio", "sagittarius", "capricorn", "aquarius", "pisces"
)
