package com.astroapp.ui.screens

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.tween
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
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Favorite
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Divider
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.ExposedDropdownMenuBox
import androidx.compose.material3.ExposedDropdownMenuDefaults
import androidx.compose.material3.Icon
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
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.astroapp.data.models.Compatibility
import com.astroapp.data.models.allZodiacSigns
import com.astroapp.data.models.zodiacChineseNames
import com.astroapp.data.models.zodiacEmojiMap
import com.astroapp.ui.theme.AccentPurple
import com.astroapp.ui.theme.CardBackground
import com.astroapp.ui.theme.DeepPurple
import com.astroapp.ui.theme.DividerColor
import com.astroapp.ui.theme.Gold
import com.astroapp.ui.theme.MediumPurple
import com.astroapp.ui.theme.ScoreHigh
import com.astroapp.ui.theme.ScoreLow
import com.astroapp.ui.theme.ScoreMedium
import com.astroapp.ui.theme.TextPrimary
import com.astroapp.ui.theme.TextSecondary
import com.astroapp.viewmodels.CompatibilityViewModel

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun CompatibilityScreen(viewModel: CompatibilityViewModel) {
    val state by viewModel.uiState.collectAsState()
    var dropdown1Expanded by remember { mutableStateOf(false) }
    var dropdown2Expanded by remember { mutableStateOf(false) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(DeepPurple)
    ) {
        TopAppBar(
            title = {
                Text(
                    text = "星座配对",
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
            // Selector row
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(8.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                // Sign 1 dropdown
                ExposedDropdownMenuBox(
                    expanded = dropdown1Expanded,
                    onExpandedChange = { dropdown1Expanded = it },
                    modifier = Modifier.weight(1f)
                ) {
                    OutlinedTextField(
                        value = buildSignLabel(state.sign1),
                        onValueChange = {},
                        readOnly = true,
                        label = { Text("我的星座", color = TextSecondary) },
                        trailingIcon = {
                            ExposedDropdownMenuDefaults.TrailingIcon(expanded = dropdown1Expanded)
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
                        expanded = dropdown1Expanded,
                        onDismissRequest = { dropdown1Expanded = false },
                        modifier = Modifier.background(MediumPurple)
                    ) {
                        allZodiacSigns.forEach { sign ->
                            DropdownMenuItem(
                                text = {
                                    Text(
                                        text = "${zodiacEmojiMap[sign]} ${zodiacChineseNames[sign]}",
                                        color = if (sign == state.sign1) Gold else TextPrimary
                                    )
                                },
                                onClick = {
                                    viewModel.selectSign1(sign)
                                    dropdown1Expanded = false
                                }
                            )
                        }
                    }
                }

                // Heart icon
                Icon(
                    imageVector = Icons.Filled.Favorite,
                    contentDescription = null,
                    tint = Gold,
                    modifier = Modifier.size(24.dp)
                )

                // Sign 2 dropdown
                ExposedDropdownMenuBox(
                    expanded = dropdown2Expanded,
                    onExpandedChange = { dropdown2Expanded = it },
                    modifier = Modifier.weight(1f)
                ) {
                    OutlinedTextField(
                        value = buildSignLabel(state.sign2),
                        onValueChange = {},
                        readOnly = true,
                        label = { Text("对方星座", color = TextSecondary) },
                        trailingIcon = {
                            ExposedDropdownMenuDefaults.TrailingIcon(expanded = dropdown2Expanded)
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
                        expanded = dropdown2Expanded,
                        onDismissRequest = { dropdown2Expanded = false },
                        modifier = Modifier.background(MediumPurple)
                    ) {
                        allZodiacSigns.forEach { sign ->
                            DropdownMenuItem(
                                text = {
                                    Text(
                                        text = "${zodiacEmojiMap[sign]} ${zodiacChineseNames[sign]}",
                                        color = if (sign == state.sign2) Gold else TextPrimary
                                    )
                                },
                                onClick = {
                                    viewModel.selectSign2(sign)
                                    dropdown2Expanded = false
                                }
                            )
                        }
                    }
                }
            }

            Spacer(modifier = Modifier.height(16.dp))

            // Check button
            Button(
                onClick = { viewModel.checkCompatibility() },
                modifier = Modifier.fillMaxWidth(),
                colors = ButtonDefaults.buttonColors(containerColor = AccentPurple),
                shape = RoundedCornerShape(12.dp)
            ) {
                Icon(
                    imageVector = Icons.Filled.Favorite,
                    contentDescription = null,
                    modifier = Modifier.size(18.dp)
                )
                Spacer(modifier = Modifier.width(8.dp))
                Text(
                    text = "查看配对结果",
                    style = MaterialTheme.typography.labelLarge.copy(color = TextPrimary)
                )
            }

            Spacer(modifier = Modifier.height(16.dp))

            // Results
            when {
                state.isLoading -> {
                    Box(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(40.dp),
                        contentAlignment = Alignment.Center
                    ) {
                        Column(horizontalAlignment = Alignment.CenterHorizontally) {
                            CircularProgressIndicator(color = Gold, modifier = Modifier.size(48.dp))
                            Text(
                                text = "正在计算配对...",
                                color = TextSecondary,
                                modifier = Modifier.padding(top = 12.dp)
                            )
                        }
                    }
                }

                state.error != null -> {
                    Card(
                        modifier = Modifier.fillMaxWidth(),
                        colors = CardDefaults.cardColors(containerColor = CardBackground),
                        shape = RoundedCornerShape(16.dp)
                    ) {
                        Text(
                            text = "配对失败: ${state.error}",
                            color = TextSecondary,
                            modifier = Modifier.padding(24.dp),
                            textAlign = TextAlign.Center
                        )
                    }
                }

                state.compatibility != null -> {
                    CompatibilityResult(compatibility = state.compatibility!!)
                }
            }
        }
    }
}

@Composable
private fun CompatibilityResult(compatibility: Compatibility) {
    val animatedProgress = remember { Animatable(0f) }

    LaunchedEffect(compatibility.score) {
        animatedProgress.animateTo(
            targetValue = compatibility.score / 100f,
            animationSpec = tween(durationMillis = 1200, easing = FastOutSlowInEasing)
        )
    }

    val scoreColor = when {
        compatibility.score >= 80 -> ScoreHigh
        compatibility.score >= 60 -> ScoreMedium
        else -> ScoreLow
    }

    Column(modifier = Modifier.fillMaxWidth()) {
        // Score display with circular progress
        Card(
            modifier = Modifier.fillMaxWidth(),
            colors = CardDefaults.cardColors(containerColor = CardBackground),
            shape = RoundedCornerShape(20.dp)
        ) {
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(24.dp),
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                // Sign pair display
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.Center,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column(horizontalAlignment = Alignment.CenterHorizontally) {
                        Text(
                            text = zodiacEmojiMap[compatibility.sign1] ?: "⭐",
                            fontSize = 40.sp
                        )
                        Text(
                            text = zodiacChineseNames[compatibility.sign1] ?: compatibility.sign1,
                            style = MaterialTheme.typography.labelLarge.copy(color = TextPrimary)
                        )
                    }
                    Icon(
                        imageVector = Icons.Filled.Favorite,
                        contentDescription = null,
                        tint = Gold,
                        modifier = Modifier
                            .padding(horizontal = 16.dp)
                            .size(28.dp)
                    )
                    Column(horizontalAlignment = Alignment.CenterHorizontally) {
                        Text(
                            text = zodiacEmojiMap[compatibility.sign2] ?: "⭐",
                            fontSize = 40.sp
                        )
                        Text(
                            text = zodiacChineseNames[compatibility.sign2] ?: compatibility.sign2,
                            style = MaterialTheme.typography.labelLarge.copy(color = TextPrimary)
                        )
                    }
                }

                Spacer(modifier = Modifier.height(24.dp))

                // Circular progress indicator
                Box(
                    modifier = Modifier.size(140.dp),
                    contentAlignment = Alignment.Center
                ) {
                    val progress = animatedProgress.value
                    Box(
                        modifier = Modifier
                            .size(140.dp)
                            .drawBehind {
                                val strokeWidth = 12.dp.toPx()
                                val arcRadius = (size.minDimension - strokeWidth) / 2
                                val topLeft = Offset(strokeWidth / 2, strokeWidth / 2)
                                val arcSize = Size(arcRadius * 2, arcRadius * 2)
                                // Background track
                                drawArc(
                                    color = Color.White.copy(alpha = 0.1f),
                                    startAngle = -90f,
                                    sweepAngle = 360f,
                                    useCenter = false,
                                    topLeft = topLeft,
                                    size = arcSize,
                                    style = Stroke(strokeWidth, cap = StrokeCap.Round)
                                )
                                // Progress arc
                                drawArc(
                                    color = scoreColor,
                                    startAngle = -90f,
                                    sweepAngle = 360f * progress,
                                    useCenter = false,
                                    topLeft = topLeft,
                                    size = arcSize,
                                    style = Stroke(strokeWidth, cap = StrokeCap.Round)
                                )
                            }
                    )
                    Column(horizontalAlignment = Alignment.CenterHorizontally) {
                        Text(
                            text = "${(animatedProgress.value * 100).toInt()}",
                            style = MaterialTheme.typography.headlineMedium.copy(
                                color = scoreColor,
                                fontWeight = FontWeight.Bold
                            )
                        )
                        Text(
                            text = "配对指数",
                            style = MaterialTheme.typography.labelSmall.copy(color = TextSecondary)
                        )
                    }
                }

                Spacer(modifier = Modifier.height(12.dp))

                // Rating label
                Box(
                    modifier = Modifier
                        .clip(RoundedCornerShape(20.dp))
                        .background(scoreColor.copy(alpha = 0.2f))
                        .padding(horizontal = 16.dp, vertical = 6.dp)
                ) {
                    Text(
                        text = compatibility.rating,
                        style = MaterialTheme.typography.titleMedium.copy(
                            color = scoreColor,
                            fontWeight = FontWeight.Bold
                        )
                    )
                }
            }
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
                    text = "配对分析",
                    style = MaterialTheme.typography.titleSmall.copy(
                        color = Gold,
                        fontWeight = FontWeight.Bold
                    ),
                    modifier = Modifier.padding(bottom = 12.dp)
                )
                Text(
                    text = compatibility.description,
                    style = MaterialTheme.typography.bodyLarge.copy(
                        color = TextSecondary,
                        lineHeight = 24.sp
                    )
                )
            }
        }

        Spacer(modifier = Modifier.height(12.dp))

        // Sub-scores
        Card(
            modifier = Modifier.fillMaxWidth(),
            colors = CardDefaults.cardColors(containerColor = CardBackground),
            shape = RoundedCornerShape(16.dp)
        ) {
            Column(modifier = Modifier.padding(16.dp)) {
                Text(
                    text = "详细评分",
                    style = MaterialTheme.typography.titleSmall.copy(
                        color = Gold,
                        fontWeight = FontWeight.Bold
                    ),
                    modifier = Modifier.padding(bottom = 12.dp)
                )
                CompatibilityScoreRow(label = "爱情指数", score = compatibility.loveScore)
                Divider(color = DividerColor, modifier = Modifier.padding(vertical = 8.dp))
                CompatibilityScoreRow(label = "友情指数", score = compatibility.friendshipScore)
                Divider(color = DividerColor, modifier = Modifier.padding(vertical = 8.dp))
                CompatibilityScoreRow(label = "合作指数", score = compatibility.workScore)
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
                    text = "配对建议",
                    style = MaterialTheme.typography.titleSmall.copy(
                        color = Gold,
                        fontWeight = FontWeight.Bold
                    ),
                    modifier = Modifier.padding(bottom = 12.dp)
                )
                Text(
                    text = compatibility.overallAdvice,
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
private fun CompatibilityScoreRow(label: String, score: Int) {
    val scoreColor = when {
        score >= 80 -> ScoreHigh
        score >= 60 -> ScoreMedium
        else -> ScoreLow
    }
    Row(
        modifier = Modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(
            text = label,
            style = MaterialTheme.typography.bodyMedium.copy(color = TextSecondary)
        )
        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            Box(
                modifier = Modifier
                    .size(8.dp)
                    .clip(CircleShape)
                    .background(scoreColor)
            )
            Text(
                text = "${score}分",
                style = MaterialTheme.typography.labelLarge.copy(
                    color = scoreColor,
                    fontWeight = FontWeight.Bold
                )
            )
        }
    }
}

private fun buildSignLabel(sign: String): String {
    val emoji = zodiacEmojiMap[sign] ?: ""
    val name = zodiacChineseNames[sign] ?: sign
    return "$emoji $name"
}
