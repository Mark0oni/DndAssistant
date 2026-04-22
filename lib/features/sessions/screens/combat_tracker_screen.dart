import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/fantasy_decorations.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../core/widgets/section_toolbar.dart';
import '../../../domain/models/session/session_participant_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/session_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../game_tools/widgets/game_tool_scaffold.dart';
import '../widgets/add_participant_dialog.dart';

class CombatTrackerScreen extends StatelessWidget {
  const CombatTrackerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _CombatTrackerBody();
  }
}

class _CombatTrackerBody extends StatefulWidget {
  const _CombatTrackerBody();

  @override
  State<_CombatTrackerBody> createState() => _CombatTrackerBodyState();
}

class _CombatTrackerBodyState extends State<_CombatTrackerBody> {
  int? _sessionId;
  bool _loading = false;
  String? _error;
  List<SessionParticipant> _participants = const [];
  SessionParticipant? _currentTurn;
  int _round = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SessionProvider>().loadSessions().then((_) {
        if (!mounted) return;
        final sessions = context.read<SessionProvider>().sessions;
        if (sessions.isNotEmpty && _sessionId == null) {
          setState(() => _sessionId = sessions.first.id);
        }
        _reload();
      });
    });
  }

  Future<void> _reload() async {
    final sessionId = _sessionId;
    if (sessionId == null || _loading) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final provider = context.read<SessionProvider>();
      final results = await Future.wait([
        provider.getSessionParticipants(sessionId),
        provider.getCurrentTurn(sessionId),
        provider.getCurrentRound(sessionId),
      ]);

      final participants = (results[0] as List<SessionParticipant>)
          .toList(growable: false)
        ..sort((a, b) {
          if (a.isActive != b.isActive) return a.isActive ? -1 : 1;
          return b.initiative.compareTo(a.initiative);
        });

      setState(() {
        _participants = participants;
        _currentTurn = results[1] as SessionParticipant?;
        _round = results[2] as int? ?? 1;
      });
    } catch (e) {
      setState(() {
        _error = ErrorHandler.message(e);
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _nextTurn() async {
    final sessionId = _sessionId;
    if (sessionId == null) return;
    try {
      final ok = await context.read<SessionProvider>().nextTurn(sessionId);
      if (!mounted) return;
      if (!ok) {
        context.showAppToast('Не удалось перейти к следующему ходу',
            kind: AppToastKind.error);
        return;
      }
      await _reload();
    } catch (e) {
      if (!mounted) return;
      context.showAppToast(ErrorHandler.message(e), kind: AppToastKind.error);
    }
  }

  Future<void> _adjustHp(SessionParticipant p, int delta) async {
    final sessionId = _sessionId;
    if (sessionId == null) return;

    final current = p.currentHp ?? 0;
    final maxHp = p.maxHp;
    final next = maxHp == null ? (current + delta) : (current + delta).clamp(0, maxHp);

    try {
      final ok = await context.read<SessionProvider>().updateParticipantHp(
            sessionId: sessionId,
            participantId: p.id,
            newHp: next,
          );
      if (!mounted) return;
      if (!ok) {
        context.showAppToast('Не удалось обновить HP', kind: AppToastKind.error);
        return;
      }
      await _reload();
    } catch (e) {
      if (!mounted) return;
      context.showAppToast(ErrorHandler.message(e), kind: AppToastKind.error);
    }
  }

  void _openAddParticipantDialog() {
    final sessionId = _sessionId;
    if (sessionId == null) return;
    showDialog(
      context: context,
      builder: (_) => AddParticipantDialog(
        sessionId: sessionId,
        onAdded: () {
          _reload();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<SessionProvider>();

    final sessions = provider.sessions;
    final selectedSession =
        sessions.where((s) => s.id == _sessionId).firstOrNull;

    return GameToolScaffold(
      title: 'Трекер боя',
      bottomBar: _sessionId == null
          ? null
          : SafeArea(
              top: false,
              child: Container(
                padding: AppSpacing.notificationsPanelListPadding,
                decoration: BoxDecoration(
                  color: AppStyles.card(isDark),
                  
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _loading ? null : _reload,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Обновить'),
                      ),
                    ),
                    if (auth.isMaster) ...[
                      AppSpacing.w12,
                      Expanded(
                        child: AppButton(
                          label: 'След. ход',
                          icon: Icons.skip_next,
                          onPressed: _nextTurn,
                          isLoading: _loading,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
      body: SingleChildScrollView(
        padding: AppStyles.paddingScreen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionToolbar(
              title: 'Сессия',
              subtitle: selectedSession?.name ?? 'Выберите сессию',
              icon: Icons.auto_stories,
              isDark: isDark,
              trailing: auth.isMaster
                  ? FantasyIconButton(
                      icon: Icons.person_add,
                      onPressed: _openAddParticipantDialog,
                      tooltip: 'Добавить NPC/монстра',
                      isDark: isDark,
                    )
                  : null,
            ),
            AppSpacing.gap12,
            AppSurface(
              isDark: isDark,
              variant: AppSurfaceVariant.card,
              padding: AppSpacing.all14,
              child: DropdownButtonFormField<int>(
                value: _sessionId,
                isExpanded: true,
                decoration: AppStyles.inputDecoration(isDark).copyWith(
                  labelText: 'Сессия',
                  prefixIcon: const Icon(Icons.auto_stories),
                ),
                items: sessions
                    .map(
                      (s) => DropdownMenuItem(
                        value: s.id,
                        child: Text(
                          s.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (id) async {
                  if (id == null) return;
                  setState(() => _sessionId = id);
                  await _reload();
                },
              ),
            ),
            AppSpacing.gap16,
            Row(
              children: [
                Expanded(
                  child: AppSurface(
                    isDark: isDark,
                    variant: AppSurfaceVariant.card,
                    padding: AppSpacing.all14,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Раунд', style: AppStyles.captionBold(isDark)),
                        AppSpacing.gap6,
                        Text(
                          '$_round',
                          style: AppStyles.valueLarge(isDark)
                              .copyWith(fontSize: 26),
                        ),
                      ],
                    ),
                  ),
                ),
                AppSpacing.w12,
                Expanded(
                  child: AppSurface(
                    isDark: isDark,
                    variant: AppSurfaceVariant.card,
                    padding: AppSpacing.all14,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Ход', style: AppStyles.captionBold(isDark)),
                        AppSpacing.gap6,
                        Text(
                          _currentTurn == null
                              ? '—'
                              : _displayName(_currentTurn!),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppStyles.bodyMediumBold(isDark).copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            AppSpacing.gap16,
            SectionToolbar(
              title: 'Участники',
              subtitle: _loading
                  ? 'Загрузка…'
                  : 'Всего: ${_participants.length}',
              icon: Icons.groups_2_outlined,
              isDark: isDark,
            ),
            AppSpacing.gap12,
            if (_error != null)
              AppSurface(
                isDark: isDark,
                variant: AppSurfaceVariant.card,
                padding: AppSpacing.medium,
                child: Text(
                  _error!,
                  style: AppStyles.body(isDark),
                ),
              )
            else if (_sessionId == null)
              AppSurface(
                isDark: isDark,
                variant: AppSurfaceVariant.card,
                padding: AppSpacing.medium,
                child: Text(
                  'Создайте или войдите в сессию, чтобы использовать трекер боя.',
                  style: AppStyles.body(isDark),
                  textAlign: TextAlign.center,
                ),
              )
            else if (_participants.isEmpty && !_loading)
              AppSurface(
                isDark: isDark,
                variant: AppSurfaceVariant.card,
                padding: AppSpacing.medium,
                child: Text(
                  auth.isMaster
                      ? 'Пока нет участников. Добавьте NPC/монстра или дождитесь игроков.'
                      : 'Пока нет участников.',
                  style: AppStyles.body(isDark),
                  textAlign: TextAlign.center,
                ),
              )
            else
              ..._participants.map((p) {
                final hpText = p.currentHp == null
                    ? '—'
                    : p.maxHp == null
                        ? '${p.currentHp}'
                        : '${p.currentHp}/${p.maxHp}';
                final acText = p.armorClass?.toString() ?? '—';

                return Padding(
                  padding: AppSpacing.padBottom12,
                  child: AppSurface(
                    isDark: isDark,
                    variant: AppSurfaceVariant.card,
                    padding: AppSpacing.all14,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: (p.isActive ? AppStyles.gold : AppStyles.primaryAccent(isDark))
                                .withOpacity(isDark ? 0.22 : 0.14),
                            borderRadius: AppRadii.mediumRadius,
                            border: Border.all(
                              color: (p.isActive
                                      ? AppStyles.gold
                                      : AppStyles.primaryAccent(isDark))
                                  .withOpacity(0.25),
                              width: 1.5,
                            ),
                          ),
                          child: Icon(
                            _roleIcon(p.role),
                            color: p.isActive ? AppStyles.gold : AppStyles.primaryAccent(isDark),
                          ),
                        ),
                        AppSpacing.w12,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _displayName(p),
                                      style: AppStyles.bodyMediumBold(isDark)
                                          .copyWith(fontWeight: FontWeight.w900),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  AppSpacing.w8,
                                  FantasyBadge(
                                    text: 'INI ${p.initiative}',
                                    color: AppStyles.primaryAccent(isDark),
                                    isDark: isDark,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ],
                              ),
                              AppSpacing.gap8,
                              Row(
                                children: [
                                  Expanded(
                                    child: _StatPill(
                                      label: 'HP',
                                      value: hpText,
                                      icon: Icons.favorite_border,
                                      isDark: isDark,
                                    ),
                                  ),
                                  AppSpacing.w10,
                                  Expanded(
                                    child: _StatPill(
                                      label: 'AC',
                                      value: acText,
                                      icon: Icons.shield_outlined,
                                      isDark: isDark,
                                    ),
                                  ),
                                ],
                              ),
                              if (auth.isMaster && p.currentHp != null) ...[
                                AppSpacing.gap10,
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    _HpButton(
                                      label: '-5',
                                      isDark: isDark,
                                      onTap: _loading
                                          ? null
                                          : () => _adjustHp(p, -5),
                                    ),
                                    _HpButton(
                                      label: '-1',
                                      isDark: isDark,
                                      onTap: _loading
                                          ? null
                                          : () => _adjustHp(p, -1),
                                    ),
                                    _HpButton(
                                      label: '+1',
                                      isDark: isDark,
                                      onTap: _loading
                                          ? null
                                          : () => _adjustHp(p, 1),
                                    ),
                                    _HpButton(
                                      label: '+5',
                                      isDark: isDark,
                                      onTap: _loading
                                          ? null
                                          : () => _adjustHp(p, 5),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  String _displayName(SessionParticipant p) {
    final n = (p.characterName ?? p.username).trim();
    return n.isEmpty ? 'Без имени' : n;
  }

  IconData _roleIcon(String role) {
    switch (role) {
      case 'monster':
        return Icons.pets;
      case 'npc':
        return Icons.face;
      default:
        return Icons.person;
    }
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool isDark;

  const _StatPill({
    required this.label,
    required this.value,
    required this.icon,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.symmetricH12V10,
      decoration: BoxDecoration(
        color: (isDark ? Colors.white : Colors.black).withOpacity(0.06),
        borderRadius: AppRadii.mediumRadius,
        border: Border.all(
          color: (isDark ? Colors.white : Colors.black).withOpacity(0.14),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppStyles.sectionLeadIconTint(isDark)),
          AppSpacing.w8,
          Text(
            '$label: ',
            style: AppStyles.captionBold(isDark).copyWith(fontSize: 12),
          ),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppStyles.bodyMediumBold(isDark).copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HpButton extends StatelessWidget {
  final String label;
  final bool isDark;
  final VoidCallback? onTap;

  const _HpButton({
    required this.label,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.smallRadius,
        child: Container(
          padding: AppSpacing.symmetricH12V10,
          decoration: BoxDecoration(
            color: enabled
                ? AppStyles.primaryAccent(isDark).withOpacity(isDark ? 0.18 : 0.12)
                : Colors.transparent,
            borderRadius: AppRadii.smallRadius,
            border: Border.all(
              color: (enabled ? AppStyles.primaryAccent(isDark) : AppStyles.steel)
                  .withOpacity(0.28),
              width: 1.2,
            ),
          ),
          child: Text(
            label,
            style: AppStyles.bodySmallBold(isDark).copyWith(
              color: enabled ? AppStyles.primaryAccent(isDark) : AppStyles.textSecondary(isDark),
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

