package com.astroapp.data.api

import com.astroapp.data.models.BirthdayZodiac
import com.astroapp.data.models.Compatibility
import com.astroapp.data.models.Fortune
import com.astroapp.data.models.FortuneRequest
import com.astroapp.data.models.Horoscope
import com.astroapp.data.models.ZodiacListResponse
import com.astroapp.data.models.ZodiacSign
import okhttp3.OkHttpClient
import okhttp3.logging.HttpLoggingInterceptor
import retrofit2.Response
import retrofit2.Retrofit
import retrofit2.converter.gson.GsonConverterFactory
import retrofit2.http.Body
import retrofit2.http.GET
import retrofit2.http.POST
import retrofit2.http.Path
import retrofit2.http.Query
import java.util.concurrent.TimeUnit

interface AstroApiService {

    @GET("zodiac")
    suspend fun getZodiacSigns(): Response<ZodiacListResponse>

    @GET("zodiac/{sign}")
    suspend fun getZodiacSign(@Path("sign") sign: String): Response<ZodiacSign>

    @GET("horoscope/{sign}")
    suspend fun getHoroscope(
        @Path("sign") sign: String,
        @Query("date") date: String? = null
    ): Response<Horoscope>

    @GET("compatibility/{sign1}/{sign2}")
    suspend fun getCompatibility(
        @Path("sign1") sign1: String,
        @Path("sign2") sign2: String
    ): Response<Compatibility>

    @GET("birthday")
    suspend fun getBirthdayZodiac(
        @Query("date") date: String
    ): Response<BirthdayZodiac>

    @POST("fortune")
    suspend fun getFortune(@Body request: FortuneRequest): Response<Fortune>
}

object RetrofitClient {
    private const val BASE_URL = "http://10.0.2.2:8080/api/"

    private val loggingInterceptor = HttpLoggingInterceptor().apply {
        level = HttpLoggingInterceptor.Level.BODY
    }

    private val okHttpClient = OkHttpClient.Builder()
        .addInterceptor(loggingInterceptor)
        .connectTimeout(30, TimeUnit.SECONDS)
        .readTimeout(30, TimeUnit.SECONDS)
        .writeTimeout(30, TimeUnit.SECONDS)
        .build()

    val instance: AstroApiService by lazy {
        Retrofit.Builder()
            .baseUrl(BASE_URL)
            .client(okHttpClient)
            .addConverterFactory(GsonConverterFactory.create())
            .build()
            .create(AstroApiService::class.java)
    }
}
