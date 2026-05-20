package com.astroapp.viewmodels

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.astroapp.data.api.RetrofitClient
import com.astroapp.data.models.ZodiacSign
import com.astroapp.data.repository.AstroRepository
import com.astroapp.data.repository.Result
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

data class ZodiacListUiState(
    val isLoading: Boolean = false,
    val signs: List<ZodiacSign> = emptyList(),
    val error: String? = null
)

data class ZodiacDetailUiState(
    val isLoading: Boolean = false,
    val sign: ZodiacSign? = null,
    val error: String? = null
)

class ZodiacViewModel : ViewModel() {

    private val repository = AstroRepository(RetrofitClient.instance)

    private val _listState = MutableStateFlow(ZodiacListUiState())
    val listState: StateFlow<ZodiacListUiState> = _listState.asStateFlow()

    private val _detailState = MutableStateFlow(ZodiacDetailUiState())
    val detailState: StateFlow<ZodiacDetailUiState> = _detailState.asStateFlow()

    init {
        loadZodiacSigns()
    }

    fun loadZodiacSigns() {
        viewModelScope.launch {
            _listState.value = ZodiacListUiState(isLoading = true)
            when (val result = repository.getZodiacSigns()) {
                is Result.Success -> {
                    _listState.value = ZodiacListUiState(signs = result.data)
                }
                is Result.Error -> {
                    _listState.value = ZodiacListUiState(error = result.message)
                }
                is Result.Loading -> {
                    _listState.value = ZodiacListUiState(isLoading = true)
                }
            }
        }
    }

    fun loadZodiacDetail(sign: String) {
        viewModelScope.launch {
            _detailState.value = ZodiacDetailUiState(isLoading = true)
            when (val result = repository.getZodiacSign(sign)) {
                is Result.Success -> {
                    _detailState.value = ZodiacDetailUiState(sign = result.data)
                }
                is Result.Error -> {
                    _detailState.value = ZodiacDetailUiState(error = result.message)
                }
                is Result.Loading -> {
                    _detailState.value = ZodiacDetailUiState(isLoading = true)
                }
            }
        }
    }

    fun clearDetailState() {
        _detailState.value = ZodiacDetailUiState()
    }
}
