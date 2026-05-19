package com.astroapp.data.models

import com.google.gson.annotations.SerializedName

data class Horoscope(
    @SerializedName("sign") val sign: String,
    @SerializedName("date") val date: String,
    @SerializedName("overall") val overall: String,
    @SerializedName("overallScore") val overallScore: Int,
    @SerializedName("love") val love: String,
    @SerializedName("loveScore") val loveScore: Int,
    @SerializedName("career") val career: String,
    @SerializedName("careerScore") val careerScore: Int,
    @SerializedName("health") val health: String,
    @SerializedName("healthScore") val healthScore: Int,
    @SerializedName("finance") val finance: String,
    @SerializedName("financeScore") val financeScore: Int,
    @SerializedName("luckyNumber") val luckyNumber: Int,
    @SerializedName("luckyColor") val luckyColor: String,
    @SerializedName("luckyTime") val luckyTime: String,
    @SerializedName("advice") val advice: String
)
