package com.astroapp.viewmodels

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.astroapp.data.api.RetrofitClient
import com.astroapp.data.models.Horoscope
import com.astroapp.data.repository.AstroRepository
import com.astroapp.data.repository.Result
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

data class HoroscopeUiState(
    val isLoading: Boolean = false,
    val horoscope: Horoscope? = null,
    val error: String? = null,
    val selectedSign: String = "aries"
)

class HoroscopeViewModel : ViewModel() {

    private val repository = AstroRepository(RetrofitClient.instance)

    private val _uiState = MutableStateFlow(HoroscopeUiState())
    val uiState: StateFlow<HoroscopeUiState> = _uiState.asStateFlow()

    fun selectSign(sign: String) {
        _uiState.value = _uiState.value.copy(selectedSign = sign)
        loadHoroscope(sign)
    }

    fun loadHoroscope(sign: String, date: String? = null) {
        viewModelScope.launch {
            _uiState.value = _uiState.value.copy(isLoading = true, error = null)
            when (val result = repository.getHoroscope(sign, date)) {
                is Result.Success -> {
                    _uiState.value = _uiState.value.copy(
                        isLoading = false,
                        horoscope = result.data
                    )
                }
                is Result.Error -> {
                    _uiState.value = _uiState.value.copy(
                        isLoading = false,
                        error = result.message
                    )
                }
                is Result.Loading -> {
                    _uiState.value = _uiState.value.copy(isLoading = true)
                }
            }
        }
    }

    fun refresh() {
        loadHoroscope(_uiState.value.selectedSign)
    }
}
