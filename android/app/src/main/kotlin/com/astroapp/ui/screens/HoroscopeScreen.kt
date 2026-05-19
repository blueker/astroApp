package com.astroapp.ui.screens

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.fadeIn
import androidx.compose.animation.slideInVertically
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowDropDown
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material.icons.filled.WbSunny
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Divider
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.ExposedDropdownMenuBox
import androidx.compose.material3.ExposedDropdownMenuDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.OutlinedTextFieldDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.astroapp.data.models.Horoscope
import com.astroapp.data.models.allZodiacSigns
import com.astroapp.data.models.zodiacChineseNames
import com.astroapp.data.models.zodiacEmojiMap
import com.astroapp.ui.components.StarRating
import com.astroapp.ui.theme.AccentPurple
import com.astroapp.ui.theme.CardBackground
import com.astroapp.ui.theme.DeepPurple
import com.astroapp.ui.theme.DividerColor
import com.astroapp.ui.theme.Gold
import com.astroapp.ui.theme.MediumPurple
import com.astroapp.ui.theme.TextPrimary
import com.astroapp.ui.theme.TextSecondary
import com.astroapp.viewmodels.HoroscopeViewModel

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun HoroscopeScreen(viewModel: HoroscopeViewModel) {
    val state by viewModel.uiState.collectAsState()
    var dropdownExpanded by remember { mutableStateOf(false) }

    LaunchedEffect(Unit) {
        if (state.horoscope == null && !state.isLoading) {
            viewModel.loadHoroscope(state.selectedSign)
        }
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(DeepPurple)
    ) {
        TopAppBar(
            title = {
                Text(
                    text = "今日运势",
                    style = MaterialTheme.typography.titleLarge.copy(
                        color = Gold,
                        fontWeight = FontWeight.Bold
                    )
                )
            },
            actions = {
                IconButton(onClick = { viewModel.refresh() }) {
                    Icon(
                        imageVector = Icons.Filled.Refresh,
                        contentDescription = "刷新",
                        tint = Gold
                    )
                }
            },
            colors = TopAppBarDefaults.topAppBarColors(
                containerColor = MediumPurple
            )
        )

        Column(
            modifier = Modifier
                .fillMaxSize()
                .verticalScroll(rememberScrollState())
                .padding(16.dp)
        ) {
            // Sign selector dropdown
            ExposedDropdownMenuBox(
                expanded = dropdownExpanded,
                onExpandedChange = { dropdownExpanded = it }
            ) {
                OutlinedTextField(
                    value = buildString {
                        val emoji = zodiacEmojiMap[state.selectedSign] ?: ""
                        val name = zodiacChineseNames[state.selectedSign] ?: state.selectedSign
                        append("$emoji $name")
                    },
                    onValueChange = {},
                    readOnly = true,
                    label = { Text("选择星座", color = TextSecondary) },
                    trailingIcon = {
                        ExposedDropdownMenuDefaults.TrailingIcon(expanded = dropdownExpanded)
                    },
                    colors = OutlinedTextFieldDefaults.colors(
                        focusedTextColor = TextPrimary,
                        unfocusedTextColor = TextPrimary,
                        focusedBorderColor = Gold,
                        unfocusedBorderColor = AccentPurple,
                        focusedContainerColor = CardBackground,
                        unfocusedContainerColor = CardBackground
                    ),
                    modifier = Modifier
                        .fillMaxWidth()
                        .menuAnchor()
                )
                ExposedDropdownMenu(
                    expanded = dropdownExpanded,
                    onDismissRequest = { dropdownExpanded = false },
                    modifier = Modifier.background(MediumPurple)
                ) {
                    allZodiacSigns.forEach { sign ->
                        DropdownMenuItem(
                            text = {
                                Text(
                                    text = "${zodiacEmojiMap[sign]} ${zodiacChineseNames[sign]}",
                                    color = if (sign == state.selectedSign) Gold else TextPrimary
                                )
                            },
                            onClick = {
                                viewModel.selectSign(sign)
                                dropdownExpanded = false
                            }
                        )
                    }
                }
            }

            Spacer(modifier = Modifier.height(16.dp))

            Box(
                modifier = Modifier.fillMaxWidth(),
                contentAlignment = Alignment.Center
            ) {
                when {
                    state.isLoading -> {
                        Column(
                            horizontalAlignment = Alignment.CenterHorizontally,
                            modifier = Modifier.padding(40.dp)
                        ) {
                            CircularProgressIndicator(color = Gold, modifier = Modifier.size(48.dp))
                            Text(
                                text = "正在获取运势...",
                                color = TextSecondary,
                                modifier = Modifier.padding(top = 12.dp)
                            )
                        }
                    }

                    state.error != null -> {
                        Card(
                            modifier = Modifier.fillMaxWidth(),
                            colors = CardDefaults.cardColors(containerColor = CardBackground),
                            shape = RoundedCornerShape(16.dp)
                        ) {
                            Column(
                                modifier = Modifier.padding(24.dp),
                                horizontalAlignment = Alignment.CenterHorizontally
                            ) {
                                Text(
                                    text = "获取运势失败",
                                    style = MaterialTheme.typography.titleMedium.copy(color = Gold)
                                )
                                Text(
                                    text = state.error ?: "",
                                    style = MaterialTheme.typography.bodyMedium.copy(color = TextSecondary),
                                    modifier = Modifier.padding(top = 8.dp),
                                    textAlign = TextAlign.Center
                                )
                            }
                        }
                    }

                    state.horoscope != null -> {
                        AnimatedVisibility(
                            visible = true,
                            enter = fadeIn() + slideInVertically()
                        ) {
                            HoroscopeContent(horoscope = state.horoscope!!)
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun HoroscopeContent(horoscope: Horoscope) {
    Column(modifier = Modifier.fillMaxWidth()) {
        // Header with overall score
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .clip(RoundedCornerShape(20.dp))
                .background(
                    Brush.verticalGradient(
                        colors = listOf(AccentPurple, MediumPurple)
                    )
                )
                .padding(20.dp),
            contentAlignment = Alignment.Center
        ) {
            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                val emoji = zodiacEmojiMap[horoscope.sign] ?: "⭐"
                val chineseName = zodiacChineseNames[horoscope.sign] ?: horoscope.sign
                Text(text = emoji, fontSize = 52.sp)
                Text(
                    text = "$chineseName 今日运势",
                    style = MaterialTheme.typography.titleLarge.copy(
                        color = Gold,
                        fontWeight = FontWeight.Bold
                    ),
                    modifier = Modifier.padding(top = 8.dp)
                )
                Text(
                    text = horoscope.date,
                    style = MaterialTheme.typography.bodySmall.copy(color = TextSecondary),
                    modifier = Modifier.padding(top = 4.dp)
                )
                StarRating(
                    score = horoscope.overallScore,
                    modifier = Modifier.padding(top = 12.dp)
                )
                Text(
                    text = "综合指数 ${horoscope.overallScore}分",
                    style = MaterialTheme.typography.labelMedium.copy(color = Gold),
                    modifier = Modifier.padding(top = 4.dp)
                )
            }
        }

        Spacer(modifier = Modifier.height(12.dp))

        // Overall description
        HoroscopeCard(title = "综合运势") {
            Text(
                text = horoscope.overall,
                style = MaterialTheme.typography.bodyLarge.copy(
                    color = TextSecondary,
                    lineHeight = 24.sp
                )
            )
        }

        Spacer(modifier = Modifier.height(12.dp))

        // Category scores
        HoroscopeCard(title = "各项运势") {
            HoroscopeRow(label = "爱情运势", description = horoscope.love, score = horoscope.loveScore)
            Divider(color = DividerColor, modifier = Modifier.padding(vertical = 10.dp))
            HoroscopeRow(label = "事业运势", description = horoscope.career, score = horoscope.careerScore)
            Divider(color = DividerColor, modifier = Modifier.padding(vertical = 10.dp))
            HoroscopeRow(label = "财运运势", description = horoscope.finance, score = horoscope.financeScore)
            Divider(color = DividerColor, modifier = Modifier.padding(vertical = 10.dp))
            HoroscopeRow(label = "健康运势", description = horoscope.health, score = horoscope.healthScore)
        }

        Spacer(modifier = Modifier.height(12.dp))

        // Lucky info
        HoroscopeCard(title = "今日幸运") {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceEvenly
            ) {
                LuckyItem(label = "幸运数字", value = horoscope.luckyNumber.toString())
                LuckyItem(label = "幸运颜色", value = horoscope.luckyColor)
                LuckyItem(label = "幸运时刻", value = horoscope.luckyTime)
            }
        }

        Spacer(modifier = Modifier.height(12.dp))

        // Advice
        HoroscopeCard(title = "今日建议") {
            Row(
                verticalAlignment = Alignment.Top,
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                Icon(
                    imageVector = Icons.Filled.WbSunny,
                    contentDescription = null,
                    tint = Gold,
                    modifier = Modifier.size(20.dp)
                )
                Text(
                    text = horoscope.advice,
                    style = MaterialTheme.typography.bodyLarge.copy(
                        color = TextSecondary,
                        lineHeight = 24.sp
                    )
                )
            }
        }

        Spacer(modifier = Modifier.height(16.dp))
    }
}

@Composable
private fun HoroscopeCard(
    title: String,
    content: @Composable () -> Unit
) {
    Card(
        modifier = Modifier.fillMaxWidth(),
        colors = CardDefaults.cardColors(containerColor = CardBackground),
        shape = RoundedCornerShape(16.dp)
    ) {
        Column(modifier = Modifier.padding(16.dp)) {
            Text(
                text = title,
                style = MaterialTheme.typography.titleSmall.copy(
                    color = Gold,
                    fontWeight = FontWeight.Bold
                ),
                modifier = Modifier.padding(bottom = 12.dp)
            )
            content()
        }
    }
}

@Composable
private fun HoroscopeRow(label: String, description: String, score: Int) {
    Column {
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = label,
                style = MaterialTheme.typography.labelLarge.copy(
                    color = TextPrimary,
                    fontWeight = FontWeight.Medium
                )
            )
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                StarRating(score = score, starSize = 16.dp)
                Text(
                    text = "${score}分",
                    style = MaterialTheme.typography.labelMedium.copy(color = Gold)
                )
            }
        }
        Text(
            text = description,
            style = MaterialTheme.typography.bodySmall.copy(color = TextSecondary),
            modifier = Modifier.padding(top = 4.dp)
        )
    }
}

@Composable
private fun LuckyItem(label: String, value: String) {
    Column(horizontalAlignment = Alignment.CenterHorizontally) {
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
