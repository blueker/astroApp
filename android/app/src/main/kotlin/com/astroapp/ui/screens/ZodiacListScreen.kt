package com.astroapp.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.astroapp.data.models.allZodiacSigns
import com.astroapp.data.models.zodiacChineseNames
import com.astroapp.data.models.zodiacEmojiMap
import com.astroapp.ui.components.ZodiacCard
import com.astroapp.ui.theme.AccentPurple
import com.astroapp.ui.theme.DeepPurple
import com.astroapp.ui.theme.Gold
import com.astroapp.ui.theme.MediumPurple
import com.astroapp.ui.theme.TextPrimary
import com.astroapp.ui.theme.TextSecondary
import com.astroapp.viewmodels.ZodiacViewModel

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ZodiacListScreen(
    viewModel: ZodiacViewModel,
    onSignClick: (String) -> Unit
) {
    val state by viewModel.listState.collectAsState()

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(DeepPurple)
    ) {
        TopAppBar(
            title = {
                Text(
                    text = "十二星座",
                    style = MaterialTheme.typography.titleLarge.copy(
                        color = Gold,
                        fontWeight = FontWeight.Bold
                    )
                )
            },
            actions = {
                IconButton(onClick = { viewModel.loadZodiacSigns() }) {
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
                    Column(
                        modifier = Modifier
                            .fillMaxSize()
                            .padding(24.dp),
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.Center
                    ) {
                        Text(
                            text = "✨ 星座数据加载失败",
                            style = MaterialTheme.typography.titleMedium.copy(color = Gold),
                            textAlign = TextAlign.Center
                        )
                        Text(
                            text = state.error ?: "未知错误",
                            style = MaterialTheme.typography.bodyMedium.copy(color = TextSecondary),
                            textAlign = TextAlign.Center,
                            modifier = Modifier.padding(top = 8.dp, bottom = 16.dp)
                        )
                        Button(
                            onClick = { viewModel.loadZodiacSigns() },
                            colors = ButtonDefaults.buttonColors(containerColor = AccentPurple)
                        ) {
                            Text("重试", color = TextPrimary)
                        }
                        // Fallback grid using local data
                        Text(
                            text = "显示本地星座数据：",
                            style = MaterialTheme.typography.bodySmall.copy(color = TextSecondary),
                            modifier = Modifier.padding(top = 24.dp, bottom = 8.dp)
                        )
                        ZodiacGrid(
                            signs = allZodiacSigns.map { sign ->
                                Triple(sign, zodiacEmojiMap[sign] ?: "⭐", zodiacChineseNames[sign] ?: sign)
                            },
                            onSignClick = onSignClick
                        )
                    }
                }

                state.signs.isNotEmpty() -> {
                    ZodiacGrid(
                        signs = state.signs.map { sign ->
                            Triple(sign.name.lowercase(), sign.emoji, sign.chineseName)
                        },
                        onSignClick = onSignClick
                    )
                }

                else -> {
                    // Show local fallback when no data yet
                    ZodiacGrid(
                        signs = allZodiacSigns.map { sign ->
                            Triple(sign, zodiacEmojiMap[sign] ?: "⭐", zodiacChineseNames[sign] ?: sign)
                        },
                        onSignClick = onSignClick
                    )
                }
            }
        }
    }
}

@Composable
private fun ZodiacGrid(
    signs: List<Triple<String, String, String>>,
    onSignClick: (String) -> Unit
) {
    LazyVerticalGrid(
        columns = GridCells.Fixed(3),
        contentPadding = PaddingValues(12.dp),
        horizontalArrangement = Arrangement.spacedBy(10.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
        modifier = Modifier.fillMaxSize()
    ) {
        items(signs) { (signKey, emoji, chineseName) ->
            ZodiacCard(
                emoji = emoji,
                chineseName = chineseName,
                onClick = { onSignClick(signKey) }
            )
        }
    }
}
