import 'playground_service.dart';

/// Moteur pédagogique 100% local et hors ligne.
///
/// Il ne compile ni n'exécute réellement de Rust : il interprète un
/// sous-ensemble volontairement limité du langage, celui des premiers
/// niveaux du parcours :
///
/// - `let`, `let mut`, `const`, shadowing, réaffectations (`=`, `+=`...) ;
/// - entiers, flottants, booléens, chaînes ; conversions avec `as` ;
/// - opérateurs arithmétiques, de comparaison et logiques (`&&`, `||`, `!`) ;
/// - `if` / `else if` / `else` (aussi comme valeur d'un `let`) ;
/// - boucles `for` sur un intervalle, `while`, `loop`, `break`, `continue` ;
/// - `println!` et `print!` avec `{}`, `{:?}`, `{nom}`, `{:.2}`, `{:>5}`...
///
/// Pour du code plus avancé, un message explicite invite à utiliser un
/// vrai compilateur Rust.
class LocalPlaygroundService implements PlaygroundService {
  @override
  String get engineName => 'Simulateur pédagogique local';

  /// Nombre maximal d'étapes (instructions + tours de boucle) par exécution :
  /// le simulateur tourne sur le thread de l'interface, une boucle géante
  /// (`for i in 0..1_000_000_000`) figerait sinon l'application.
  static const maxSteps = 100000;

  /// Taille maximale de la sortie produite, en caractères.
  static const maxOutputChars = 20000;

  int _steps = 0;

  void _tick() {
    if (++_steps > maxSteps) {
      throw const _SimError(
        'error: exécution interrompue après $maxSteps étapes.\n'
        '  = note: le simulateur limite la durée des programmes (boucle trop longue ou infinie ?).',
      );
    }
  }

  @override
  Future<PlaygroundResult> run(String source) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));

    final code = _stripComments(source);

    final braceBalance = _checkBalance(code, '{', '}');
    if (braceBalance != null) {
      return PlaygroundResult(output: braceBalance, isSimulated: true, success: false);
    }
    final parenBalance = _checkBalance(code, '(', ')');
    if (parenBalance != null) {
      return PlaygroundResult(output: parenBalance, isSimulated: true, success: false);
    }

    final mainMatch = RegExp(r'fn\s+main\s*\(\s*\)\s*\{').firstMatch(code);
    if (mainMatch == null) {
      return const PlaygroundResult(
        output: 'error[E0601]: `main` function not found\n'
            "  = note: le simulateur nécessite une fonction `fn main() { ... }`.",
        isSimulated: true,
        success: false,
      );
    }

    final body = _extractBlock(code, mainMatch.end - 1);
    if (body == null) {
      return const PlaygroundResult(
        output: 'error: impossible de délimiter le corps de `main` (accolades non équilibrées).',
        isSimulated: true,
        success: false,
      );
    }

    final buffer = StringBuffer();
    _steps = 0;
    try {
      _runBlock(body.content, _Env(), buffer);
    } on _SimError catch (e) {
      return _failure(buffer, e.message);
    } on _Break {
      return _failure(buffer, 'error[E0268]: `break` outside of a loop');
    } on _Continue {
      return _failure(buffer, 'error[E0268]: `continue` outside of a loop');
    } on _Unsupported catch (e) {
      final partial = buffer.toString();
      final prefix = partial.isEmpty ? '' : '$partial\n';
      return PlaygroundResult(
        output: '$prefix'
            'ℹ️ Simulation limitée : ${e.message}\n'
            'Ce simulateur pédagogique ne couvre qu\'un sous-ensemble de Rust '
            '(variables, calculs, conditions, boucles, println!).\n'
            'Pour une exécution réelle et complète, copiez ce code dans un '
            'compilateur Rust officiel.',
        isSimulated: true,
        success: buffer.isNotEmpty,
      );
    }

    final output = buffer.isEmpty
        ? '(aucune sortie — ce programme ne contient pas de println! exécuté)'
        : buffer.toString().trimRight();

    return PlaygroundResult(output: output, isSimulated: true, success: true);
  }

  PlaygroundResult _failure(StringBuffer buffer, String message) {
    final partial = buffer.toString();
    return PlaygroundResult(
      output: (partial.isEmpty ? '' : '$partial\n') + message,
      isSimulated: true,
      success: false,
    );
  }

  // ───────────────────────── Analyse du texte ─────────────────────────

  /// Retire les commentaires `//` et `/* */` situés hors des chaînes.
  static String _stripComments(String code) {
    final out = StringBuffer();
    var inString = false;
    var i = 0;
    while (i < code.length) {
      final c = code[i];
      if (inString) {
        out.write(c);
        if (c == '\\' && i + 1 < code.length) {
          out.write(code[i + 1]);
          i += 2;
          continue;
        }
        if (c == '"') inString = false;
        i++;
      } else if (code.startsWith('//', i)) {
        while (i < code.length && code[i] != '\n') {
          i++;
        }
      } else if (code.startsWith('/*', i)) {
        final end = code.indexOf('*/', i + 2);
        i = end == -1 ? code.length : end + 2;
        out.write(' ');
      } else {
        if (c == '"') inString = true;
        out.write(c);
        i++;
      }
    }
    return out.toString();
  }

  /// Pour chaque caractère de [code], indique s'il fait partie d'une chaîne
  /// littérale `"..."` (guillemets compris). Les accolades d'un format comme
  /// `println!("{}", x)` ne doivent pas être prises pour des blocs.
  static List<bool> _stringMask(String code) {
    final mask = List<bool>.filled(code.length, false);
    var inString = false;
    for (var i = 0; i < code.length; i++) {
      final c = code[i];
      if (inString) {
        mask[i] = true;
        if (c == '\\') {
          if (i + 1 < code.length) mask[++i] = true;
        } else if (c == '"') {
          inString = false;
        }
      } else if (c == '"') {
        inString = true;
        mask[i] = true;
      }
    }
    return mask;
  }

  /// Contenu du bloc qui s'ouvre à [openBraceIndex], et l'index juste après
  /// son accolade fermante.
  static ({String content, int end})? _extractBlock(String code, int openBraceIndex) {
    final inString = _stringMask(code);
    var depth = 0;
    for (var i = openBraceIndex; i < code.length; i++) {
      if (inString[i]) continue;
      if (code[i] == '{') depth++;
      if (code[i] == '}') {
        depth--;
        if (depth == 0) {
          return (content: code.substring(openBraceIndex + 1, i), end: i + 1);
        }
      }
    }
    return null;
  }

  /// Découpe `en-tête { corps } suite` au premier bloc rencontré.
  static ({String header, String body, String rest})? _takeBlock(String text) {
    final inString = _stringMask(text);
    for (var i = 0; i < text.length; i++) {
      if (!inString[i] && text[i] == '{') {
        final block = _extractBlock(text, i);
        if (block == null) return null;
        return (header: text.substring(0, i).trim(), body: block.content, rest: text.substring(block.end).trim());
      }
    }
    return null;
  }

  String? _checkBalance(String code, String open, String close) {
    final inString = _stringMask(code);
    var depth = 0;
    for (var i = 0; i < code.length; i++) {
      if (inString[i]) continue;
      final rune = code[i];
      if (rune == open) depth++;
      if (rune == close) depth--;
      if (depth < 0) {
        return "error: fermeture `$close` inattendue — vérifiez vos accolades/parenthèses.";
      }
    }
    if (depth != 0) {
      return "error: il manque une fermeture `$close` quelque part dans le code.";
    }
    return null;
  }

  /// Découpe un bloc en instructions en respectant les blocs `{ }` imbriqués
  /// (nécessaire pour ne pas couper une boucle `for` sur son premier `;`).
  /// Un `}` suivi de `else` ne termine pas l'instruction, pas plus qu'un `}`
  /// à l'intérieur d'un `let` (qui se termine par `;`).
  static List<String> _splitStatements(String block) {
    final result = <String>[];
    final inString = _stringMask(block);
    var depth = 0;
    final current = StringBuffer();
    for (var i = 0; i < block.length; i++) {
      final c = block[i];
      current.write(c);
      if (inString[i]) continue;
      if (c == '{') depth++;
      if (c == '}') depth--;
      if (c == ';' && depth == 0) {
        result.add(current.toString());
        current.clear();
      }
      if (c == '}' && depth == 0) {
        final soFar = current.toString().trimLeft();
        final isLet = soFar.startsWith(RegExp(r'(let|const)\s'));
        final followedByElse = RegExp(r'\s*else\b').matchAsPrefix(block, i + 1) != null;
        if (!isLet && !followedByElse) {
          result.add(current.toString());
          current.clear();
        }
      }
    }
    if (current.toString().trim().isNotEmpty) {
      result.add(current.toString());
    }
    return result;
  }

  // ───────────────────────── Exécution ─────────────────────────

  void _runBlock(String block, _Env env, StringBuffer out) {
    for (final raw in _splitStatements(block)) {
      final stmt = raw.trim();
      if (stmt.isEmpty || stmt == ';') continue;
      _tick();
      _runStatement(stmt, env, out);
    }
  }

  /// Exécute un bloc dont la dernière instruction, sans `;`, donne sa valeur.
  Object _evalBlockValue(String block, _Env env, StringBuffer out) {
    final statements = _splitStatements(block).map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    if (statements.isEmpty || statements.last.endsWith(';')) {
      throw _Unsupported('un bloc utilisé comme valeur doit se terminer par une expression sans `;`');
    }
    for (final stmt in statements.take(statements.length - 1)) {
      _tick();
      _runStatement(stmt, env, out);
    }
    return _evalValue(statements.last, env, out);
  }

  /// Évalue une expression, y compris `if ... else ...`, `loop { }` et `{ }`.
  Object _evalValue(String expr, _Env env, StringBuffer out) {
    final text = expr.trim();
    if (RegExp(r'^if\b').hasMatch(text)) {
      final value = _runIf(text, env, out, asValue: true);
      if (value == null) {
        throw const _SimError('error[E0317]: `if` may be missing an `else` clause');
      }
      return value;
    }
    if (RegExp(r'^loop\s*\{').hasMatch(text)) {
      return _runLoop(text, env, out) ?? (throw _Unsupported('`loop` sans `break valeur;`'));
    }
    if (text.startsWith('{')) {
      final block = _takeBlock(text);
      if (block != null && block.rest.isEmpty) return _evalBlockValue(block.body, _Env(env), out);
    }
    return _eval(text, env);
  }

  void _runStatement(String stmt, _Env env, StringBuffer out) {
    final letMatch = RegExp(
      r'^let\s+(mut\s+)?([A-Za-z_][A-Za-z0-9_]*)\s*(?::\s*([A-Za-z0-9_<>&]+))?\s*=\s*(.+);$',
      dotAll: true,
    ).firstMatch(stmt);
    if (letMatch != null) {
      final name = letMatch.group(2)!;
      final value = _evalValue(letMatch.group(4)!, env, out);
      _checkAnnotation(letMatch.group(3), value);
      env.define(name, _Var(value, letMatch.group(1) != null));
      return;
    }

    final constMatch = RegExp(
      r'^const\s+([A-Za-z_][A-Za-z0-9_]*)\s*:\s*([A-Za-z0-9_<>&]+)\s*=\s*(.+);$',
      dotAll: true,
    ).firstMatch(stmt);
    if (constMatch != null) {
      final value = _eval(constMatch.group(3)!, env);
      _checkAnnotation(constMatch.group(2), value);
      env.define(constMatch.group(1)!, _Var(value, false));
      return;
    }

    final breakMatch = RegExp(r'^break\b\s*(.*?);?$', dotAll: true).firstMatch(stmt);
    if (breakMatch != null) {
      final valueText = breakMatch.group(1)!.trim();
      throw _Break(valueText.isEmpty ? null : _eval(valueText, env));
    }
    if (RegExp(r'^continue\s*;?$').hasMatch(stmt)) throw const _Continue();

    if (RegExp(r'^if\b').hasMatch(stmt)) {
      _runIf(_withoutSemicolon(stmt), env, out, asValue: false);
      return;
    }

    if (RegExp(r'^while\b').hasMatch(stmt)) {
      final block = _takeBlock(_withoutSemicolon(stmt).substring(5));
      if (block == null || block.rest.isNotEmpty) throw _Unsupported('boucle `while` mal formée');
      while (_asBool(_eval(block.header, env), 'while')) {
        _tick();
        if (!_runLoopBody(block.body, env, out)) break;
      }
      return;
    }

    if (RegExp(r'^loop\s*\{').hasMatch(stmt)) {
      _runLoop(_withoutSemicolon(stmt), env, out);
      return;
    }

    if (RegExp(r'^for\b').hasMatch(stmt)) {
      _runFor(_withoutSemicolon(stmt), env, out);
      return;
    }

    if (stmt.startsWith('{')) {
      final block = _takeBlock(_withoutSemicolon(stmt));
      if (block == null || block.rest.isNotEmpty) throw _Unsupported('bloc mal formé');
      _runBlock(block.body, _Env(env), out);
      return;
    }

    final printMatch = RegExp(r'^(println|print)!\s*\((.*)\)\s*;?$', dotAll: true).firstMatch(stmt);
    if (printMatch != null) {
      final text = _format(printMatch.group(2) ?? '', env);
      if (printMatch.group(1) == 'println') {
        out.writeln(text);
      } else {
        out.write(text);
      }
      if (out.length > maxOutputChars) {
        throw const _SimError(
          'error: sortie interrompue au-delà de $maxOutputChars caractères.\n'
          '  = note: le simulateur limite la taille de la sortie affichée.',
        );
      }
      return;
    }

    final reassignMatch = RegExp(
      r'^([A-Za-z_][A-Za-z0-9_]*)\s*(\+=|-=|\*=|/=|%=|=)(?!=)\s*(.+);$',
      dotAll: true,
    ).firstMatch(stmt);
    if (reassignMatch != null) {
      final name = reassignMatch.group(1)!;
      final op = reassignMatch.group(2)!;
      final existing = env.lookup(name);
      if (existing == null) {
        throw _SimError('error[E0425]: cannot find value `$name` in this scope');
      }
      if (!existing.mutable) {
        throw _SimError(
          'error[E0384]: cannot assign twice to immutable variable `$name`\n'
          '  = help: consider making this binding mutable: `let mut $name`',
        );
      }
      final rhs = _evalValue(reassignMatch.group(3)!, env, out);
      existing.value = op == '=' ? rhs : _ExprParser.binary(op.substring(0, 1), existing.value, rhs);
      return;
    }

    throw _Unsupported('instruction non reconnue par le simulateur : `$stmt`');
  }

  static String _withoutSemicolon(String stmt) =>
      stmt.endsWith(';') ? stmt.substring(0, stmt.length - 1).trimRight() : stmt;

  /// Exécute une chaîne `if / else if / else`. Avec [asValue], chaque branche
  /// est un bloc-valeur ; renvoie null si aucune branche n'a été prise.
  Object? _runIf(String text, _Env env, StringBuffer out, {required bool asValue}) {
    var rest = text;
    while (true) {
      final ifMatch = RegExp(r'^if\b').firstMatch(rest);
      if (ifMatch == null) throw _Unsupported('condition `if` mal formée');
      final block = _takeBlock(rest.substring(ifMatch.end));
      if (block == null || block.header.isEmpty) throw _Unsupported('condition `if` mal formée');
      if (_asBool(_eval(block.header, env), 'if')) {
        return _runBranch(block.body, env, out, asValue);
      }
      if (block.rest.isEmpty) return null;
      final elseMatch = RegExp(r'^else\b\s*').firstMatch(block.rest);
      if (elseMatch == null) throw _Unsupported('texte inattendu après un bloc `if` : `${block.rest}`');
      rest = block.rest.substring(elseMatch.end);
      if (rest.startsWith('{')) {
        final elseBlock = _takeBlock(rest);
        if (elseBlock == null || elseBlock.rest.isNotEmpty) throw _Unsupported('bloc `else` mal formé');
        return _runBranch(elseBlock.body, env, out, asValue);
      }
    }
  }

  Object? _runBranch(String body, _Env env, StringBuffer out, bool asValue) {
    final scope = _Env(env);
    if (asValue) return _evalBlockValue(body, scope, out);
    _runBlock(body, scope, out);
    return null;
  }

  /// Exécute `loop { ... }` ; renvoie la valeur de `break valeur;`, s'il y en a une.
  Object? _runLoop(String text, _Env env, StringBuffer out) {
    final block = _takeBlock(text.substring(4));
    if (block == null || block.rest.isNotEmpty) throw _Unsupported('boucle `loop` mal formée');
    while (true) {
      _tick();
      try {
        _runBlock(block.body, _Env(env), out);
      } on _Break catch (b) {
        return b.value;
      } on _Continue {
        continue;
      }
    }
  }

  void _runFor(String text, _Env env, StringBuffer out) {
    final block = _takeBlock(text.substring(3));
    if (block == null || block.rest.isNotEmpty) throw _Unsupported('boucle `for` mal formée');
    final header = RegExp(r'^([A-Za-z_][A-Za-z0-9_]*)\s+in\s+(.+?)\.\.(=?)(.+)$', dotAll: true)
        .firstMatch(block.header);
    if (header == null) {
      throw _Unsupported('seules les boucles `for` sur un intervalle (`for i in 0..10`) sont simulées');
    }
    final loopVar = header.group(1)!;
    final start = _asInt(_eval(header.group(2)!, env));
    final inclusive = header.group(3) == '=';
    final end = _asInt(_eval(header.group(4)!, env));
    final last = inclusive ? end : end - 1;
    for (var i = start; i <= last; i++) {
      _tick();
      final scope = _Env(env)..define(loopVar, _Var(i, false));
      if (!_runLoopBody(block.body, scope, out, ownScope: true)) break;
    }
  }

  /// Exécute un tour de boucle ; renvoie false sur `break`.
  bool _runLoopBody(String body, _Env env, StringBuffer out, {bool ownScope = false}) {
    try {
      _runBlock(body, ownScope ? env : _Env(env), out);
    } on _Break catch (b) {
      if (b.value != null) {
        throw const _SimError('error[E0571]: `break` with value from a `while`/`for` loop');
      }
      return false;
    } on _Continue {
      // Tour suivant.
    }
    return true;
  }

  /// Vérifie une annotation numérique (`let x: f64 = 5;` ne compile pas).
  static void _checkAnnotation(String? type, Object value) {
    if (type == null) return;
    if ((type == 'f64' || type == 'f32') && value is int) {
      throw _SimError('error[E0308]: mismatched types\n  expected `$type`, found integer\n'
          '  = help: écrivez un flottant, par exemple `5.0`');
    }
    if (_ExprParser.intTypes.containsKey(type) && value is double) {
      throw _SimError('error[E0308]: mismatched types\n  expected `$type`, found floating-point number');
    }
    if (type == 'bool' && value is! bool) {
      throw const _SimError('error[E0308]: mismatched types\n  expected `bool`');
    }
  }

  // ───────────────────────── Formatage ─────────────────────────

  String _format(String args, _Env env) {
    final parts = _splitArgs(args);
    if (parts.isEmpty) return '';
    final first = parts.first.trim();
    if (!(first.startsWith('"') && first.endsWith('"') && first.length >= 2)) {
      throw const _SimError('error: format argument must be a string literal\n'
          '  = help: you might be missing a string literal to format with: `"{}", `');
    }
    final format = _unescape(first.substring(1, first.length - 1));
    final values = parts.skip(1).map((e) => _eval(e, env)).toList();
    var next = 0;
    final buffer = StringBuffer();
    var i = 0;
    while (i < format.length) {
      final c = format[i];
      if (c == '{' && format.startsWith('{{', i)) {
        buffer.write('{');
        i += 2;
      } else if (c == '}' && format.startsWith('}}', i)) {
        buffer.write('}');
        i += 2;
      } else if (c == '{') {
        final close = format.indexOf('}', i);
        if (close == -1) throw const _SimError("error: invalid format string: expected `'}'` but string was terminated");
        final inner = format.substring(i + 1, close);
        final colon = inner.indexOf(':');
        final argName = (colon == -1 ? inner : inner.substring(0, colon)).trim();
        final spec = colon == -1 ? '' : inner.substring(colon + 1);
        Object value;
        if (argName.isEmpty) {
          if (next >= values.length) {
            throw _SimError('error: ${next + 1} positional argument(s) in format string, but there is ${values.length} argument(s)');
          }
          value = values[next++];
        } else if (RegExp(r'^\d+$').hasMatch(argName)) {
          final index = int.parse(argName);
          if (index >= values.length) throw _SimError('error: invalid reference to positional argument $index');
          value = values[index];
        } else {
          final variable = env.lookup(argName);
          if (variable == null) throw _SimError('error[E0425]: cannot find value `$argName` in this scope');
          value = variable.value;
        }
        buffer.write(_applySpec(value, spec));
        i = close + 1;
      } else {
        buffer.write(c);
        i++;
      }
    }
    if (next < values.length) {
      throw const _SimError('error: argument never used\n  = note: chaque argument de println! doit correspondre à un `{}`');
    }
    return buffer.toString();
  }

  /// Applique une spécification de format : `?`, `.2`, `>8`, `<8`, `^8`, `05`...
  static String _applySpec(Object value, String spec) {
    final match = RegExp(r'^(?:(.)?([<>^]))?(0)?(\d+)?(?:\.(\d+))?(\?)?$').firstMatch(spec);
    if (match == null) throw _Unsupported('format `{:$spec}` non pris en charge');
    final debug = match.group(6) != null;
    final precision = match.group(5) == null ? null : int.parse(match.group(5)!);
    var text = precision != null && value is double
        ? value.toStringAsFixed(precision)
        : (debug ? debugString(value) : displayString(value));
    final width = match.group(4) == null ? 0 : int.parse(match.group(4)!);
    if (text.length >= width) return text;
    final padCount = width - text.length;
    if (match.group(3) != null && value is num && match.group(2) == null) {
      final negative = text.startsWith('-');
      final digits = negative ? text.substring(1) : text;
      return '${negative ? '-' : ''}${'0' * padCount}$digits';
    }
    final fill = match.group(1) ?? ' ';
    final align = match.group(2) ?? (value is num ? '>' : '<');
    switch (align) {
      case '>':
        text = fill * padCount + text;
      case '^':
        final left = padCount ~/ 2;
        text = fill * left + text + fill * (padCount - left);
      default:
        text = text + fill * padCount;
    }
    return text;
  }

  /// Affichage `{}` d'une valeur, comme le trait Display de Rust.
  static String displayString(Object v) {
    if (v is double) {
      if (v.isNaN) return 'NaN';
      if (v.isInfinite) return v > 0 ? 'inf' : '-inf';
      if (v == v.truncateToDouble() && v.abs() < 1e16) return v.toStringAsFixed(0);
      return v.toString();
    }
    return v.toString();
  }

  /// Affichage `{:?}` d'une valeur, comme le trait Debug de Rust.
  static String debugString(Object v) {
    if (v is String) return '"${v.replaceAll(r'\', r'\\').replaceAll('"', r'\"')}"';
    if (v is double && v == v.truncateToDouble() && v.abs() < 1e16) return '${v.toStringAsFixed(0)}.0';
    return displayString(v);
  }

  static String _unescape(String s) {
    final out = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (s[i] == r'\' && i + 1 < s.length) {
        i++;
        switch (s[i]) {
          case 'n':
            out.write('\n');
          case 't':
            out.write('\t');
          case '0':
            out.write('\u0000');
          default:
            out.write(s[i]);
        }
      } else {
        out.write(s[i]);
      }
    }
    return out.toString();
  }

  static List<String> _splitArgs(String input) {
    final result = <String>[];
    final inString = _stringMask(input);
    var depth = 0;
    final current = StringBuffer();
    for (var i = 0; i < input.length; i++) {
      final c = input[i];
      if (!inString[i]) {
        if (c == '(') depth++;
        if (c == ')') depth--;
      }
      if (c == ',' && depth == 0 && !inString[i]) {
        result.add(current.toString());
        current.clear();
      } else {
        current.write(c);
      }
    }
    if (current.toString().trim().isNotEmpty) result.add(current.toString());
    return result;
  }

  Object _eval(String expr, _Env env) => _ExprParser(expr, env.lookup).parseExpression();

  static int _asInt(Object v) {
    if (v is int) return v;
    throw const _SimError('error[E0308]: mismatched types\n  = note: les bornes d\'un intervalle doivent être des entiers');
  }

  static bool _asBool(Object v, String keyword) {
    if (v is bool) return v;
    throw _SimError('error[E0308]: mismatched types\n  expected `bool`, found `${_ExprParser.typeName(v)}`\n'
        '  = note: la condition d\'un `$keyword` doit être un booléen (Rust ne convertit pas 0/1 en bool)');
  }

}

/// Portée de variables, chaînée à la portée englobante.
class _Env {
  _Env([this.parent]);
  final _Env? parent;
  final _vars = <String, _Var>{};

  _Var? lookup(String name) => _vars[name] ?? parent?.lookup(name);
  void define(String name, _Var variable) => _vars[name] = variable;
}

class _Var {
  _Var(this.value, this.mutable);
  Object value;
  final bool mutable;
}

class _SimError implements Exception {
  const _SimError(this.message);
  final String message;
}

class _Unsupported implements Exception {
  _Unsupported(this.message);
  final String message;
}

class _Break implements Exception {
  const _Break(this.value);
  final Object? value;
}

class _Continue implements Exception {
  const _Continue();
}

/// Petit évaluateur d'expressions arithmétiques, logiques et de comparaison.
///
/// Priorités, de la plus faible à la plus forte : `||`, `&&`, comparaisons,
/// `+ -`, `* / %`, `as`, opérateurs unaires `-` et `!`.
class _ExprParser {
  _ExprParser(String input, this.lookup) : _input = input.trim();

  final String _input;
  final _Var? Function(String name) lookup;
  int _pos = 0;

  /// Faux pendant l'analyse d'un opérande court-circuité (`false && ...`) :
  /// on lit l'expression sans l'évaluer, comme Rust.
  bool _evaluating = true;

  /// Types entiers : nombre de bits et signe (0 = taille native, non tronquée).
  static const intTypes = <String, (int, bool)>{
    'i8': (8, true), 'i16': (16, true), 'i32': (32, true), 'i64': (0, true), 'i128': (0, true), 'isize': (0, true),
    'u8': (8, false), 'u16': (16, false), 'u32': (32, false), 'u64': (0, false), 'u128': (0, false), 'usize': (0, false),
  };

  Object parseExpression() {
    if (_input.isEmpty) throw _Unsupported('expression vide');
    final value = _parseOr();
    _skipWhitespace();
    if (_pos != _input.length) {
      throw _Unsupported('expression non prise en charge : `$_input`');
    }
    return value;
  }

  bool _accept(String token) {
    _skipWhitespace();
    if (_input.startsWith(token, _pos)) {
      _pos += token.length;
      return true;
    }
    return false;
  }

  Object _parseOr() {
    var left = _parseAnd();
    while (_accept('||')) {
      final skip = _evaluating && _bool(left, '||');
      final right = _parseSkippingIf(skip, _parseAnd);
      if (_evaluating) left = skip ? true : _bool(right, '||');
    }
    return left;
  }

  Object _parseAnd() {
    var left = _parseComparison();
    while (_accept('&&')) {
      final skip = _evaluating && !_bool(left, '&&');
      final right = _parseSkippingIf(skip, _parseComparison);
      if (_evaluating) left = skip ? false : _bool(right, '&&');
    }
    return left;
  }

  Object _parseSkippingIf(bool skip, Object Function() parse) {
    if (!skip) return parse();
    final saved = _evaluating;
    _evaluating = false;
    try {
      return parse();
    } finally {
      _evaluating = saved;
    }
  }

  Object _parseComparison() {
    final left = _parseAdditive();
    _skipWhitespace();
    for (final op in const ['==', '!=', '<=', '>=', '<', '>']) {
      if (_input.startsWith(op, _pos) && !(op == '<' && _input.startsWith('<<', _pos))) {
        _pos += op.length;
        final right = _parseAdditive();
        if (!_evaluating) return false;
        return _compare(op, left, right);
      }
    }
    return left;
  }

  Object _parseAdditive() {
    var left = _parseMultiplicative();
    _skipWhitespace();
    while (_pos < _input.length &&
        (_input[_pos] == '+' || _input[_pos] == '-') &&
        !_input.startsWith('+=', _pos) &&
        !_input.startsWith('-=', _pos)) {
      final op = _input[_pos];
      _pos++;
      final right = _parseMultiplicative();
      left = _evaluating ? binary(op, left, right) : left;
      _skipWhitespace();
    }
    return left;
  }

  Object _parseMultiplicative() {
    var left = _parseCast();
    _skipWhitespace();
    while (_pos < _input.length && '*/%'.contains(_input[_pos])) {
      final op = _input[_pos];
      _pos++;
      final right = _parseCast();
      left = _evaluating ? binary(op, left, right) : left;
      _skipWhitespace();
    }
    return left;
  }

  Object _parseCast() {
    var value = _parseUnary();
    while (true) {
      final match = RegExp(r'\s*as\s+([A-Za-z0-9_]+)').matchAsPrefix(_input, _pos);
      if (match == null) return value;
      _pos = match.end;
      if (_evaluating) value = _cast(value, match.group(1)!);
    }
  }

  Object _parseUnary() {
    _skipWhitespace();
    if (_pos < _input.length && _input[_pos] == '-') {
      _pos++;
      final value = _parseUnary();
      if (!_evaluating) return value;
      if (value is int) return -value;
      if (value is double) return -value;
      throw _SimError('error[E0600]: cannot apply unary operator `-` to type `${typeName(value)}`');
    }
    if (_pos < _input.length && _input[_pos] == '!' && !_input.startsWith('!=', _pos)) {
      _pos++;
      final value = _parseUnary();
      if (!_evaluating) return value;
      if (value is bool) return !value;
      if (value is int) return ~value;
      throw _SimError('error[E0600]: cannot apply unary operator `!` to type `${typeName(value)}`');
    }
    return _parsePrimary();
  }

  Object _parsePrimary() {
    _skipWhitespace();
    if (_pos >= _input.length) throw _Unsupported('expression incomplète');

    if (_input[_pos] == '(') {
      _pos++;
      final value = _parseOr();
      _skipWhitespace();
      if (_pos >= _input.length || _input[_pos] != ')') {
        throw _Unsupported('parenthèse fermante manquante');
      }
      _pos++;
      return value;
    }

    if (_input[_pos] == '"') {
      final out = StringBuffer();
      var i = _pos + 1;
      while (i < _input.length && _input[i] != '"') {
        if (_input[i] == r'\' && i + 1 < _input.length) {
          out.write(LocalPlaygroundService._unescape(_input.substring(i, i + 2)));
          i += 2;
        } else {
          out.write(_input[i]);
          i++;
        }
      }
      if (i >= _input.length) throw _Unsupported('chaîne non terminée');
      _pos = i + 1;
      return out.toString();
    }

    // Pas d'ancre `^` avec matchAsPrefix : elle désignerait le début de la
    // chaîne entière et ferait échouer tout motif situé après la position 0.
    final floatMatch = RegExp(r'([0-9][0-9_]*\.[0-9][0-9_]*)(_?f(?:32|64))?').matchAsPrefix(_input, _pos);
    if (floatMatch != null) {
      _pos = floatMatch.end;
      return double.parse(floatMatch.group(1)!.replaceAll('_', ''));
    }
    final intMatch = RegExp(r'([0-9][0-9_]*)(_?(?:[iu](?:8|16|32|64|128|size)|f32|f64))?').matchAsPrefix(_input, _pos);
    if (intMatch != null) {
      _pos = intMatch.end;
      final value = int.parse(intMatch.group(1)!.replaceAll('_', ''));
      final suffix = intMatch.group(2) ?? '';
      return suffix.endsWith('f32') || suffix.endsWith('f64') ? value.toDouble() : value;
    }

    final identMatch = RegExp(r'[A-Za-z_][A-Za-z0-9_]*').matchAsPrefix(_input, _pos);
    if (identMatch != null) {
      final name = identMatch.group(0)!;
      _pos = identMatch.end;
      if (name == 'true') return true;
      if (name == 'false') return false;
      _skipWhitespace();
      if (_pos < _input.length && (_input[_pos] == '(' || _input[_pos] == '.' || _input[_pos] == ':' || _input[_pos] == '!')) {
        if (!_input.startsWith('!=', _pos)) {
          throw _Unsupported('appels de fonctions, méthodes et macros non pris en charge (`$name${_input[_pos]}...`)');
        }
      }
      final variable = lookup(name);
      if (variable == null) {
        if (!_evaluating) return 0;
        throw _SimError('error[E0425]: cannot find value `$name` in this scope');
      }
      return variable.value;
    }

    throw _Unsupported('expression non prise en charge près de `${_input.substring(_pos)}`');
  }

  void _skipWhitespace() {
    while (_pos < _input.length && (_input[_pos] == ' ' || _input[_pos] == '\n' || _input[_pos] == '\t' || _input[_pos] == '\r')) {
      _pos++;
    }
  }

  static bool _bool(Object v, String op) {
    if (v is bool) return v;
    throw _SimError('error[E0308]: mismatched types\n  expected `bool`, found `${typeName(v)}`\n'
        '  = note: `$op` ne s\'applique qu\'à des booléens');
  }

  static String typeName(Object v) {
    if (v is int) return '{integer}';
    if (v is double) return '{float}';
    if (v is bool) return 'bool';
    return '&str';
  }

  static Object _cast(Object value, String type) {
    if (value is bool && intTypes.containsKey(type)) return _wrap(value ? 1 : 0, type);
    if (value is! num) {
      throw _SimError('error[E0606]: casting `${typeName(value)}` as `$type` is invalid');
    }
    if (type == 'f64' || type == 'f32') return value.toDouble();
    final info = intTypes[type];
    if (info == null) throw _Unsupported('conversion `as $type` non prise en charge');
    if (value is double) {
      if (value.isNaN) return 0;
      final (bits, signed) = info;
      if (bits == 0) {
        if (!signed && value < 0) return 0;
        return value.isInfinite ? (value > 0 ? 0x7FFFFFFFFFFFFFFF : 0) : value.truncate();
      }
      final min = signed ? -(1 << (bits - 1)) : 0;
      final max = signed ? (1 << (bits - 1)) - 1 : (1 << bits) - 1;
      if (value <= min) return min;
      if (value >= max) return max;
      return value.truncate();
    }
    return _wrap(value as int, type);
  }

  /// Conversion entière avec troncature des bits, comme `as` en Rust.
  static int _wrap(int value, String type) {
    final (bits, signed) = intTypes[type]!;
    if (bits == 0) return value;
    final mask = (1 << bits) - 1;
    var result = value & mask;
    if (signed && result >= (1 << (bits - 1))) result -= 1 << bits;
    return result;
  }

  static bool _compare(String op, Object a, Object b) {
    final sameKind = (a is int && b is int) || (a is double && b is double) || (a is String && b is String) || (a is bool && b is bool);
    if (!sameKind) {
      throw _SimError('error[E0308]: mismatched types\n  expected `${typeName(a)}`, found `${typeName(b)}`\n'
          '  = note: Rust ne compare que des valeurs du même type');
    }
    if (op == '==') return a == b;
    if (op == '!=') return a != b;
    final int order;
    if (a is num) {
      order = a.compareTo(b as num);
    } else if (a is String) {
      order = a.compareTo(b as String);
    } else {
      order = (a as bool) == b ? 0 : (a ? 1 : -1);
    }
    return switch (op) {
      '<' => order < 0,
      '>' => order > 0,
      '<=' => order <= 0,
      _ => order >= 0,
    };
  }

  static Object binary(String op, Object a, Object b) {
    if (a is String || b is String) {
      if (op == '+' && a is String && b is String) return '$a$b';
      throw _SimError('error[E0369]: cannot apply `$op` to `${typeName(a)}` and `${typeName(b)}`');
    }
    if (a is bool || b is bool) {
      throw _SimError('error[E0369]: no implementation for `${typeName(a)} $op ${typeName(b)}`');
    }
    if (a.runtimeType != b.runtimeType) {
      final (verb, link) = switch (op) {
        '+' => ('add', 'to'),
        '-' => ('subtract', 'from'),
        '*' => ('multiply', 'by'),
        '/' => ('divide', 'by'),
        _ => ('calculate the remainder of', 'divided by'),
      };
      final message = op == '+' || op == '-'
          ? 'cannot $verb `${typeName(b)}` $link `${typeName(a)}`'
          : 'cannot $verb `${typeName(a)}` $link `${typeName(b)}`';
      throw _SimError('error[E0277]: $message\n'
          '  = help: Rust ne mélange pas entiers et flottants : convertissez avec `as f64`');
    }
    if (a is int && b is int) {
      switch (op) {
        case '+':
          return a + b;
        case '-':
          return a - b;
        case '*':
          return a * b;
        case '/':
          if (b == 0) throw const _SimError("thread 'main' panicked: attempt to divide by zero");
          return a ~/ b;
        case '%':
          if (b == 0) {
            throw const _SimError("thread 'main' panicked: attempt to calculate the remainder with a divisor of zero");
          }
          return a.remainder(b);
      }
    }
    final x = a as double;
    final y = b as double;
    return switch (op) {
      '+' => x + y,
      '-' => x - y,
      '*' => x * y,
      '/' => x / y,
      _ => x.remainder(y),
    };
  }
}
