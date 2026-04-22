import 'package:flutter/material.dart';
import '../../features/auth/screens/welcome_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../features/main/screens/home_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/sessions/screens/game_screen.dart';
import '../features/reference/screens/reference_categories_screen.dart';
import '../features/reference/screens/reference_items_screen.dart';
import '../features/reference/screens/reference_item_detail_screen.dart';
import '../features/coming_soon/screens/coming_soon_screen.dart';
import '../features/main/screens/setting_screen.dart';

/// Роутер приложения для централизованной навигации.
class AppRouter {
  static const String welcome = '/';
  static const String home = '/home';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String profile = '/profile';
  static const String game = '/game';
  static const String reference = '/reference';
  static const String referenceCategory = '/reference/category';
  static const String referenceItem = '/reference/item';
  static const String comingSoon = '/coming-soon';
  static const String settings = '/settings';

  static Route<dynamic> generateRoute(RouteSettings routeSettings) {
    final routeName = routeSettings.name;
    final arguments = routeSettings.arguments;

    if (routeName == welcome) {
      return MaterialPageRoute(builder: (_) => const WelcomeScreen());
    } else if (routeName == login) {
      return MaterialPageRoute(builder: (_) => const LoginScreen());
    } else if (routeName == register) {
      return MaterialPageRoute(builder: (_) => const RegisterScreen());
    } else if (routeName == forgotPassword) {
      return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());
    } else if (routeName == home) {
      return MaterialPageRoute(builder: (_) => const HomeScreen());
    } else if (routeName == profile) {
      return MaterialPageRoute(builder: (_) => const ProfileScreen());
    } else if (routeName == game) {
      return MaterialPageRoute(builder: (_) => const GameScreen());
    } else if (routeName == reference) {
      return MaterialPageRoute(builder: (_) => const ReferenceCategoriesScreen());
    } else if (routeName == referenceCategory) {
      final categoryId = arguments as String;
      return MaterialPageRoute(
        builder: (_) => ReferenceItemsScreen(categoryId: categoryId),
      );
    } else if (routeName == referenceItem) {
      final args = arguments as Map<String, dynamic>;
      return MaterialPageRoute(
        builder: (_) => ReferenceItemDetailScreen(
          categoryId: args['categoryId'] as String,
          itemId: args['itemId'] as String,
        ),
      );
    } else if (routeName == comingSoon) {
      return MaterialPageRoute(builder: (_) => const ComingSoonScreen());
    } else if (routeName == settings) {
      return MaterialPageRoute(builder: (_) => const SettingsScreen());
    } else {
      return MaterialPageRoute(
        builder: (_) => Scaffold(
          body: Center(
            child: Text('Маршрут не найден: ${routeName ?? 'unknown'}'),
          ),
        ),
      );
    }
  }
}
