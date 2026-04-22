import 'package:flutter/material.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/notifications_bell_button.dart';
import '../../../features/notifications/widgets/notifications_panel.dart';
import '../home_navigation_bus.dart';
import '../../profile/screens/profile_screen.dart';
import '../../sessions/screens/game_screen.dart';
import '../../reference/screens/reference_categories_screen.dart';
import '../../coming_soon/screens/coming_soon_screen.dart';
import 'setting_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    HomeNavigationBus.instance.register((index) {
      if (!mounted) return;
      setState(() => _selectedIndex = index);
    });
  }

  @override
  void dispose() {
    HomeNavigationBus.instance.register(null);
    super.dispose();
  }

  static final List<Widget> _screens = [
    const ProfileScreen(),
    const GameScreen(),
    const ReferenceCategoriesScreen(),
    const ComingSoonScreen(),
    const SettingsScreen(),
  ];

  final List<String> _tabTitles = [
    AppStrings.profile,
    AppStrings.game,
    AppStrings.reference,
    AppStrings.comingSoonTab,
    AppStrings.settings,
  ];

  void _onTabTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  void _openNotifications() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: AppStrings.notificationsBarrierLabel,
      barrierColor: Colors.black.withOpacity(0.45),
      transitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (ctx, a1, a2) {
        return NotificationsPanel(onClose: () => Navigator.of(ctx).pop());
      },
      transitionBuilder: (ctx, anim, secondary, child) {
        final curved = CurvedAnimation(
          parent: anim,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(curved),
          child: FadeTransition(
            opacity: Tween<double>(begin: 0.0, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(_tabTitles[_selectedIndex]),
        actions: [
          NotificationsBellButton(onPressed: _openNotifications),
          AppSpacing.w6,
        ],
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        currentIndex: _selectedIndex,
        onTap: _onTabTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.person), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.sports_esports), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.hourglass_empty), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: ''),
        ],
      ),
    );
  }
}
