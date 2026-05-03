import 'package:flutter/material.dart';

import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/widgets/app_surface.dart';

/// Форматированное отображение текстовых выдержек из правил с заголовками, списками и выделением **жирного** и чисел/kubов
class CharacterCreationTheorySupplementFormatted {
  CharacterCreationTheorySupplementFormatted._();

  /// Карточка с разбором строк (markdown-подобный текст после перевода)
  static Widget buildCard({
    required BuildContext context,
    required String raw,
    required bool isDark,
    required Color accent,
    required Color emphasisColor,
  }) {
    final trimmed = raw.replaceAll('\r\n', '\n').trim();
    if (trimmed.isEmpty) {
      return const SizedBox.shrink();
    }

    return AppSurface(
      isDark: isDark,
      variant: AppSurfaceVariant.card,
      padding: AppSpacing.large,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: _buildBlocks(
          context,
          trimmed,
          isDark,
          accent,
          emphasisColor,
        ),
      ),
    );
  }

  static List<Widget> _buildBlocks(
    BuildContext context,
    String raw,
    bool isDark,
    Color accent,
    Color emphasisColor,
  ) {
    final lines = raw.split('\n');
    final out = <Widget>[];
    var i = 0;

    TextStyle baseBody(BuildContext ctx) =>
        Theme.of(ctx).textTheme.bodyMedium?.copyWith(
              color: AppStyles.text(isDark),
              height: 1.55,
            ) ??
            AppStyles.body(isDark).copyWith(height: 1.55);

    while (i < lines.length) {
      final line = lines[i];
      final trimmed = line.trim();

      if (trimmed.isEmpty) {
        i++;
        continue;
      }

      // Таблица с вертикальными чертами (Open5e / markdown)
      if (_isLikelyMarkdownTableRow(trimmed)) {
        final parsed = _parseMarkdownTable(lines, i);
        if (parsed.rows.isNotEmpty) {
          out.add(
            _MarkdownTableWidget(
              rows: parsed.rows,
              isDark: isDark,
              accent: accent,
              emphasisColor: emphasisColor,
              baseBody: baseBody(context),
            ),
          );
          i = parsed.nextIndex;
          continue;
        }
      }

      // Заголовок ### / ## / #
      final hd = RegExp(r'^(#{1,6})\s+(.+)$').firstMatch(trimmed);
      if (hd != null) {
        final level = hd.group(1)!.length;
        final title = _stripMdBold(hd.group(2)!);
        out.add(Padding(
          padding: EdgeInsets.only(
            bottom: out.isEmpty ? 6 : 12,
            top: out.isEmpty ? 0 : 4,
          ),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  height: 1.25,
                  color: accent,
                  letterSpacing: level >= 3 ? 0.2 : 0,
                ),
          ),
        ));
        i++;
        continue;
      }

      // Маркированный или нумерованный список
      final bullet = RegExp(r'^[\-*•]\s+(.+)$').firstMatch(trimmed);
      final numbered = RegExp(r'^\d+\.\s+(.+)$').firstMatch(trimmed);
      if (bullet != null || numbered != null) {
        final items = <String>[];
        while (i < lines.length) {
          final row = lines[i].trim();
          if (row.isEmpty) break;
          final b = RegExp(r'^[\-*•]\s+(.+)$').firstMatch(row);
          final n = RegExp(r'^\d+\.\s+(.+)$').firstMatch(row);
          if (b == null && n == null) break;
          items.add(_stripMdBold((b ?? n!).group(1)!));
          i++;
        }
        out.add(Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: items.asMap().entries.map((e) {
              final idx = e.key;
              final text = e.value;
              return Padding(
                padding: EdgeInsets.only(
                  bottom: idx < items.length - 1 ? 8 : 0,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      margin: const EdgeInsets.only(top: 2),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: isDark ? 0.22 : 0.14),
                        borderRadius: AppRadii.smallRadius,
                      ),
                      alignment: Alignment.center,
                      child: Icon(Icons.circle, size: 8, color: accent),
                    ),
                    AppSpacing.w10,
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: baseBody(context),
                          children: _emphasisSpansForLine(
                            text,
                            baseBody(context),
                            emphasisColor,
                            accent,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ));
        continue;
      }

      // Обычный абзац: непрерывные строки без структурных префиксов
      final buf = StringBuffer();
      final paragraphStart = i;
      while (i < lines.length) {
        final rawLine = lines[i];
        final t = rawLine.trimRight();
        if (t.trim().isEmpty) break;
        if (_looksStructural(trimmedLeft: rawLine.trimLeft())) break;
        buf.writeln(t);
        i++;
      }
      final para = buf.toString().trim();
      if (para.isEmpty) {
        if (i == paragraphStart) {
          i++;
        }
        continue;
      }
      final paraMerged =
          _stripMdBold(para.replaceAll(RegExp(r'\s*\n\s*'), ' ').trim());
      out.add(Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: RichText(
          text: TextSpan(
            style: baseBody(context),
            children: _emphasisSpansForLine(
              paraMerged,
              baseBody(context),
              emphasisColor,
              accent,
            ),
          ),
        ),
      ));
    }

    return out;
  }

  /// Убирает оставшиеся ** вокруг фрагментов для заголовков списков
  static String _stripMdBold(String s) {
    return s.replaceAllMapped(RegExp(r'\*\*([^*]+)\*\*'), (m) => m.group(1)!);
  }

  static bool _looksStructural({required String trimmedLeft}) {
    if (RegExp(r'^#{1,6}\s+').hasMatch(trimmedLeft)) return true;
    if (RegExp(r'^[\-*•]\s+').hasMatch(trimmedLeft)) return true;
    if (RegExp(r'^\d+\.\s+').hasMatch(trimmedLeft)) return true;
    if (_isLikelyMarkdownTableRow(trimmedLeft.trim())) return true;
    return false;
  }

  static bool _isLikelyMarkdownTableRow(String line) {
    final t = line.trim();
    return t.contains('|') && t.split('|').length >= 2;
  }

  static bool _markdownCellIsDashRule(String raw) {
    final x = raw.trim().replaceAll(' ', '');
    if (x.isEmpty) return true;
    return RegExp(r'^:?-+:?$').hasMatch(x);
  }

  static bool _isMarkdownTableSeparatorRow(String line) {
    final cells = _splitMarkdownTableCells(line);
    final meaningful = cells.where((c) => c.trim().isNotEmpty).toList();
    if (meaningful.isEmpty) return false;
    return meaningful.every(_markdownCellIsDashRule);
  }

  static List<String> _splitMarkdownTableCells(String line) {
    var s = line.trim();
    if (s.startsWith('|')) s = s.substring(1);
    if (s.endsWith('|')) s = s.substring(0, s.length - 1);
    return s.split('|').map((c) => c.trim()).toList();
  }

  /// Парсер строк подряд, выглядящих как `| ячейки |`
  static ({List<List<String>> rows, int nextIndex}) _parseMarkdownTable(
    List<String> lines,
    int start,
  ) {
    final rawRows = <List<String>>[];
    var i = start;
    while (i < lines.length) {
      final line = lines[i];
      final t = line.trimRight();
      if (t.trim().isEmpty) break;
      if (!_isLikelyMarkdownTableRow(t)) break;
      if (_isMarkdownTableSeparatorRow(t)) {
        i++;
        continue;
      }
      rawRows.add(_splitMarkdownTableCells(t));
      i++;
    }
    if (rawRows.isEmpty) {
      return (rows: rawRows, nextIndex: start);
    }
    final maxCols =
        rawRows.fold<int>(0, (m, r) => r.length > m ? r.length : m);
    final rows = rawRows.map((r) {
      final copy = List<String>.from(r);
      while (copy.length < maxCols) {
        copy.add('');
      }
      return copy;
    }).toList();
    return (rows: rows, nextIndex: i);
  }

  /// Спаны: **жирное** акцентом, числа вида NdN / КД / +N и DC — вторичным акцентом
  static List<InlineSpan> _emphasisSpansForLine(
    String line,
    TextStyle base,
    Color gameHighlight,
    Color accentBold,
  ) {
    final parts = _splitMarkdownBold(line);
    final spans = <InlineSpan>[];

    void addGameSpans(String plain) {
      final re = RegExp(
        r'(DC\s*\d+|КД\s*\d+|d\d+|D\d+\b|\+\d+|−\d+|-\d+|\d+d\d+\b)',
        caseSensitive: false,
      );
      var start = 0;
      for (final m in re.allMatches(plain)) {
        if (m.start > start) {
          spans.add(TextSpan(text: plain.substring(start, m.start)));
        }
        spans.add(
          TextSpan(
            text: plain.substring(m.start, m.end),
            style: base.copyWith(
              fontWeight: FontWeight.w900,
              color: gameHighlight,
            ),
          ),
        );
        start = m.end;
      }
      if (start < plain.length) {
        spans.add(TextSpan(text: plain.substring(start)));
      }
    }

    for (final p in parts) {
      if (p.bold) {
        spans.add(
          TextSpan(
            text: p.text,
            style: base.copyWith(
              fontWeight: FontWeight.w900,
              color: accentBold,
            ),
          ),
        );
      } else {
        final sub = _splitQuotedTerms(p.text, base);
        for (final q in sub) {
          if (q.quoted) {
            spans.add(
              TextSpan(
                text: q.text,
                style: base.copyWith(
                  fontWeight: FontWeight.w800,
                  color: accentBold.withValues(alpha: 0.92),
                  fontStyle: FontStyle.italic,
                ),
              ),
            );
          } else {
            addGameSpans(q.text);
          }
        }
      }
    }

    if (spans.isEmpty) {
      return [TextSpan(text: line, style: base)];
    }
    return spans;
  }

  static List<_BoldPart> _splitMarkdownBold(String input) {
    final re = RegExp(r'\*\*([^*]+)\*\*');
    final out = <_BoldPart>[];
    var cursor = 0;
    for (final m in re.allMatches(input)) {
      if (m.start > cursor) {
        out.add(_BoldPart(input.substring(cursor, m.start), false));
      }
      out.add(_BoldPart(m.group(1)!, true));
      cursor = m.end;
    }
    if (cursor < input.length) {
      out.add(_BoldPart(input.substring(cursor), false));
    }
    return out.isEmpty ? [_BoldPart(input, false)] : out;
  }

  /// «Термины» в типографских кавычках («…»)
  static List<_QuotePart> _splitQuotedTerms(String input, TextStyle base) {
    final re = RegExp(r'«([^»]+)»');
    final out = <_QuotePart>[];
    var cursor = 0;
    for (final m in re.allMatches(input)) {
      if (m.start > cursor) {
        out.add(_QuotePart(input.substring(cursor, m.start), false));
      }
      out.add(_QuotePart('«${m.group(1)!}»', true));
      cursor = m.end;
    }
    if (cursor < input.length) {
      out.add(_QuotePart(input.substring(cursor), false));
    }
    return out.isEmpty ? [_QuotePart(input, false)] : out;
  }
}

class _BoldPart {
  final String text;
  final bool bold;
  _BoldPart(this.text, this.bold);
}

class _QuotePart {
  final String text;
  final bool quoted;
  _QuotePart(this.text, this.quoted);
}

/// Таблица из markdown-строк (Open5e) с аккуратными границами и выносом заголовка
class _MarkdownTableWidget extends StatelessWidget {
  final List<List<String>> rows;
  final bool isDark;
  final Color accent;
  final Color emphasisColor;
  final TextStyle baseBody;

  const _MarkdownTableWidget({
    required this.rows,
    required this.isDark,
    required this.accent,
    required this.emphasisColor,
    required this.baseBody,
  });

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const SizedBox.shrink();

    final borderCol = AppStyles.steel.withValues(alpha: isDark ? 0.5 : 0.38);
    final headerBg = accent.withValues(alpha: isDark ? 0.22 : 0.12);
    final stripe = AppStyles.text(isDark).withValues(alpha: 0.04);

    TextSpan cellSpan(String cell, TextStyle outer) => TextSpan(
          style: outer,
          children: CharacterCreationTheorySupplementFormatted
              ._emphasisSpansForLine(
            cell.trim(),
            baseBody.copyWith(
              height: outer.height ?? baseBody.height,
              color: outer.color ?? baseBody.color,
            ),
            emphasisColor,
            accent,
          ),
        );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final colCount = rows.first.length;
          final minTotalWidth = colCount * 72.0;
          final scroll = constraints.maxWidth < minTotalWidth;

          final table = Table(
            columnWidths: {
              for (var c = 0; c < colCount; c++) c: const FlexColumnWidth(1),
            },
            border: TableBorder.all(color: borderCol, width: 1),
            children: [
              for (var r = 0; r < rows.length; r++)
                TableRow(
                  decoration: BoxDecoration(
                    color: switch (r) {
                      0 => headerBg,
                      _ when r.isOdd => stripe,
                      _ => Colors.transparent,
                    },
                  ),
                  children: rows[r].map((cell) {
                    final header = r == 0;
                    final outerStyle = baseBody.copyWith(
                      height: 1.35,
                      fontWeight:
                          header ? FontWeight.w900 : FontWeight.w600,
                      color: header
                          ? accent
                          : AppStyles.text(isDark),
                    );
                    return Padding(
                      padding: AppSpacing.symmetricH12V10,
                      child: RichText(
                        textAlign:
                            header ? TextAlign.center : TextAlign.start,
                        text: cellSpan(cell, outerStyle),
                      ),
                    );
                  }).toList(),
                ),
            ],
          );

          return ClipRRect(
            borderRadius: AppRadii.smallRadius,
            child: scroll
                ? SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints:
                          BoxConstraints(minWidth: minTotalWidth),
                      child: table,
                    ),
                  )
                : table,
          );
        },
      ),
    );
  }
}
