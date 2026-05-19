package com.astroapp.viewmodels

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.astroapp.data.api.RetrofitClient
import com.astroapp.data.models.BirthdayZodiac
import com.astroapp.data.repository.AstroRepository
import com.astroapp.data.repository.Result
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

data class BirthdayUiState(
    val isLoading: Boolean = false,
    val birthdayZodiac: BirthdayZodiac? = null,
    val error: String? = null,
    val selectedDate: String = ""
)

class BirthdayViewModel : ViewModel() {

    private val repository = AstroRepository(RetrofitClient.instance)

    private val _uiState = MutableStateFlow(BirthdayUiState())
    val uiState: StateFlow<BirthdayUiState> = _uiState.asStateFlow()

    fun setDate(date: String) {
        _uiState.value = _uiState.value.copy(selectedDate = date, birthdayZodiac = null, error = null)
    }

    fun lookupBirthday() {
        val date = _uiState.value.selectedDate
        if (date.isBlank()) {
            _uiState.value = _uiState.value.copy(error = "请选择生日日期")
            return
        }
        viewModelScope.launch {
            _uiState.value = _uiState.value.copy(isLoading = true, error = null)
            when (val result = repository.getBirthdayZodiac(date)) {
                is Result.Success -> {
                    _uiState.value = _uiState.value.copy(
                        isLoading = false,
                        birthdayZodiac = result.data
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
        _uiState.value = _uiState.value.copy(birthdayZodiac = null, error = null)
    }
}
