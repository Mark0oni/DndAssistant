import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/auth_provider.dart';
import 'providers/character_provider.dart';
import 'providers/friend_provider.dart';
import 'providers/reference_provider.dart';
import 'providers/session_provider.dart';
import 'providers/theme_provider.dart';

import 'features/auth/screens/welcome_screen.dart';
import 'features/main/screens/home_screen.dart';
import 'router/app_router.dart';

import 'core/theme/app_styles.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const envFile = kDebugMode ? '.env.development' : '.env.production';
  try {
    await dotenv.load(fileName: envFile);
  } catch (e) {
    // Ignore
  }

  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool('isDark') ?? false;

  runApp(DndAssistantApp(initialIsDark: isDark));
}

class DndAssistantApp extends StatelessWidget {
  final bool initialIsDark;
  const DndAssistantApp({super.key, required this.initialIsDark});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(initialIsDark: initialIsDark),
        ),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProxyProvider<AuthProvider, CharacterProvider>(
          create: (_) => CharacterProvider(),
          update: (_, auth, character) {
            character ??= CharacterProvider();
            character.setUserId(auth.userId);
            return character;
          },
        ),
        ChangeNotifierProvider(create: (_) => FriendProvider()),
        ChangeNotifierProvider(create: (_) => ReferenceProvider()),
        ChangeNotifierProvider(create: (_) => SessionProvider()),
      ],
      child: const _Root(),
    );
  }
}

class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  bool _hydrated = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _hydrated) return;
      _hydrated = true;

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      authProvider.hydrate().catchError((error) {
        if (mounted) {
          setState(() {});
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final auth = context.watch<AuthProvider>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: themeProvider.isDark ? ThemeMode.dark : ThemeMode.light,
      theme: AppStyles.getTheme(false),
      darkTheme: AppStyles.getTheme(true),
      home: _buildHome(auth),
      onGenerateRoute: AppRouter.generateRoute,
    );
  }

  Widget _buildHome(AuthProvider auth) {
    if (auth.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!auth.isAuthed) {
      return const WelcomeScreen();
    }

    return const HomeScreen();
  }
}
