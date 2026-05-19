package com.astroapp.viewmodels

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.astroapp.data.api.RetrofitClient
import com.astroapp.data.models.Fortune
import com.astroapp.data.repository.AstroRepository
import com.astroapp.data.repository.Result
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

data class FortuneUiState(
    val isLoading: Boolean = false,
    val fortune: Fortune? = null,
    val error: String? = null,
    val selectedSign: String = "aries",
    val selectedAspect: String = "overall",
    val question: String = ""
)

class FortuneViewModel : ViewModel() {

    private val repository = AstroRepository(RetrofitClient.instance)

    private val _uiState = MutableStateFlow(FortuneUiState())
    val uiState: StateFlow<FortuneUiState> = _uiState.asStateFlow()

    fun selectSign(sign: String) {
        _uiState.value = _uiState.value.copy(selectedSign = sign, fortune = null, error = null)
    }

    fun selectAspect(aspect: String) {
        _uiState.value = _uiState.value.copy(selectedAspect = aspect, fortune = null, error = null)
    }

    fun setQuestion(question: String) {
        _uiState.value = _uiState.value.copy(question = question)
    }

    fun getFortune() {
        val state = _uiState.value
        viewModelScope.launch {
            _uiState.value = state.copy(isLoading = true, error = null, fortune = null)
            val questionText = state.question.takeIf { it.isNotBlank() }
            when (val result = repository.getFortune(state.selectedSign, state.selectedAspect, questionText)) {
                is Result.Success -> {
                    _uiState.value = _uiState.value.copy(
                        isLoading = false,
                        fortune = result.data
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
        _uiState.value = _uiState.value.copy(fortune = null, error = null)
    }
}
