package com.astroapp.data.repository

import com.astroapp.data.api.AstroApiService
import com.astroapp.data.models.BirthdayZodiac
import com.astroapp.data.models.Compatibility
import com.astroapp.data.models.Fortune
import com.astroapp.data.models.FortuneRequest
import com.astroapp.data.models.Horoscope
import com.astroapp.data.models.ZodiacSign
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

sealed class Result<out T> {
    data class Success<T>(val data: T) : Result<T>()
    data class Error(val message: String, val code: Int? = null) : Result<Nothing>()
    object Loading : Result<Nothing>()
}

class AstroRepository(private val apiService: AstroApiService) {

    suspend fun getZodiacSigns(): Result<List<ZodiacSign>> = withContext(Dispatchers.IO) {
        try {
            val response = apiService.getZodiacSigns()
            if (response.isSuccessful) {
                val body = response.body()
                if (body != null) {
                    Result.Success(body.signs)
                } else {
                    Result.Error("响应数据为空")
                }
            } else {
                Result.Error("请求失败: ${response.code()}", response.code())
            }
        } catch (e: Exception) {
            Result.Error("网络错误: ${e.localizedMessage ?: "未知错误"}")
        }
    }

    suspend fun getZodiacSign(sign: String): Result<ZodiacSign> = withContext(Dispatchers.IO) {
        try {
            val response = apiService.getZodiacSign(sign)
            if (response.isSuccessful) {
                val body = response.body()
                if (body != null) {
                    Result.Success(body)
                } else {
                    Result.Error("响应数据为空")
                }
            } else {
                Result.Error("请求失败: ${response.code()}", response.code())
            }
        } catch (e: Exception) {
            Result.Error("网络错误: ${e.localizedMessage ?: "未知错误"}")
        }
    }

    suspend fun getHoroscope(sign: String, date: String? = null): Result<Horoscope> =
        withContext(Dispatchers.IO) {
            try {
                val response = apiService.getHoroscope(sign, date)
                if (response.isSuccessful) {
                    val body = response.body()
                    if (body != null) {
                        Result.Success(body)
                    } else {
                        Result.Error("响应数据为空")
                    }
                } else {
                    Result.Error("请求失败: ${response.code()}", response.code())
                }
            } catch (e: Exception) {
                Result.Error("网络错误: ${e.localizedMessage ?: "未知错误"}")
            }
        }

    suspend fun getCompatibility(sign1: String, sign2: String): Result<Compatibility> =
        withContext(Dispatchers.IO) {
            try {
                val response = apiService.getCompatibility(sign1, sign2)
                if (response.isSuccessful) {
                    val body = response.body()
                    if (body != null) {
                        Result.Success(body)
                    } else {
                        Result.Error("响应数据为空")
                    }
                } else {
                    Result.Error("请求失败: ${response.code()}", response.code())
                }
            } catch (e: Exception) {
                Result.Error("网络错误: ${e.localizedMessage ?: "未知错误"}")
            }
        }

    suspend fun getBirthdayZodiac(date: String): Result<BirthdayZodiac> =
        withContext(Dispatchers.IO) {
            try {
                val response = apiService.getBirthdayZodiac(date)
                if (response.isSuccessful) {
                    val body = response.body()
                    if (body != null) {
                        Result.Success(body)
                    } else {
                        Result.Error("响应数据为空")
                    }
                } else {
                    Result.Error("请求失败: ${response.code()}", response.code())
                }
            } catch (e: Exception) {
                Result.Error("网络错误: ${e.localizedMessage ?: "未知错误"}")
            }
        }

    suspend fun getFortune(sign: String, aspect: String, question: String?): Result<Fortune> =
        withContext(Dispatchers.IO) {
            try {
                val request = FortuneRequest(sign, aspect, question)
                val response = apiService.getFortune(request)
                if (response.isSuccessful) {
                    val body = response.body()
                    if (body != null) {
                        Result.Success(body)
                    } else {
                        Result.Error("响应数据为空")
                    }
                } else {
                    Result.Error("请求失败: ${response.code()}", response.code())
                }
            } catch (e: Exception) {
                Result.Error("网络错误: ${e.localizedMessage ?: "未知错误"}")
            }
        }
}
