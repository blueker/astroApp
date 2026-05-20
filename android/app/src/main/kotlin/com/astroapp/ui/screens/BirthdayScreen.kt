package com.astroapp.ui.screens

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.spring
import androidx.compose.animation.fadeIn
import androidx.compose.animation.scaleIn
import androidx.compose.animation.slideInVertically
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Cake
import androidx.compose.material.icons.filled.Search
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.OutlinedTextFieldDefaults
import androidx.compose.material3.SuggestionChip
import androidx.compose.material3.SuggestionChipDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.astroapp.data.models.BirthdayZodiac
import com.astroapp.ui.theme.AccentPurple
import com.astroapp.ui.theme.CardBackground
import com.astroapp.ui.theme.DeepPurple
import com.astroapp.ui.theme.Gold
import com.astroapp.ui.theme.MediumPurple
import com.astroapp.ui.theme.TextPrimary
import com.astroapp.ui.theme.TextSecondary
import com.astroapp.viewmodels.BirthdayViewModel

@OptIn(ExperimentalMaterial3Api::class, ExperimentalLayoutApi::class)
@Composable
fun BirthdayScreen(viewModel: BirthdayViewModel) {
    val state by viewModel.uiState.collectAsState()

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(DeepPurple)
    ) {
        TopAppBar(
            title = {
                Text(
                    text = "生日查询",
                    style = MaterialTheme.typography.titleLarge.copy(
                        color = Gold,
                        fontWeight = FontWeight.Bold
                    )
                )
            },
            colors = TopAppBarDefaults.topAppBarColors(containerColor = MediumPurple)
        )

        Column(
            modifier = Modifier
                .fillMaxSize()
                .verticalScroll(rememberScrollState())
                .padding(16.dp),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            // Header decoration
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .clip(RoundedCornerShape(16.dp))
                    .background(
                        Brush.verticalGradient(
                            colors = listOf(AccentPurple.copy(alpha = 0.4f), MediumPurple.copy(alpha = 0.6f))
                        )
                    )
                    .padding(20.dp),
                contentAlignment = Alignment.Center
            ) {
                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                    Icon(
                        imageVector = Icons.Filled.Cake,
                        contentDescription = null,
                        tint = Gold,
                        modifier = Modifier.size(48.dp)
                    )
                    Text(
                        text = "输入您的生日",
                        style = MaterialTheme.typography.titleMedium.copy(
                            color = Gold,
                            fontWeight = FontWeight.Bold
                        ),
                        modifier = Modifier.padding(top = 8.dp)
                    )
                    Text(
                        text = "发现您的星座命运",
                        style = MaterialTheme.typography.bodyMedium.copy(color = TextSecondary),
                        modifier = Modifier.padding(top = 4.dp)
                    )
                }
            }

            Spacer(modifier = Modifier.height(20.dp))

            // Date input field
            OutlinedTextField(
                value = state.selectedDate,
                onValueChange = { input ->
                    // Accept only digits and dashes, format as YYYY-MM-DD
                    val digits = input.filter { it.isDigit() || it == '-' }
                    viewModel.setDate(digits)
                },
                label = {
                    Text("生日日期 (YYYY-MM-DD)", color = TextSecondary)
                },
                placeholder = {
                    Text("例如：1990-03-21", color = TextSecondary.copy(alpha = 0.5f))
                },
                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Ascii),
                singleLine = true,
                colors = OutlinedTextFieldDefaults.colors(
                    focusedTextColor = TextPrimary,
                    unfocusedTextColor = TextPrimary,
                    focusedBorderColor = Gold,
                    unfocusedBorderColor = AccentPurple,
                    focusedContainerColor = CardBackground,
                    unfocusedContainerColor = CardBackground,
                    cursorColor = Gold
                ),
                modifier = Modifier.fillMaxWidth(),
                isError = state.error != null
            )

            if (state.error != null) {
                Text(
                    text = state.error ?: "",
                    color = MaterialTheme.colorScheme.error,
                    style = MaterialTheme.typography.bodySmall,
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(top = 4.dp, start = 16.dp)
                )
            }

            Spacer(modifier = Modifier.height(16.dp))

            // Quick date examples
            Text(
                text = "月份参考",
                style = MaterialTheme.typography.labelMedium.copy(color = TextSecondary),
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(bottom = 8.dp)
            )
            FlowRow(
                horizontalArrangement = Arrangement.spacedBy(8.dp),
                verticalArrangement = Arrangement.spacedBy(8.dp),
                modifier = Modifier.fillMaxWidth()
            ) {
                val monthExamples = listOf(
                    "03-21" to "白羊",
                    "04-20" to "金牛",
                    "05-21" to "双子",
                    "06-21" to "巨蟹",
                    "07-23" to "狮子",
                    "08-23" to "处女"
                )
                monthExamples.forEach { (date, sign) ->
                    SuggestionChip(
                        onClick = {
                            val year = state.selectedDate.take(4).ifBlank { "1990" }
                            viewModel.setDate("$year-$date")
                        },
                        label = {
                            Text(
                                text = "$sign($date)",
                                style = MaterialTheme.typography.labelSmall.copy(color = TextSecondary)
                            )
                        },
                        colors = SuggestionChipDefaults.suggestionChipColors(
                            containerColor = MediumPurple
                        ),
                        border = SuggestionChipDefaults.suggestionChipBorder(
                            enabled = true,
                            borderColor = AccentPurple
                        )
                    )
                }
            }

            Spacer(modifier = Modifier.height(20.dp))

            // Lookup button
            Button(
                onClick = { viewModel.lookupBirthday() },
                modifier = Modifier.fillMaxWidth(),
                colors = ButtonDefaults.buttonColors(containerColor = AccentPurple),
                shape = RoundedCornerShape(12.dp),
                enabled = !state.isLoading
            ) {
                if (state.isLoading) {
                    CircularProgressIndicator(
                        color = Gold,
                        modifier = Modifier.size(18.dp),
                        strokeWidth = 2.dp
                    )
                } else {
                    Icon(
                        imageVector = Icons.Filled.Search,
                        contentDescription = null,
                        modifier = Modifier.size(18.dp)
                    )
                }
                Spacer(modifier = Modifier.width(8.dp))
                Text(
                    text = if (state.isLoading) "查询中..." else "查询星座",
                    style = MaterialTheme.typography.labelLarge.copy(color = TextPrimary)
                )
            }

            Spacer(modifier = Modifier.height(20.dp))

            // Result
            AnimatedVisibility(
                visible = state.birthdayZodiac != null,
                enter = scaleIn(
                    animationSpec = spring(
                        dampingRatio = Spring.DampingRatioMediumBouncy,
                        stiffness = Spring.StiffnessMedium
                    )
                ) + fadeIn() + slideInVertically()
            ) {
                state.birthdayZodiac?.let { zodiac ->
                    BirthdayResult(birthdayZodiac = zodiac, birthdate = state.selectedDate)
                }
            }
        }
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun BirthdayResult(birthdayZodiac: BirthdayZodiac, birthdate: String) {
    Column(modifier = Modifier.fillMaxWidth()) {
        // Main result card
        Card(
            modifier = Modifier.fillMaxWidth(),
            colors = CardDefaults.cardColors(containerColor = CardBackground),
            shape = RoundedCornerShape(20.dp)
        ) {
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .background(
                        Brush.verticalGradient(
                            colors = listOf(AccentPurple.copy(alpha = 0.3f), CardBackground)
                        )
                    )
                    .padding(24.dp),
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                Text(
                    text = birthdayZodiac.emoji,
                    fontSize = 72.sp
                )
                Text(
                    text = birthdayZodiac.chineseName,
                    style = MaterialTheme.typography.headlineMedium.copy(
                        color = Gold,
                        fontWeight = FontWeight.Bold
                    ),
                    modifier = Modifier.padding(top = 8.dp)
                )
                Text(
                    text = birthdayZodiac.sign.replaceFirstChar { it.uppercase() },
                    style = MaterialTheme.typography.titleSmall.copy(color = TextSecondary),
                    modifier = Modifier.padding(top = 4.dp)
                )
                Text(
                    text = "生日：$birthdate",
                    style = MaterialTheme.typography.bodyMedium.copy(color = Gold.copy(alpha = 0.8f)),
                    modifier = Modifier.padding(top = 8.dp)
                )
            }
        }

        Spacer(modifier = Modifier.height(12.dp))

        // Info row
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            InfoChip(label = "元素", value = birthdayZodiac.elementChinese, modifier = Modifier.weight(1f))
            InfoChip(label = "守护星", value = birthdayZodiac.rulingPlanetChinese, modifier = Modifier.weight(1f))
        }

        Spacer(modifier = Modifier.height(12.dp))

        // Description
        Card(
            modifier = Modifier.fillMaxWidth(),
            colors = CardDefaults.cardColors(containerColor = CardBackground),
            shape = RoundedCornerShape(16.dp)
        ) {
            Column(modifier = Modifier.padding(16.dp)) {
                Text(
                    text = "星座解读",
                    style = MaterialTheme.typography.titleSmall.copy(
                        color = Gold,
                        fontWeight = FontWeight.Bold
                    ),
                    modifier = Modifier.padding(bottom = 10.dp)
                )
                Text(
                    text = birthdayZodiac.description,
                    style = MaterialTheme.typography.bodyLarge.copy(
                        color = TextSecondary,
                        lineHeight = 24.sp
                    )
                )
            }
        }

        Spacer(modifier = Modifier.height(12.dp))

        // Traits
        Card(
            modifier = Modifier.fillMaxWidth(),
            colors = CardDefaults.cardColors(containerColor = CardBackground),
            shape = RoundedCornerShape(16.dp)
        ) {
            Column(modifier = Modifier.padding(16.dp)) {
                Text(
                    text = "性格特点",
                    style = MaterialTheme.typography.titleSmall.copy(
                        color = Gold,
                        fontWeight = FontWeight.Bold
                    ),
                    modifier = Modifier.padding(bottom = 10.dp)
                )
                FlowRow(
                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                    verticalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    birthdayZodiac.traits.forEach { trait ->
                        SuggestionChip(
                            onClick = {},
                            label = {
                                Text(
                                    text = trait,
                                    style = MaterialTheme.typography.labelMedium.copy(color = Gold)
                                )
                            },
                            colors = SuggestionChipDefaults.suggestionChipColors(
                                containerColor = AccentPurple.copy(alpha = 0.3f)
                            ),
                            border = SuggestionChipDefaults.suggestionChipBorder(
                                enabled = true,
                                borderColor = AccentPurple
                            )
                        )
                    }
                }
            }
        }

        Spacer(modifier = Modifier.height(12.dp))

        // Lucky info
        Card(
            modifier = Modifier.fillMaxWidth(),
            colors = CardDefaults.cardColors(containerColor = CardBackground),
            shape = RoundedCornerShape(16.dp)
        ) {
            Column(modifier = Modifier.padding(16.dp)) {
                Text(
                    text = "幸运信息",
                    style = MaterialTheme.typography.titleSmall.copy(
                        color = Gold,
                        fontWeight = FontWeight.Bold
                    ),
                    modifier = Modifier.padding(bottom = 10.dp)
                )
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = "幸运数字",
                        style = MaterialTheme.typography.bodyMedium.copy(color = TextSecondary)
                    )
                    Text(
                        text = birthdayZodiac.luckyNumbers.joinToString("、"),
                        style = MaterialTheme.typography.bodyMedium.copy(color = TextPrimary, fontWeight = FontWeight.Medium)
                    )
                }
                Spacer(modifier = Modifier.height(8.dp))
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = "幸运颜色",
                        style = MaterialTheme.typography.bodyMedium.copy(color = TextSecondary)
                    )
                    Text(
                        text = birthdayZodiac.luckyColors.joinToString("、"),
                        style = MaterialTheme.typography.bodyMedium.copy(color = TextPrimary, fontWeight = FontWeight.Medium)
                    )
                }
            }
        }

        Spacer(modifier = Modifier.height(16.dp))
    }
}

@Composable
private fun InfoChip(label: String, value: String, modifier: Modifier = Modifier) {
    Card(
        modifier = modifier,
        colors = CardDefaults.cardColors(containerColor = AccentPurple.copy(alpha = 0.3f)),
        shape = RoundedCornerShape(12.dp)
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(12.dp),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            Text(
                text = value,
                style = MaterialTheme.typography.titleMedium.copy(
                    color = Gold,
                    fontWeight = FontWeight.Bold
                )
            )
            Text(
                text = label,
                style = MaterialTheme.typography.labelSmall.copy(color = TextSecondary),
                modifier = Modifier.padding(top = 4.dp)
            )
        }
    }
}
