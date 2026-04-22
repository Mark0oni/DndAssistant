import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/auth_provider.dart';
import 'providers/character_provider.dart';
import 'providers/friend_provider.dart';
import 'providers/chat_inbox_provider.dart';
import 'providers/notifications_provider.dart';
import 'providers/reference_provider.dart';
import 'providers/session_provider.dart';
import 'providers/theme_provider.dart';

import 'app_navigator_key.dart';
import 'features/auth/screens/welcome_screen.dart';
import 'features/main/screens/home_screen.dart';
import 'router/app_router.dart';
import 'services/in_app_notifications/in_app_notifications_scheduler.dart';
import 'services/presence_service.dart';
import 'services/firebase_chat_auth_service.dart';

import 'core/theme/app_styles.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool('isDark') ?? false;

  runApp(DndAssistantApp(initialIsDark: isDark));
}

/// Главное приложение для DnD Assistant.
class DndAssistantApp extends StatelessWidget {
  /// Инициализирует приложение с темой.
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
        ChangeNotifierProvider(create: (_) => NotificationsProvider()),
        ChangeNotifierProxyProvider<AuthProvider, CharacterProvider>(
          create: (_) => CharacterProvider(),
          update: (_, auth, character) {
            character ??= CharacterProvider();
            character.setUserId(auth.userId);
            return character;
          },
        ),
        ChangeNotifierProvider(create: (_) => FriendProvider()),
        Provider<ChatInboxProvider>(
          create: (_) => ChatInboxProvider(),
          dispose: (_, inbox) => inbox.dispose(),
        ),
        ChangeNotifierProvider(create: (_) => ReferenceProvider()),
        ChangeNotifierProvider(create: (_) => SessionProvider()),
      ],
      child: const _Root(),
    );
  }
}

/// Корневой виджет для DnD Assistant.
class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> with WidgetsBindingObserver {
  bool _hydrated = false;
  bool _notificationsHydrated = false;
  bool _presenceStarted = false;
  bool _friendsAutoRefreshStarted = false;
  bool _firebaseChatStarted = false;
  bool _inAppNotificationsKickoff = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _notificationsHydrated) return;
      _notificationsHydrated = true;
      final notifications =
          Provider.of<NotificationsProvider>(context, listen: false);
      notifications.hydrate();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.isAuthed) {
        InAppNotificationsScheduler.instance.schedule();
        Provider.of<FriendProvider>(context, listen: false)
            .ensureFresh(maxAge: Duration.zero);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final auth = context.watch<AuthProvider>();
    context.read<ChatInboxProvider>().setCurrentUser(auth.userId);

    if (auth.isAuthed && !_presenceStarted) {
      _presenceStarted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        PresenceService.instance.start(context);
      });
    }
    if (auth.isAuthed && !_friendsAutoRefreshStarted) {
      _friendsAutoRefreshStarted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<FriendProvider>().startAutoRefresh();
      });
    }
    if (auth.isAuthed && !_firebaseChatStarted) {
      _firebaseChatStarted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        try {
          await FirebaseChatAuthService.instance.startIfNeeded();
        } catch (_) {}
      });
    }
    if (!auth.isAuthed && _presenceStarted) {
      _presenceStarted = false;
      PresenceService.instance.stop();
    }
    if (!auth.isAuthed && _friendsAutoRefreshStarted) {
      _friendsAutoRefreshStarted = false;
      context.read<FriendProvider>().stopAutoRefresh();
    }
    if (!auth.isAuthed && _firebaseChatStarted) {
      _firebaseChatStarted = false;
      FirebaseChatAuthService.instance.stop();
    }

    if (auth.isAuthed && !_inAppNotificationsKickoff) {
      _inAppNotificationsKickoff = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        InAppNotificationsScheduler.instance.schedule();
      });
    }
    if (!auth.isAuthed) {
      _inAppNotificationsKickoff = false;
    }

    return MaterialApp(
      navigatorKey: appNavigatorKey,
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
