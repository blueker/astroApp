package com.astroapp.ui.components

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Star
import androidx.compose.material.icons.filled.StarHalf
import androidx.compose.material.icons.outlined.StarOutline
import androidx.compose.material3.Icon
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.foundation.layout.size
import com.astroapp.ui.theme.Gold

/**
 * Displays a star rating from a 0-100 score.
 * Maps 0-100 to 0-5 stars, supporting half-star increments.
 */
@Composable
fun StarRating(
    score: Int,
    maxStars: Int = 5,
    starSize: Dp = 20.dp,
    activeColor: Color = Gold,
    inactiveColor: Color = Color.Gray.copy(alpha = 0.4f),
    modifier: Modifier = Modifier
) {
    val starValue = score / 100f * maxStars
    Row(
        modifier = modifier,
        horizontalArrangement = Arrangement.spacedBy(2.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        for (i in 1..maxStars) {
            val filled = starValue >= i
            val half = !filled && starValue >= (i - 0.5f)
            Icon(
                imageVector = when {
                    filled -> Icons.Filled.Star
                    half -> Icons.Filled.StarHalf
                    else -> Icons.Outlined.StarOutline
                },
                contentDescription = null,
                tint = if (filled || half) activeColor else inactiveColor,
                modifier = Modifier.size(starSize)
            )
        }
    }
}
