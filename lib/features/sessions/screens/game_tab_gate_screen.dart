import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/local/game_tab_entry_prefs.dart';
import '../../../providers/auth_provider.dart';
import 'game_tab_entry_screen.dart';
import 'sessions_tool_screen.dart';

/// Шлюз вкладки «Кампании»: при первом посещении для аккаунта — выбор роли, затем список кампаний
class GameTabGateScreen extends StatefulWidget {
  /// Как в [SessionsToolScreen]: в [HomeScreen] заголовок уже в AppBar вкладки
  const GameTabGateScreen({super.key, this.showToolAppBar = true});

  final bool showToolAppBar;

  @override
  State<GameTabGateScreen> createState() => _GameTabGateScreenState();
}

class _GameTabGateScreenState extends State<GameTabGateScreen> {
  bool? _entryDone;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadPrefs());
  }

  Future<void> _loadPrefs() async {
    final uid = context.read<AuthProvider>().userId;
    if (!mounted) return;
    if (uid == null) {
      setState(() => _entryDone = true);
      return;
    }
    final done = await GameTabEntryPrefs.isEntryCompleted(uid);
    if (!mounted) return;
    setState(() => _entryDone = done);
  }

  void _onEntryFinished() {
    setState(() => _entryDone = true);
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().userId;
    if (uid == null) {
      return SessionsToolScreen(showToolAppBar: widget.showToolAppBar);
    }
    if (_entryDone == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_entryDone == false) {
      return GameTabEntryScreen(
        showToolAppBar: widget.showToolAppBar,
        onFinished: _onEntryFinished,
      );
    }
    return SessionsToolScreen(showToolAppBar: widget.showToolAppBar);
  }
}
