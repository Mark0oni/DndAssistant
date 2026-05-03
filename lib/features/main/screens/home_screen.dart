import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_accent_scope.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/notifications_bell_button.dart';
import '../../../features/notifications/widgets/notifications_panel.dart';
import '../../../providers/auth_provider.dart';
import '../home_navigation_bus.dart';
import '../../profile/screens/profile_screen.dart';
import '../../sessions/screens/game_tab_gate_screen.dart';
import '../../reference/screens/reference_categories_screen.dart';
import '../../dice/screens/dice_tool_screen.dart';
import '../../../core/widgets/marquee_text.dart';
import '../../../core/theme/app_styles.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final PageController _pageController = PageController(initialPage: 0);

  @override
  void initState() {
    super.initState();
    HomeNavigationBus.instance.register((index) {
      if (!mounted) return;
      _goToPage(index);
    });
  }

  @override
  void dispose() {
    HomeNavigationBus.instance.register(null);
    _pageController.dispose();
    super.dispose();
  }

  List<Widget> _screens(int? userId) => [
        const ProfileScreen(),
        const DiceToolScreen(),
        GameTabGateScreen(
          key: ValueKey<Object?>(userId),
          showToolAppBar: false,
        ),
        const ReferenceCategoriesScreen(),
      ];

  final List<String> _tabTitles = [
    AppStrings.profile,
    AppStrings.dice,
    AppStrings.game,
    AppStrings.reference,
  ];

  void _goToPage(int index) {
    if (index < 0 || index >= _tabTitles.length) return;
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  void _onTabTapped(int index) {
    _goToPage(index);
  }

  void _onPageChanged(int index) {
    if (!mounted || _selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }

  void _openNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const NotificationsPanel(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthProvider>().userId;
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;

    return AppAccentScope(
      accentColor: _accentForTab(_selectedIndex, isDarkTheme),
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: MarqueeText(
            text: _tabTitles[_selectedIndex],
            textAlign: TextAlign.center,
          ),
          actions: [
            NotificationsBellButton(onPressed: _openNotifications),
            AppSpacing.w6,
          ],
        ),
        body: PageView(
          controller: _pageController,
          onPageChanged: _onPageChanged,
          children: _screens(userId),
        ),
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          currentIndex: _selectedIndex,
          onTap: _onTabTapped,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.person), label: ''),
            BottomNavigationBarItem(icon: Icon(Icons.casino), label: ''),
            BottomNavigationBarItem(
                icon: Icon(Icons.sports_esports), label: ''),
            BottomNavigationBarItem(icon: Icon(Icons.book), label: ''),
          ],
        ),
      ),
    );
  }

  Color _accentForTab(int index, bool isDark) {
    switch (index) {
      case 0:
        return const Color(0xFF1FC7B6); // Профиль
      case 1:
        return const Color(0xFF8A63FF); // Кубы
      case 2:
        return AppStyles.campaignAccent(isDark); // Игровой стол
      case 3:
        return const Color(0xFF7F5BFF); // Справочник
      default:
        return const Color(0xFF7F5BFF);
    }
  }
}
