package com.astroapp.viewmodels

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.astroapp.data.api.RetrofitClient
import com.astroapp.data.models.Compatibility
import com.astroapp.data.repository.AstroRepository
import com.astroapp.data.repository.Result
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

data class CompatibilityUiState(
    val isLoading: Boolean = false,
    val compatibility: Compatibility? = null,
    val error: String? = null,
    val sign1: String = "aries",
    val sign2: String = "libra"
)

class CompatibilityViewModel : ViewModel() {

    private val repository = AstroRepository(RetrofitClient.instance)

    private val _uiState = MutableStateFlow(CompatibilityUiState())
    val uiState: StateFlow<CompatibilityUiState> = _uiState.asStateFlow()

    fun selectSign1(sign: String) {
        _uiState.value = _uiState.value.copy(sign1 = sign)
    }

    fun selectSign2(sign: String) {
        _uiState.value = _uiState.value.copy(sign2 = sign)
    }

    fun checkCompatibility() {
        val sign1 = _uiState.value.sign1
        val sign2 = _uiState.value.sign2
        viewModelScope.launch {
            _uiState.value = _uiState.value.copy(isLoading = true, error = null)
            when (val result = repository.getCompatibility(sign1, sign2)) {
                is Result.Success -> {
                    _uiState.value = _uiState.value.copy(
                        isLoading = false,
                        compatibility = result.data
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

    fun clearResult() {
        _uiState.value = _uiState.value.copy(compatibility = null, error = null)
    }
}
