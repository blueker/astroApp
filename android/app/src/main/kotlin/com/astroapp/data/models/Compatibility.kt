package com.astroapp.data.models

import com.google.gson.annotations.SerializedName

data class Compatibility(
    @SerializedName("sign1") val sign1: String,
    @SerializedName("sign2") val sign2: String,
    @SerializedName("score") val score: Int,
    @SerializedName("rating") val rating: String,
    @SerializedName("description") val description: String,
    @SerializedName("loveScore") val loveScore: Int,
    @SerializedName("friendshipScore") val friendshipScore: Int,
    @SerializedName("workScore") val workScore: Int,
    @SerializedName("overallAdvice") val overallAdvice: String
)
