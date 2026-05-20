package com.astroapp.ui.navigation

import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material.icons.filled.Cake
import androidx.compose.material.icons.filled.Favorite
import androidx.compose.material.icons.filled.Stars
import androidx.compose.material.icons.filled.WbSunny
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.NavigationBarItemDefaults
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.navigation.NavDestination.Companion.hierarchy
import androidx.navigation.NavGraph.Companion.findStartDestination
import androidx.navigation.NavType
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.currentBackStackEntryAsState
import androidx.navigation.compose.rememberNavController
import androidx.navigation.navArgument
import com.astroapp.ui.screens.BirthdayScreen
import com.astroapp.ui.screens.CompatibilityScreen
import com.astroapp.ui.screens.FortuneScreen
import com.astroapp.ui.screens.HoroscopeScreen
import com.astroapp.ui.screens.ZodiacDetailScreen
import com.astroapp.ui.screens.ZodiacListScreen
import com.astroapp.ui.theme.AccentPurple
import com.astroapp.ui.theme.DeepPurple
import com.astroapp.ui.theme.Gold
import com.astroapp.ui.theme.MediumPurple
import com.astroapp.ui.theme.TextSecondary
import com.astroapp.viewmodels.BirthdayViewModel
import com.astroapp.viewmodels.CompatibilityViewModel
import com.astroapp.viewmodels.FortuneViewModel
import com.astroapp.viewmodels.HoroscopeViewModel
import com.astroapp.viewmodels.ZodiacViewModel

sealed class Screen(val route: String) {
    object ZodiacList : Screen("zodiac_list")
    object ZodiacDetail : Screen("zodiac_detail/{sign}") {
        fun createRoute(sign: String) = "zodiac_detail/$sign"
    }
    object Horoscope : Screen("horoscope")
    object Compatibility : Screen("compatibility")
    object Fortune : Screen("fortune")
    object Birthday : Screen("birthday")
}

data class BottomNavItem(
    val label: String,
    val icon: ImageVector,
    val screen: Screen
)

val bottomNavItems = listOf(
    BottomNavItem("星座", Icons.Filled.Stars, Screen.ZodiacList),
    BottomNavItem("今日运势", Icons.Filled.WbSunny, Screen.Horoscope),
    BottomNavItem("星座配对", Icons.Filled.Favorite, Screen.Compatibility),
    BottomNavItem("AI测运", Icons.Filled.AutoAwesome, Screen.Fortune),
    BottomNavItem("生日查询", Icons.Filled.Cake, Screen.Birthday)
)

@Composable
fun AstroNavGraph() {
    val navController = rememberNavController()
    val navBackStackEntry by navController.currentBackStackEntryAsState()
    val currentDestination = navBackStackEntry?.destination

    val showBottomBar = bottomNavItems.any { item ->
        currentDestination?.route == item.screen.route
    }

    // Shared ViewModels at nav graph level
    val zodiacViewModel: ZodiacViewModel = viewModel()
    val horoscopeViewModel: HoroscopeViewModel = viewModel()
    val compatibilityViewModel: CompatibilityViewModel = viewModel()
    val fortuneViewModel: FortuneViewModel = viewModel()
    val birthdayViewModel: BirthdayViewModel = viewModel()

    Scaffold(
        bottomBar = {
            if (showBottomBar) {
                NavigationBar(
                    containerColor = MediumPurple,
                    contentColor = Gold
                ) {
                    bottomNavItems.forEach { item ->
                        val selected = currentDestination?.hierarchy?.any { it.route == item.screen.route } == true
                        NavigationBarItem(
                            selected = selected,
                            onClick = {
                                navController.navigate(item.screen.route) {
                                    popUpTo(navController.graph.findStartDestination().id) {
                                        saveState = true
                                    }
                                    launchSingleTop = true
                                    restoreState = true
                                }
                            },
                            icon = {
                                Icon(
                                    imageVector = item.icon,
                                    contentDescription = item.label
                                )
                            },
                            label = {
                                Text(
                                    text = item.label,
                                    style = MaterialTheme.typography.labelSmall
                                )
                            },
                            colors = NavigationBarItemDefaults.colors(
                                selectedIconColor = Gold,
                                selectedTextColor = Gold,
                                unselectedIconColor = TextSecondary,
                                unselectedTextColor = TextSecondary,
                                indicatorColor = AccentPurple
                            )
                        )
                    }
                }
            }
        }
    ) { innerPadding ->
        NavHost(
            navController = navController,
            startDestination = Screen.ZodiacList.route,
            modifier = Modifier.padding(innerPadding)
        ) {
            composable(Screen.ZodiacList.route) {
                ZodiacListScreen(
                    viewModel = zodiacViewModel,
                    onSignClick = { sign ->
                        navController.navigate(Screen.ZodiacDetail.createRoute(sign))
                    }
                )
            }
            composable(
                route = Screen.ZodiacDetail.route,
                arguments = listOf(navArgument("sign") { type = NavType.StringType })
            ) { backStackEntry ->
                val sign = backStackEntry.arguments?.getString("sign") ?: "aries"
                ZodiacDetailScreen(
                    sign = sign,
                    viewModel = zodiacViewModel,
                    onBack = { navController.popBackStack() }
                )
            }
            composable(Screen.Horoscope.route) {
                HoroscopeScreen(viewModel = horoscopeViewModel)
            }
            composable(Screen.Compatibility.route) {
                CompatibilityScreen(viewModel = compatibilityViewModel)
            }
            composable(Screen.Fortune.route) {
                FortuneScreen(viewModel = fortuneViewModel)
            }
            composable(Screen.Birthday.route) {
                BirthdayScreen(viewModel = birthdayViewModel)
            }
        }
    }
}
