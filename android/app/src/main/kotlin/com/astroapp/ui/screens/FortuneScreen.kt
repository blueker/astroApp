package com.astroapp.ui.screens

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.fadeIn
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
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material.icons.filled.Send
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.ExposedDropdownMenuBox
import androidx.compose.material3.ExposedDropdownMenuDefaults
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
import com.astroapp.data.models.Fortune
import com.astroapp.data.models.allZodiacSigns
import com.astroapp.data.models.zodiacChineseNames
import com.astroapp.data.models.zodiacEmojiMap
import com.astroapp.ui.components.StarRating
import com.astroapp.ui.theme.AccentPurple
import com.astroapp.ui.theme.CardBackground
import com.astroapp.ui.theme.DeepPurple
import com.astroapp.ui.theme.Gold
import com.astroapp.ui.theme.MediumPurple
import com.astroapp.ui.theme.TextPrimary
import com.astroapp.ui.theme.TextSecondary
import com.astroapp.viewmodels.FortuneViewModel

private val aspectOptions = listOf(
    "overall" to "综合",
    "love" to "爱情",
    "career" to "事业",
    "finance" to "财运",
    "health" to "健康"
)

@OptIn(ExperimentalMaterial3Api::class, ExperimentalLayoutApi::class)
@Composable
fun FortuneScreen(viewModel: FortuneViewModel) {
    val state by viewModel.uiState.collectAsState()
    var signDropdownExpanded by remember { mutableStateOf(false) }
    var aspectDropdownExpanded by remember { mutableStateOf(false) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(DeepPurple)
    ) {
        TopAppBar(
            title = {
                Text(
                    text = "AI 测运",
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
                .padding(16.dp)
        ) {
            // Header
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .clip(RoundedCornerShape(16.dp))
                    .background(
                        Brush.verticalGradient(
                            colors = listOf(AccentPurple.copy(alpha = 0.5f), MediumPurple.copy(alpha = 0.7f))
                        )
                    )
                    .padding(16.dp),
                contentAlignment = Alignment.Center
            ) {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    Icon(
                        imageVector = Icons.Filled.AutoAwesome,
                        contentDescription = null,
                        tint = Gold,
                        modifier = Modifier.size(32.dp)
                    )
                    Column {
                        Text(
                            text = "AI 星座运势",
                            style = MaterialTheme.typography.titleMedium.copy(
                                color = Gold,
                                fontWeight = FontWeight.Bold
                            )
                        )
                        Text(
                            text = "智能解读您的星座命运",
                            style = MaterialTheme.typography.bodySmall.copy(color = TextSecondary)
                        )
                    }
                }
            }

            Spacer(modifier = Modifier.height(16.dp))

            // Sign selector
            ExposedDropdownMenuBox(
                expanded = signDropdownExpanded,
                onExpandedChange = { signDropdownExpanded = it }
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
                        ExposedDropdownMenuDefaults.TrailingIcon(expanded = signDropdownExpanded)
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
                    expanded = signDropdownExpanded,
                    onDismissRequest = { signDropdownExpanded = false },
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
                                signDropdownExpanded = false
                            }
                        )
                    }
                }
            }

            Spacer(modifier = Modifier.height(12.dp))

            // Aspect selector
            ExposedDropdownMenuBox(
                expanded = aspectDropdownExpanded,
                onExpandedChange = { aspectDropdownExpanded = it }
            ) {
                OutlinedTextField(
                    value = aspectOptions.find { it.first == state.selectedAspect }?.second ?: "综合",
                    onValueChange = {},
                    readOnly = true,
                    label = { Text("测运方向", color = TextSecondary) },
                    trailingIcon = {
                        ExposedDropdownMenuDefaults.TrailingIcon(expanded = aspectDropdownExpanded)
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
                    expanded = aspectDropdownExpanded,
                    onDismissRequest = { aspectDropdownExpanded = false },
                    modifier = Modifier.background(MediumPurple)
                ) {
                    aspectOptions.forEach { (key, label) ->
                        DropdownMenuItem(
                            text = {
                                Text(
                                    text = label,
                                    color = if (key == state.selectedAspect) Gold else TextPrimary
                                )
                            },
                            onClick = {
                                viewModel.selectAspect(key)
                                aspectDropdownExpanded = false
                            }
                        )
                    }
                }
            }

            Spacer(modifier = Modifier.height(12.dp))

            // Question input
            OutlinedTextField(
                value = state.question,
                onValueChange = { viewModel.setQuestion(it) },
                label = { Text("您的问题（可选）", color = TextSecondary) },
                placeholder = {
                    Text(
                        "例如：最近事业发展如何？感情运势怎样？",
                        color = TextSecondary.copy(alpha = 0.5f)
                    )
                },
                maxLines = 3,
                colors = OutlinedTextFieldDefaults.colors(
                    focusedTextColor = TextPrimary,
                    unfocusedTextColor = TextPrimary,
                    focusedBorderColor = Gold,
                    unfocusedBorderColor = AccentPurple,
                    focusedContainerColor = CardBackground,
                    unfocusedContainerColor = CardBackground,
                    cursorColor = Gold
                ),
                modifier = Modifier.fillMaxWidth()
            )

            Spacer(modifier = Modifier.height(16.dp))

            // Submit button
            Button(
                onClick = { viewModel.getFortune() },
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
                        imageVector = Icons.Filled.AutoAwesome,
                        contentDescription = null,
                        modifier = Modifier.size(18.dp)
                    )
                }
                Spacer(modifier = Modifier.width(8.dp))
                Text(
                    text = if (state.isLoading) "AI 解读中..." else "开始测运",
                    style = MaterialTheme.typography.labelLarge.copy(color = TextPrimary)
                )
            }

            Spacer(modifier = Modifier.height(16.dp))

            // Error display
            if (state.error != null) {
                Card(
                    modifier = Modifier.fillMaxWidth(),
                    colors = CardDefaults.cardColors(containerColor = CardBackground),
                    shape = RoundedCornerShape(16.dp)
                ) {
                    Text(
                        text = "获取运势失败: ${state.error}",
                        color = MaterialTheme.colorScheme.error,
                        modifier = Modifier.padding(16.dp),
                        textAlign = TextAlign.Center
                    )
                }
            }

            // Fortune result
            AnimatedVisibility(
                visible = state.fortune != null,
                enter = fadeIn() + slideInVertically()
            ) {
                state.fortune?.let { fortune ->
                    FortuneResult(fortune = fortune)
                }
            }
        }
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun FortuneResult(fortune: Fortune) {
    Column(modifier = Modifier.fillMaxWidth()) {
        // Score header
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
                            colors = listOf(AccentPurple.copy(alpha = 0.4f), CardBackground)
                        )
                    )
                    .padding(20.dp),
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                val emoji = zodiacEmojiMap[fortune.sign] ?: "⭐"
                val chineseName = zodiacChineseNames[fortune.sign] ?: fortune.sign
                val aspectLabel = aspectOptions.find { it.first == fortune.aspect }?.second ?: fortune.aspect

                Icon(
                    imageVector = Icons.Filled.AutoAwesome,
                    contentDescription = null,
                    tint = Gold,
                    modifier = Modifier.size(36.dp)
                )
                Text(
                    text = "$emoji $chineseName · $aspectLabel运势",
                    style = MaterialTheme.typography.titleLarge.copy(
                        color = Gold,
                        fontWeight = FontWeight.Bold
                    ),
                    modifier = Modifier.padding(top = 8.dp),
                    textAlign = TextAlign.Center
                )
                Text(
                    text = fortune.period,
                    style = MaterialTheme.typography.bodySmall.copy(color = TextSecondary),
                    modifier = Modifier.padding(top = 4.dp)
                )
                StarRating(
                    score = fortune.score,
                    modifier = Modifier.padding(top = 12.dp)
                )
                Text(
                    text = "运势指数 ${fortune.score}分",
                    style = MaterialTheme.typography.labelMedium.copy(color = Gold),
                    modifier = Modifier.padding(top = 4.dp)
                )
            }
        }

        Spacer(modifier = Modifier.height(12.dp))

        // If a question was asked, show it
        if (!fortune.question.isNullOrBlank()) {
            Card(
                modifier = Modifier.fillMaxWidth(),
                colors = CardDefaults.cardColors(containerColor = CardBackground),
                shape = RoundedCornerShape(16.dp)
            ) {
                Column(modifier = Modifier.padding(16.dp)) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        Icon(
                            imageVector = Icons.Filled.Send,
                            contentDescription = null,
                            tint = Gold,
                            modifier = Modifier.size(16.dp)
                        )
                        Text(
                            text = "您的问题",
                            style = MaterialTheme.typography.titleSmall.copy(
                                color = Gold,
                                fontWeight = FontWeight.Bold
                            )
                        )
                    }
                    Text(
                        text = fortune.question,
                        style = MaterialTheme.typography.bodyMedium.copy(
                            color = TextSecondary,
                            fontStyle = androidx.compose.ui.text.font.FontStyle.Italic
                        ),
                        modifier = Modifier.padding(top = 8.dp)
                    )
                }
            }

            Spacer(modifier = Modifier.height(12.dp))
        }

        // Reading
        Card(
            modifier = Modifier.fillMaxWidth(),
            colors = CardDefaults.cardColors(containerColor = CardBackground),
            shape = RoundedCornerShape(16.dp)
        ) {
            Column(modifier = Modifier.padding(16.dp)) {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                    modifier = Modifier.padding(bottom = 12.dp)
                ) {
                    Icon(
                        imageVector = Icons.Filled.AutoAwesome,
                        contentDescription = null,
                        tint = Gold,
                        modifier = Modifier.size(16.dp)
                    )
                    Text(
                        text = "AI 运势解读",
                        style = MaterialTheme.typography.titleSmall.copy(
                            color = Gold,
                            fontWeight = FontWeight.Bold
                        )
                    )
                }
                Text(
                    text = fortune.reading,
                    style = MaterialTheme.typography.bodyLarge.copy(
                        color = TextSecondary,
                        lineHeight = 26.sp
                    )
                )
            }
        }

        Spacer(modifier = Modifier.height(12.dp))

        // Advice
        Card(
            modifier = Modifier.fillMaxWidth(),
            colors = CardDefaults.cardColors(containerColor = CardBackground),
            shape = RoundedCornerShape(16.dp)
        ) {
            Column(modifier = Modifier.padding(16.dp)) {
                Text(
                    text = "行动建议",
                    style = MaterialTheme.typography.titleSmall.copy(
                        color = Gold,
                        fontWeight = FontWeight.Bold
                    ),
                    modifier = Modifier.padding(bottom = 12.dp)
                )
                Text(
                    text = fortune.advice,
                    style = MaterialTheme.typography.bodyLarge.copy(
                        color = TextSecondary,
                        lineHeight = 24.sp
                    )
                )
            }
        }

        // Keywords
        if (fortune.keywords.isNotEmpty()) {
            Spacer(modifier = Modifier.height(12.dp))
            Card(
                modifier = Modifier.fillMaxWidth(),
                colors = CardDefaults.cardColors(containerColor = CardBackground),
                shape = RoundedCornerShape(16.dp)
            ) {
                Column(modifier = Modifier.padding(16.dp)) {
                    Text(
                        text = "关键词",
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
                        fortune.keywords.forEach { keyword ->
                            SuggestionChip(
                                onClick = {},
                                label = {
                                    Text(
                                        text = keyword,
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
        }

        Spacer(modifier = Modifier.height(16.dp))
    }
}
