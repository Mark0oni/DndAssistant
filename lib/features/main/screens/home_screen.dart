import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../../../providers/theme_provider.dart';
import '../../profile/screens/profile_screen.dart';
import '../../sessions/screens/game_screen.dart';
import '../../reference/screens/reference_categories_screen.dart';
import '../../ai/screens/ai_screen.dart';
import 'setting_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static final List<Widget> _screens = [
    const ProfileScreen(),
    const GameScreen(),
    const ReferenceCategoriesScreen(),
    const AiScreen(),
    const SettingsScreen(),
  ];

  final List<String> _tabTitles = [
    AppStrings.home,
    AppStrings.game,
    AppStrings.reference,
    AppStrings.ai,
    AppStrings.settings,
  ];

  void _onTabTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDark;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          _tabTitles[_selectedIndex],
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            shadows: [
              Shadow(
                color: Colors.black26,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppStyles.primary,
                AppStyles.primary.withOpacity(0.85),
              ],
            ),
          ),
        ),
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppStyles.card(isDark),
              AppStyles.card(isDark).withOpacity(0.95),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.transparent,
            selectedItemColor: AppStyles.primary,
            showSelectedLabels: false,
            showUnselectedLabels: false,
            unselectedItemColor: AppStyles.textSecondary(isDark),
            currentIndex: _selectedIndex,
            onTap: _onTabTapped,
            elevation: 0,
            selectedIconTheme: IconThemeData(
              color: AppStyles.primary,
              size: 28,
            ),
            unselectedIconTheme: IconThemeData(
              color: AppStyles.textSecondary(isDark),
              size: 24,
            ),
            items: [
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: _selectedIndex == 0
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppStyles.primary.withOpacity(0.3),
                              AppStyles.primary.withOpacity(0.15),
                            ],
                          )
                        : null,
                    borderRadius: BorderRadius.circular(12),
                    border: _selectedIndex == 0
                        ? Border.all(
                            color: AppStyles.primary.withOpacity(0.4),
                            width: 1.5,
                          )
                        : null,
                  ),
                  child: const Icon(Icons.person),
                ),
                label: '',
              ),
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: _selectedIndex == 1
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppStyles.primary.withOpacity(0.3),
                              AppStyles.primary.withOpacity(0.15),
                            ],
                          )
                        : null,
                    borderRadius: BorderRadius.circular(12),
                    border: _selectedIndex == 1
                        ? Border.all(
                            color: AppStyles.primary.withOpacity(0.4),
                            width: 1.5,
                          )
                        : null,
                  ),
                  child: const Icon(Icons.sports_esports),
                ),
                label: '',
              ),
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: _selectedIndex == 2
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppStyles.primary.withOpacity(0.3),
                              AppStyles.primary.withOpacity(0.15),
                            ],
                          )
                        : null,
                    borderRadius: BorderRadius.circular(12),
                    border: _selectedIndex == 2
                        ? Border.all(
                            color: AppStyles.primary.withOpacity(0.4),
                            width: 1.5,
                          )
                        : null,
                  ),
                  child: const Icon(Icons.book),
                ),
                label: '',
              ),
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: _selectedIndex == 3
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppStyles.primary.withOpacity(0.3),
                              AppStyles.primary.withOpacity(0.15),
                            ],
                          )
                        : null,
                    borderRadius: BorderRadius.circular(12),
                    border: _selectedIndex == 3
                        ? Border.all(
                            color: AppStyles.primary.withOpacity(0.4),
                            width: 1.5,
                          )
                        : null,
                  ),
                  child: const Icon(Icons.smart_toy),
                ),
                label: '',
              ),
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: _selectedIndex == 4
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppStyles.primary.withOpacity(0.3),
                              AppStyles.primary.withOpacity(0.15),
                            ],
                          )
                        : null,
                    borderRadius: BorderRadius.circular(12),
                    border: _selectedIndex == 4
                        ? Border.all(
                            color: AppStyles.primary.withOpacity(0.4),
                            width: 1.5,
                          )
                        : null,
                  ),
                  child: const Icon(Icons.settings),
                ),
                label: '',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
