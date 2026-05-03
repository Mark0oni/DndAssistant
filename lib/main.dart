import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/auth_provider.dart';
import 'providers/game_tab_entry_notifier.dart';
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
import 'services/presence_service.dart';
import 'services/firebase_chat_auth_service.dart';
import 'data/api/api_service.dart';

import 'core/constants/app_strings.dart';
import 'core/theme/app_styles.dart';
import 'core/theme/app_accent_scope.dart';

/// Главная функция приложения
/// Инициализирует Firebase и SharedPreferences
/// Создает экземпляр приложения с темой по умолчанию
/// Создает провайдеры для работы с данными
/// Возвращает приложение с темой по умолчанию
/// [initialIsDark] - начальная тема приложения
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool('isDark') ?? false;

  runApp(DndAssistantApp(initialIsDark: isDark));
}

/// Главное приложение для DnD Assistant
class DndAssistantApp extends StatelessWidget {
  /// Инициализирует приложение с темой по умолчанию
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
        ChangeNotifierProxyProvider<AuthProvider, GameTabEntryNotifier>(
          create: (_) => GameTabEntryNotifier(),
          update: (_, auth, previous) {
            final n = previous!;
            n.onAuthUserChanged(auth.userId);
            return n;
          },
        ),
        ChangeNotifierProxyProvider<AuthProvider, NotificationsProvider>(
          create: (_) => NotificationsProvider(),
          update: (_, auth, notifications) {
            notifications ??= NotificationsProvider();
            notifications.setUserId(auth.userId);
            return notifications;
          },
        ),
        ChangeNotifierProxyProvider<AuthProvider, CharacterProvider>(
          create: (_) => CharacterProvider(),
          update: (_, auth, character) {
            character ??= CharacterProvider();
            character.setUserId(auth.userId);
            return character;
          },
        ),
        ChangeNotifierProxyProvider<AuthProvider, FriendProvider>(
          create: (_) => FriendProvider(),
          update: (_, auth, friends) {
            friends ??= FriendProvider();
            friends.setUserId(auth.userId);
            return friends;
          },
        ),
        Provider<ChatInboxProvider>(
          create: (_) => ChatInboxProvider(),
          dispose: (_, inbox) => inbox.dispose(),
        ),
        ChangeNotifierProvider(create: (_) => ReferenceProvider()),
        ChangeNotifierProxyProvider<AuthProvider, SessionProvider>(
          create: (_) => SessionProvider(),
          update: (_, auth, sessions) {
            sessions ??= SessionProvider();
            sessions.setUserId(auth.userId);
            return sessions;
          },
        ),
      ],
      child: const _Root(),
    );
  }
}

/// Корневой виджет для DnD Assistant
class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

/// Состояние корневого виджета
class _RootState extends State<_Root> with WidgetsBindingObserver {
  bool _hydrated = false;
  bool _presenceStarted = false;
  bool _friendsAutoRefreshStarted = false;
  bool _firebaseChatStarted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ApiService.onAuthInvalidated = () async {
      if (!mounted) return;
      await context.read<AuthProvider>().discardLocalSession();
    };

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
  void dispose() {
    ApiService.onAuthInvalidated = null;
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed && mounted) {
      final auth = context.read<AuthProvider>();
      if (auth.isAuthed) {
        unawaited(ApiService.refreshAccessSoonIfStale());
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
          await FirebaseChatAuthService.instance
              .startIfNeeded(expectedUserId: auth.userId);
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

    return MaterialApp(
      navigatorKey: appNavigatorKey,
      debugShowCheckedModeBanner: false,
      themeMode: themeProvider.isDark ? ThemeMode.dark : ThemeMode.light,
      theme: AppStyles.getTheme(false),
      darkTheme: AppStyles.getTheme(true),
      builder: (context, child) {
        return AppAccentScope(
          child: child ?? const SizedBox.shrink(),
        );
      },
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

    if (!auth.isAuthed && auth.shouldRetrySessionLoad) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    auth.error ??
                        AppStrings.noInternetConnection,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () {
                      auth.hydrate();
                    },
                    child: Text(AppStrings.retry),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (!auth.isAuthed) {
      return const WelcomeScreen();
    }

    return const HomeScreen();
  }
}
