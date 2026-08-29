import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';

const _rustKeywords = {
  'fn', 'let', 'mut', 'const', 'struct', 'enum', 'impl', 'trait', 'pub',
  'mod', 'use', 'match', 'if', 'else', 'for', 'while', 'loop', 'in', 'return',
  'break', 'continue', 'self', 'Self', 'async', 'await', 'move', 'ref',
  'static', 'unsafe', 'where', 'as', 'dyn', 'true', 'false', 'None', 'Some',
  'Ok', 'Err',
};

const _rustTypes = {
  'i8', 'i16', 'i32', 'i64', 'i128', 'isize', 'u8', 'u16', 'u32', 'u64',
  'u128', 'usize', 'f32', 'f64', 'bool', 'char', 'str', 'String', 'Vec',
  'HashMap', 'Option', 'Result', 'Box', 'Rc', 'Arc', 'RefCell', 'Cell',
};

/// Bloc de code Rust avec numéros de ligne, coloration syntaxique légère
/// (regex sur mots-clés/types/chaînes/commentaires/nombres) et bouton copier.
class CodeBlock extends StatelessWidget {
  const CodeBlock({
    super.key,
    required this.code,
    this.caption,
    this.highlightedLines = const {},
    this.fontSize = 13.5,
  });

  final String code;
  final String? caption;

  /// Numéros de ligne (1-indexés) à mettre en évidence.
  final Set<int> highlightedLines;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final lines = code.split('\n');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.charcoal : AppColors.steel.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(AppTheme.borderRadius * 0.7),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? AppColors.steel : AppColors.steel.withValues(alpha: 0.1),
            ),
            child: Row(
              children: [
                const Icon(Icons.code_rounded, size: 16, color: AppColors.copper),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    caption ?? 'Rust',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: isDark ? Colors.white70 : AppColors.charcoal,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                _CopyButton(code: code),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < lines.length; i++)
                    Container(
                      color: highlightedLines.contains(i + 1)
                          ? AppColors.copper.withValues(alpha: 0.16)
                          : null,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 28,
                            child: Text(
                              '${i + 1}',
                              textAlign: TextAlign.right,
                              style: AppTypography.codeStyle(
                                fontSize: fontSize,
                                color: isDark ? Colors.white38 : AppColors.steel.withValues(alpha: 0.5),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          _HighlightedLine(
                            line: lines[i],
                            fontSize: fontSize,
                            isDark: isDark,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CopyButton extends StatefulWidget {
  const _CopyButton({required this.code});
  final String code;

  @override
  State<_CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<_CopyButton> {
  bool _copied = false;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () async {
        await Clipboard.setData(ClipboardData(text: widget.code));
        if (!mounted) return;
        setState(() => _copied = true);
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) setState(() => _copied = false);
        });
      },
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            Icon(
              _copied ? Icons.check_rounded : Icons.copy_rounded,
              size: 16,
              color: _copied ? AppColors.success : AppColors.copper,
            ),
            const SizedBox(width: 4),
            Text(
              _copied ? 'Copié' : 'Copier',
              style: TextStyle(
                fontSize: 12,
                color: _copied ? AppColors.success : AppColors.copper,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HighlightedLine extends StatelessWidget {
  const _HighlightedLine({
    required this.line,
    required this.fontSize,
    required this.isDark,
  });

  final String line;
  final double fontSize;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(children: _tokenize(line, fontSize, isDark)),
      style: AppTypography.codeStyle(fontSize: fontSize),
    );
  }

  List<TextSpan> _tokenize(String line, double fontSize, bool isDark) {
    final baseColor = isDark ? Colors.white : AppColors.charcoal;
    final keywordColor = AppColors.copper;
    final typeColor = AppColors.info;
    final stringColor = AppColors.success;
    final commentColor = isDark ? Colors.white38 : Colors.black45;
    final numberColor = AppColors.warning;
    final macroColor = AppColors.ember;

    if (line.trimLeft().startsWith('//')) {
      return [TextSpan(text: line, style: TextStyle(color: commentColor, fontStyle: FontStyle.italic))];
    }

    final tokenRegex = RegExp(
      r'("(?:[^"\\]|\\.)*")|(//.*$)|(\b\d+(\.\d+)?\b)|([A-Za-z_][A-Za-z0-9_]*!)|(\b[A-Za-z_][A-Za-z0-9_]*\b)',
      multiLine: true,
    );

    final spans = <TextSpan>[];
    var lastEnd = 0;
    for (final match in tokenRegex.allMatches(line)) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: line.substring(lastEnd, match.start), style: TextStyle(color: baseColor)));
      }
      final text = match.group(0)!;
      if (match.group(1) != null) {
        spans.add(TextSpan(text: text, style: TextStyle(color: stringColor)));
      } else if (match.group(2) != null) {
        spans.add(TextSpan(text: text, style: TextStyle(color: commentColor, fontStyle: FontStyle.italic)));
      } else if (match.group(3) != null) {
        spans.add(TextSpan(text: text, style: TextStyle(color: numberColor)));
      } else if (match.group(5) != null) {
        spans.add(TextSpan(text: text, style: TextStyle(color: macroColor, fontWeight: FontWeight.w600)));
      } else if (match.group(6) != null) {
        final word = match.group(6)!;
        if (_rustKeywords.contains(word)) {
          spans.add(TextSpan(text: word, style: TextStyle(color: keywordColor, fontWeight: FontWeight.w600)));
        } else if (_rustTypes.contains(word)) {
          spans.add(TextSpan(text: word, style: TextStyle(color: typeColor)));
        } else {
          spans.add(TextSpan(text: word, style: TextStyle(color: baseColor)));
        }
      }
      lastEnd = match.end;
    }
    if (lastEnd < line.length) {
      spans.add(TextSpan(text: line.substring(lastEnd), style: TextStyle(color: baseColor)));
    }
    return spans;
  }
}
