package com.astroapp.data.models

import com.google.gson.annotations.SerializedName

data class Fortune(
    @SerializedName("sign") val sign: String,
    @SerializedName("aspect") val aspect: String,
    @SerializedName("question") val question: String?,
    @SerializedName("reading") val reading: String,
    @SerializedName("advice") val advice: String,
    @SerializedName("score") val score: Int,
    @SerializedName("period") val period: String,
    @SerializedName("keywords") val keywords: List<String>
)

data class FortuneRequest(
    @SerializedName("sign") val sign: String,
    @SerializedName("aspect") val aspect: String,
    @SerializedName("question") val question: String?
)

data class BirthdayZodiac(
    @SerializedName("birthdate") val birthdate: String,
    @SerializedName("sign") val sign: String,
    @SerializedName("chineseName") val chineseName: String,
    @SerializedName("emoji") val emoji: String,
    @SerializedName("description") val description: String,
    @SerializedName("traits") val traits: List<String>,
    @SerializedName("element") val element: String,
    @SerializedName("elementChinese") val elementChinese: String,
    @SerializedName("rulingPlanet") val rulingPlanet: String,
    @SerializedName("rulingPlanetChinese") val rulingPlanetChinese: String,
    @SerializedName("luckyNumbers") val luckyNumbers: List<Int>,
    @SerializedName("luckyColors") val luckyColors: List<String>
)
