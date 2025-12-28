import 'package:flutter/material.dart';
import '../../features/auth/screens/welcome_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/sessions/screens/game_screen.dart';
import '../features/reference/screens/reference_categories_screen.dart';
import '../features/reference/screens/reference_items_screen.dart';
import '../features/reference/screens/reference_item_detail_screen.dart';
import '../features/ai/screens/ai_screen.dart';
import '../features/main/screens/setting_screen.dart';

/// Роутер приложения для навигации
class AppRouter {
  static const String welcome = '/';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String game = '/game';
  static const String reference = '/reference';
  static const String referenceCategory = '/reference/category';
  static const String referenceItem = '/reference/item';
  static const String ai = '/ai';
  static const String settings = '/settings';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    final routeName = settings.name;
    final arguments = settings.arguments;

    if (routeName == welcome) {
      return MaterialPageRoute(builder: (_) => const WelcomeScreen());
    } else if (routeName == home || routeName == profile) {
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
    } else if (routeName == ai) {
      return MaterialPageRoute(builder: (_) => const AiScreen());
    } else if (routeName == settings) {
      return MaterialPageRoute(builder: (_) => const SettingsScreen());
    } else {
      return MaterialPageRoute(
        builder: (_) => Scaffold(
          body: Center(
            child: Text('Route not found: ${routeName ?? 'unknown'}'),
          ),
        ),
      );
    }
  }
}
