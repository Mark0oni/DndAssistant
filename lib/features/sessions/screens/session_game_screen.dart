import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../domain/models/session/session_model.dart';
import '../../../domain/models/session/session_message_model.dart';
import '../../../providers/theme_provider.dart';
import '../../../providers/session_provider.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../widgets/chat_widget.dart';
import '../../dice/widgets/dice_roller_card.dart';
import 'journal_screen.dart';

/// Экран активной игровой сессии
class SessionGameScreen extends StatefulWidget {
  final Session session;

  const SessionGameScreen({
    super.key,
    required this.session,
  });

  @override
  State<SessionGameScreen> createState() => _SessionGameScreenState();
}

class _SessionGameScreenState extends State<SessionGameScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<SessionMessage> _messages = [];
  bool _isPollingPaused = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // Откладываем загрузку до завершения build фазы
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadMessages();
        _startPolling();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _isPollingPaused = true;
    super.dispose();
  }

  void _startPolling() {
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && !_isPollingPaused) {
        _loadMessages();
        _startPolling();
      }
    });
  }

  Future<void> _loadMessages() async {
    if (!mounted || _isPollingPaused) return;
    try {
      final provider = context.read<SessionProvider>();
      final messages = await provider.getSessionMessages(widget.session.id);
      if (mounted && !_isPollingPaused) {
        setState(() {
          _messages = messages;
        });
      }
    } catch (e) {
      // Silently handle errors during polling
    }
  }

  Future<void> _handleSendMessage(String message) async {
    try {
      final provider = context.read<SessionProvider>();
      await provider.sendMessage(
        sessionId: widget.session.id,
        message: message,
      );
      await _loadMessages();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppStrings.error}: $e'),
            backgroundColor: AppStyles.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.session.name,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: AppStyles.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.casino), text: 'Кости'),
            Tab(icon: Icon(Icons.chat), text: 'Чат'),
            Tab(icon: Icon(Icons.book), text: 'Журнал'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Dice Roller Tab
          SingleChildScrollView(
            padding: AppStyles.paddingScreen,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                DiceRollerCard(isDark: isDark),
              ],
            ),
          ),
          // Chat Tab
          SingleChildScrollView(
            padding: AppStyles.paddingScreen,
            child: ChatWidget(
              sessionId: widget.session.id,
              isDark: isDark,
              messages: _messages,
              onSendMessage: _handleSendMessage,
            ),
          ),
          // Journal Tab
          JournalScreen(session: widget.session),
        ],
      ),
    );
  }
}
