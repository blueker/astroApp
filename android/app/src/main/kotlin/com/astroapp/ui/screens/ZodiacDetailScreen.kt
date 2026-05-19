package com.astroapp.ui.screens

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
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowBack
import androidx.compose.material3.AssistChip
import androidx.compose.material3.AssistChipDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Divider
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.SuggestionChip
import androidx.compose.material3.SuggestionChipDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.astroapp.data.models.ZodiacSign
import com.astroapp.ui.theme.AccentPurple
import com.astroapp.ui.theme.CardBackground
import com.astroapp.ui.theme.DeepPurple
import com.astroapp.ui.theme.DividerColor
import com.astroapp.ui.theme.Gold
import com.astroapp.ui.theme.MediumPurple
import com.astroapp.ui.theme.TextPrimary
import com.astroapp.ui.theme.TextSecondary
import com.astroapp.viewmodels.ZodiacViewModel

@OptIn(ExperimentalMaterial3Api::class, ExperimentalLayoutApi::class)
@Composable
fun ZodiacDetailScreen(
    sign: String,
    viewModel: ZodiacViewModel,
    onBack: () -> Unit
) {
    val state by viewModel.detailState.collectAsState()

    LaunchedEffect(sign) {
        viewModel.loadZodiacDetail(sign)
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(DeepPurple)
    ) {
        TopAppBar(
            title = {
                Text(
                    text = state.sign?.chineseName ?: "星座详情",
                    style = MaterialTheme.typography.titleLarge.copy(
                        color = Gold,
                        fontWeight = FontWeight.Bold
                    )
                )
            },
            navigationIcon = {
                IconButton(onClick = onBack) {
                    Icon(
                        imageVector = Icons.Filled.ArrowBack,
                        contentDescription = "返回",
                        tint = Gold
                    )
                }
            },
            colors = TopAppBarDefaults.topAppBarColors(
                containerColor = MediumPurple
            )
        )

        Box(modifier = Modifier.fillMaxSize()) {
            when {
                state.isLoading -> {
                    CircularProgressIndicator(
                        color = Gold,
                        modifier = Modifier
                            .size(48.dp)
                            .align(Alignment.Center)
                    )
                }

                state.error != null -> {
                    Text(
                        text = "加载失败: ${state.error}",
                        color = TextSecondary,
                        modifier = Modifier
                            .align(Alignment.Center)
                            .padding(24.dp),
                        textAlign = TextAlign.Center
                    )
                }

                state.sign != null -> {
                    ZodiacDetailContent(zodiacSign = state.sign!!)
                }
            }
        }
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun ZodiacDetailContent(zodiacSign: ZodiacSign) {
    val scrollState = rememberScrollState()

    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(scrollState)
            .padding(16.dp),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        // Hero section
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .clip(RoundedCornerShape(20.dp))
                .background(
                    Brush.verticalGradient(
                        colors = listOf(AccentPurple, MediumPurple)
                    )
                )
                .padding(24.dp),
            contentAlignment = Alignment.Center
        ) {
            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                Text(
                    text = zodiacSign.emoji,
                    fontSize = 72.sp
                )
                Text(
                    text = zodiacSign.chineseName,
                    style = MaterialTheme.typography.headlineLarge.copy(
                        color = Gold,
                        fontWeight = FontWeight.Bold
                    ),
                    modifier = Modifier.padding(top = 8.dp)
                )
                Text(
                    text = zodiacSign.name.replaceFirstChar { it.uppercase() },
                    style = MaterialTheme.typography.titleMedium.copy(color = TextSecondary)
                )
                Text(
                    text = zodiacSign.dateRange,
                    style = MaterialTheme.typography.bodyMedium.copy(color = Gold),
                    modifier = Modifier.padding(top = 4.dp)
                )
            }
        }

        Spacer(modifier = Modifier.height(16.dp))

        // Basic info row
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            InfoCard(
                label = "元素",
                value = zodiacSign.elementChinese,
                modifier = Modifier.weight(1f)
            )
            InfoCard(
                label = "守护星",
                value = zodiacSign.rulingPlanetChinese,
                modifier = Modifier.weight(1f)
            )
            InfoCard(
                label = "符号",
                value = zodiacSign.symbol,
                modifier = Modifier.weight(1f)
            )
        }

        Spacer(modifier = Modifier.height(16.dp))

        // Description
        SectionCard(title = "星座简介") {
            Text(
                text = zodiacSign.description,
                style = MaterialTheme.typography.bodyLarge.copy(
                    color = TextSecondary,
                    lineHeight = 24.sp
                )
            )
        }

        Spacer(modifier = Modifier.height(12.dp))

        // Traits
        SectionCard(title = "性格特点") {
            FlowRow(
                horizontalArrangement = Arrangement.spacedBy(8.dp),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                zodiacSign.traits.forEach { trait ->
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

        Spacer(modifier = Modifier.height(12.dp))

        // Strengths & Weaknesses
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            SectionCard(
                title = "优点",
                modifier = Modifier.weight(1f)
            ) {
                zodiacSign.strengths.forEach { strength ->
                    Text(
                        text = "• $strength",
                        style = MaterialTheme.typography.bodySmall.copy(
                            color = TextSecondary
                        ),
                        modifier = Modifier.padding(vertical = 2.dp)
                    )
                }
            }
            SectionCard(
                title = "缺点",
                modifier = Modifier.weight(1f)
            ) {
                zodiacSign.weaknesses.forEach { weakness ->
                    Text(
                        text = "• $weakness",
                        style = MaterialTheme.typography.bodySmall.copy(
                            color = TextSecondary
                        ),
                        modifier = Modifier.padding(vertical = 2.dp)
                    )
                }
            }
        }

        Spacer(modifier = Modifier.height(12.dp))

        // Lucky info
        SectionCard(title = "幸运信息") {
            LuckyRow(label = "幸运数字", value = zodiacSign.luckyNumbers.joinToString("、"))
            Divider(color = DividerColor, modifier = Modifier.padding(vertical = 8.dp))
            LuckyRow(label = "幸运颜色", value = zodiacSign.luckyColors.joinToString("、"))
            Divider(color = DividerColor, modifier = Modifier.padding(vertical = 8.dp))
            LuckyRow(label = "幸运日", value = zodiacSign.luckyDays.joinToString("、"))
        }

        Spacer(modifier = Modifier.height(12.dp))

        // Compatibility
        SectionCard(title = "星座配对") {
            Text(
                text = "最佳配对",
                style = MaterialTheme.typography.labelMedium.copy(color = Gold),
                modifier = Modifier.padding(bottom = 6.dp)
            )
            FlowRow(
                horizontalArrangement = Arrangement.spacedBy(8.dp),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                zodiacSign.compatibleSigns.forEach { compatSign ->
                    AssistChip(
                        onClick = {},
                        label = {
                            Text(
                                text = compatSign,
                                style = MaterialTheme.typography.labelSmall.copy(color = TextPrimary)
                            )
                        },
                        colors = AssistChipDefaults.assistChipColors(
                            containerColor = AccentPurple.copy(alpha = 0.5f)
                        ),
                        border = AssistChipDefaults.assistChipBorder(
                            enabled = true,
                            borderColor = Gold.copy(alpha = 0.5f)
                        )
                    )
                }
            }
        }

        Spacer(modifier = Modifier.height(24.dp))
    }
}

@Composable
private fun InfoCard(
    label: String,
    value: String,
    modifier: Modifier = Modifier
) {
    Card(
        modifier = modifier,
        colors = CardDefaults.cardColors(containerColor = CardBackground),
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

@Composable
private fun SectionCard(
    title: String,
    modifier: Modifier = Modifier,
    content: @Composable () -> Unit
) {
    Card(
        modifier = modifier.fillMaxWidth(),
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
private fun LuckyRow(label: String, value: String) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(
            text = label,
            style = MaterialTheme.typography.bodyMedium.copy(color = TextSecondary)
        )
        Text(
            text = value,
            style = MaterialTheme.typography.bodyMedium.copy(
                color = TextPrimary,
                fontWeight = FontWeight.Medium
            )
        )
    }
}
