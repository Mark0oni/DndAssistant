import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../theme/app_styles.dart';
import '../theme/app_colors.dart';

/// Тип баннера: цвет, заголовок по умолчанию и иконка.
enum AppToastKind {
  success,
  error,
  warning,
  info,
}

/// Всплывающая скруглённая плашка под вырезом камеры с анимацией.
class AppMessenger {
  AppMessenger._();

  static OverlayEntry? _entry;

  static void _showWithOverlay(
    OverlayState overlay, {
    required String message,
    AppToastKind kind = AppToastKind.info,
    String? title,
    Duration visibleDuration = const Duration(seconds: 3),
    Duration slideDuration = const Duration(milliseconds: 420),
  }) {
    final text = message.trim();
    if (text.isEmpty) return;

    dismiss();

    OverlayEntry? entryRef;
    final entry = OverlayEntry(
      builder: (ctx) => _ToastOverlay(
        title: title ?? defaultTitle(kind),
        message: text,
        kind: kind,
        visibleDuration: visibleDuration,
        slideDuration: slideDuration,
        removeSelf: () {
          if (AppMessenger._entry != entryRef) return;
          entryRef?.remove();
          AppMessenger._entry = null;
        },
      ),
    );
    entryRef = entry;
    _entry = entry;
    overlay.insert(entry);
  }

  static void dismiss() {
    _entry?.remove();
    _entry = null;
  }

  static String defaultTitle(AppToastKind kind) {
    switch (kind) {
      case AppToastKind.success:
        return AppStrings.toastSuccessTitle;
      case AppToastKind.error:
        return AppStrings.toastErrorTitle;
      case AppToastKind.warning:
        return AppStrings.toastWarningTitle;
      case AppToastKind.info:
        return AppStrings.toastInfoTitle;
    }
  }

  static void show(
    BuildContext context, {
    required String message,
    AppToastKind kind = AppToastKind.info,
    String? title,
    Duration visibleDuration = const Duration(seconds: 3),
    Duration slideDuration = const Duration(milliseconds: 420),
  }) {
    final overlay = Overlay.of(context, rootOverlay: true);
    _showWithOverlay(
      overlay,
      message: message,
      kind: kind,
      title: title,
      visibleDuration: visibleDuration,
      slideDuration: slideDuration,
    );
  }

  static void showSuccess(BuildContext context, String message) =>
      show(context, message: message, kind: AppToastKind.success);

  static void showError(BuildContext context, String message) =>
      show(context, message: message, kind: AppToastKind.error);

  static void showWarning(BuildContext context, String message) =>
      show(context, message: message, kind: AppToastKind.warning);

  static void showInfo(BuildContext context, String message) =>
      show(context, message: message, kind: AppToastKind.info);

  /// Закрывает текущий маршрут (например диалог) и показывает тост на корневом overlay.
  ///
  /// Тост планируется на кадр после [Navigator.pop]: вставка в [Overlay] в том же
  /// кадре, что и закрытие маршрута, иногда бросает исключение; вызывающий `try/catch`
  /// (например диалог настроек) тогда ошибочно показывал «ошибку» при успешном API.
  static void popRouteAndShow(
    BuildContext dialogContext, {
    required String message,
    AppToastKind kind = AppToastKind.success,
    String? title,
    dynamic popResult,
    Duration visibleDuration = const Duration(seconds: 3),
  }) {
    final rootNav = Navigator.of(dialogContext, rootNavigator: true);
    final overlay = rootNav.overlay;
    rootNav.pop(popResult);

    void tryShow() {
      if (overlay == null) return;
      try {
        _showWithOverlay(
          overlay,
          message: message,
          kind: kind,
          title: title,
          visibleDuration: visibleDuration,
        );
      } catch (_) {
        // Один повтор на следующий кадр — редкий гон при закрытии диалога.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (overlay.mounted) {
            try {
              _showWithOverlay(
                overlay,
                message: message,
                kind: kind,
                title: title,
                visibleDuration: visibleDuration,
              );
            } catch (_) {}
          }
        });
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => tryShow());
  }
}

class _ToastOverlay extends StatefulWidget {
  const _ToastOverlay({
    required this.title,
    required this.message,
    required this.kind,
    required this.visibleDuration,
    required this.slideDuration,
    required this.removeSelf,
  });

  final String title;
  final String message;
  final AppToastKind kind;
  final Duration visibleDuration;
  final Duration slideDuration;
  final VoidCallback removeSelf;

  @override
  State<_ToastOverlay> createState() => _ToastOverlayState();
}

class _ToastOverlayState extends State<_ToastOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slide;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.slideDuration,
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, -1.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);

    _controller.forward();

    Future<void>.delayed(widget.visibleDuration).then((_) async {
      if (!mounted) return;
      await _controller.reverse();
      if (!mounted) return;
      widget.removeSelf();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _accent(AppToastKind k, bool isDark) {
    switch (k) {
      case AppToastKind.success:
        return AppStyles.success;
      case AppToastKind.error:
        return AppStyles.error;
      case AppToastKind.warning:
        return AppStyles.warning;
      case AppToastKind.info:
        return AppStyles.primaryAccent(isDark);
    }
  }

  IconData _icon(AppToastKind k) {
    switch (k) {
      case AppToastKind.success:
        return Icons.check_circle_rounded;
      case AppToastKind.error:
        return Icons.error_rounded;
      case AppToastKind.warning:
        return Icons.warning_rounded;
      case AppToastKind.info:
        return Icons.info_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = _accent(widget.kind, isDark);
    final surface = AppColors.toastSurface(isDark);
    final onSurface = AppStyles.text(isDark);
    final maxToastWidth =
        (MediaQuery.sizeOf(context).width - 32).clamp(200.0, 380.0);

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          Positioned.fill(
            child: SafeArea(
              bottom: false,
              left: false,
              right: false,
              minimum: const EdgeInsets.only(top: 6),
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SlideTransition(
                    position: _slide,
                    child: FadeTransition(
                      opacity: _fade,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: accent.withOpacity(isDark ? 0.55 : 0.35),
                            width: 1.2,
                          ),
                          
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(21),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: maxToastWidth,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(9),
                                    decoration: BoxDecoration(
                                      color: accent.withOpacity(0.15),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      _icon(widget.kind),
                                      color: accent,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          widget.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.2,
                                            color: accent,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          widget.message,
                                          textAlign: TextAlign.start,
                                          style: TextStyle(
                                            fontSize: 15,
                                            height: 1.35,
                                            fontWeight: FontWeight.w500,
                                            color: onSurface,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
