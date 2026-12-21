import 'playground_service.dart';

/// Moteur pédagogique 100% local et hors ligne.
///
/// Il ne compile ni n'exécute réellement de Rust : il reconnaît un
/// sous-ensemble volontairement limité (variables, arithmétique simple,
/// `println!`, boucles `for` sur intervalle) pour donner un retour
/// instructif immédiat, tout en l'indiquant clairement à l'utilisateur.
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
  Future<PlaygroundResult> run(String code) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));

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

    final body = _extractMainBody(code, mainMatch.end - 1);
    if (body == null) {
      return const PlaygroundResult(
        output: 'error: impossible de délimiter le corps de `main` (accolades non équilibrées).',
        isSimulated: true,
        success: false,
      );
    }

    final buffer = StringBuffer();
    final variables = <String, _Var>{};
    _steps = 0;
    try {
      _runBlock(body, variables, buffer);
    } on _SimError catch (e) {
      final partial = buffer.toString();
      return PlaygroundResult(
        output: (partial.isEmpty ? '' : '$partial\n') + e.message,
        isSimulated: true,
        success: false,
      );
    } on _Unsupported catch (e) {
      final partial = buffer.toString();
      final prefix = partial.isEmpty ? '' : '$partial\n';
      return PlaygroundResult(
        output: '$prefix'
            'ℹ️ Simulation limitée : ${e.message}\n'
            'Ce simulateur pédagogique ne couvre qu\'un sous-ensemble de Rust '
            '(variables, arithmétique, println!, boucles for simples).\n'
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

  String? _extractMainBody(String code, int openBraceIndex) {
    final inString = _stringMask(code);
    var depth = 0;
    for (var i = openBraceIndex; i < code.length; i++) {
      if (inString[i]) continue;
      if (code[i] == '{') depth++;
      if (code[i] == '}') {
        depth--;
        if (depth == 0) {
          return code.substring(openBraceIndex + 1, i);
        }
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

  void _runBlock(String block, Map<String, _Var> vars, StringBuffer out) {
    final statements = _splitStatements(block);
    for (final raw in statements) {
      final stmt = raw.trim();
      if (stmt.isEmpty) continue;
      if (stmt.startsWith('//')) continue;
      _tick();
      _runStatement(stmt, vars, out);
    }
  }

  /// Découpe un bloc en instructions en respectant les blocs `{ }` imbriqués
  /// (nécessaire pour ne pas couper une boucle `for` sur son premier `;`).
  List<String> _splitStatements(String block) {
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
        result.add(current.toString());
        current.clear();
      }
    }
    if (current.toString().trim().isNotEmpty) {
      result.add(current.toString());
    }
    return result;
  }

  void _runStatement(String stmt, Map<String, _Var> vars, StringBuffer out) {
    final letMatch = RegExp(
      r'^let\s+(mut\s+)?([A-Za-z_][A-Za-z0-9_]*)\s*(?::\s*[A-Za-z0-9_<>&]+)?\s*=\s*(.+);$',
      dotAll: true,
    ).firstMatch(stmt);
    if (letMatch != null) {
      final isMut = letMatch.group(1) != null;
      final name = letMatch.group(2)!;
      final value = _eval(letMatch.group(3)!.trim(), vars);
      vars[name] = _Var(value, isMut);
      return;
    }

    final reassignMatch = RegExp(
      r'^([A-Za-z_][A-Za-z0-9_]*)\s*(\+=|-=|\*=|/=|=)\s*(.+);$',
      dotAll: true,
    ).firstMatch(stmt);
    if (reassignMatch != null && !stmt.startsWith('println')) {
      final name = reassignMatch.group(1)!;
      final op = reassignMatch.group(2)!;
      final existing = vars[name];
      if (existing == null) {
        throw _SimError('error[E0425]: cannot find value `$name` in this scope');
      }
      if (!existing.mutable) {
        throw _SimError(
          'error[E0384]: cannot assign twice to immutable variable `$name`\n'
          '  = help: consider making this binding mutable: `let mut $name`',
        );
      }
      final rhs = _eval(reassignMatch.group(3)!.trim(), vars);
      final newValue = op == '='
          ? rhs
          : _applyOp(op.substring(0, 1), existing.value, rhs);
      vars[name] = _Var(newValue, true);
      return;
    }

    final printMatch =
        RegExp(r'^println!\s*\((.*)\)\s*;?$', dotAll: true).firstMatch(stmt);
    if (printMatch != null) {
      out.writeln(_evalPrintln(printMatch.group(1) ?? '', vars));
      if (out.length > maxOutputChars) {
        throw const _SimError(
          'error: sortie interrompue au-delà de $maxOutputChars caractères.\n'
          '  = note: le simulateur limite la taille de la sortie affichée.',
        );
      }
      return;
    }

    final forMatch = RegExp(
      r'^for\s+([A-Za-z_][A-Za-z0-9_]*)\s+in\s+(.+?)\.\.(=?)(.+?)\s*\{(.*)\}$',
      dotAll: true,
    ).firstMatch(stmt);
    if (forMatch != null) {
      final loopVar = forMatch.group(1)!;
      final start = _asInt(_eval(forMatch.group(2)!.trim(), vars));
      final inclusive = forMatch.group(3) == '=';
      final end = _asInt(_eval(forMatch.group(4)!.trim(), vars));
      final loopBody = forMatch.group(5)!;
      final last = inclusive ? end : end - 1;
      for (var i = start; i <= last; i++) {
        _tick();
        vars[loopVar] = _Var(i, false);
        _runBlock(loopBody, vars, out);
      }
      vars.remove(loopVar);
      return;
    }

    if (stmt.trim().isEmpty || stmt.trim() == '}') return;

    throw _Unsupported('instruction non reconnue par le simulateur : `$stmt`');
  }

  String _evalPrintln(String args, Map<String, _Var> vars) {
    final parts = _splitArgs(args);
    if (parts.isEmpty) return '';
    var format = parts.first.trim();
    if (format.startsWith('"') && format.endsWith('"')) {
      format = format.substring(1, format.length - 1);
    } else {
      return _stringify(_eval(format, vars));
    }
    final values = parts.skip(1).map((e) => _eval(e.trim(), vars)).toList();
    var index = 0;
    final buffer = StringBuffer();
    var i = 0;
    while (i < format.length) {
      if (format[i] == '{' && i + 1 < format.length && format[i + 1] == '}') {
        buffer.write(index < values.length ? _stringify(values[index]) : '{}');
        index++;
        i += 2;
      } else if (format.startsWith('{:?}', i)) {
        buffer.write(index < values.length ? _stringify(values[index]) : '{:?}');
        index++;
        i += 4;
      } else if (format[i] == r'\' && i + 1 < format.length && format[i + 1] == 'n') {
        buffer.write('\n');
        i += 2;
      } else {
        buffer.write(format[i]);
        i++;
      }
    }
    return buffer.toString();
  }

  List<String> _splitArgs(String input) {
    final result = <String>[];
    var depth = 0;
    var inString = false;
    final current = StringBuffer();
    for (var i = 0; i < input.length; i++) {
      final c = input[i];
      if (c == '"') inString = !inString;
      if (!inString) {
        if (c == '(') depth++;
        if (c == ')') depth--;
      }
      if (c == ',' && depth == 0 && !inString) {
        result.add(current.toString());
        current.clear();
      } else {
        current.write(c);
      }
    }
    if (current.toString().trim().isNotEmpty) result.add(current.toString());
    return result;
  }

  Object _eval(String expr, Map<String, _Var> vars) {
    return _ExprParser(expr, vars).parseExpression();
  }

  int _asInt(Object v) {
    if (v is int) return v;
    if (v is double) return v.toInt();
    throw _Unsupported('valeur non entière utilisée dans un intervalle');
  }

  Object _applyOp(String op, Object a, Object b) {
    return _ExprParser('', const {}).applyBinary(op, a, b);
  }

  String _stringify(Object v) {
    if (v is bool) return v.toString();
    if (v is double) {
      return v == v.roundToDouble() ? v.toStringAsFixed(1) : v.toString();
    }
    return v.toString();
  }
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

/// Petit évaluateur d'expressions arithmétiques/booléennes/chaînes,
/// suffisant pour les exemples pédagogiques du Playground.
class _ExprParser {
  _ExprParser(String input, this.vars) : _input = input.trim();

  final String _input;
  final Map<String, _Var> vars;
  int _pos = 0;

  Object parseExpression() {
    if (_input.isEmpty) throw _Unsupported('expression vide');
    final value = _parseAdditive();
    _skipWhitespace();
    if (_pos != _input.length) {
      throw _Unsupported('expression non prise en charge : `$_input`');
    }
    return value;
  }

  Object _parseAdditive() {
    var left = _parseMultiplicative();
    _skipWhitespace();
    while (_pos < _input.length &&
        (_input[_pos] == '+' || _input[_pos] == '-')) {
      final op = _input[_pos];
      _pos++;
      final right = _parseMultiplicative();
      left = applyBinary(op, left, right);
      _skipWhitespace();
    }
    return left;
  }

  Object _parseMultiplicative() {
    var left = _parseUnary();
    _skipWhitespace();
    while (_pos < _input.length &&
        (_input[_pos] == '*' || _input[_pos] == '/' || _input[_pos] == '%')) {
      final op = _input[_pos];
      _pos++;
      final right = _parseUnary();
      left = applyBinary(op, left, right);
      _skipWhitespace();
    }
    return left;
  }

  Object _parseUnary() {
    _skipWhitespace();
    if (_pos < _input.length && _input[_pos] == '-') {
      _pos++;
      final value = _parseUnary();
      if (value is int) return -value;
      if (value is double) return -value;
      throw _Unsupported('opérateur unaire `-` invalide');
    }
    return _parsePrimary();
  }

  Object _parsePrimary() {
    _skipWhitespace();
    if (_pos >= _input.length) throw _Unsupported('expression incomplète');

    if (_input[_pos] == '(') {
      _pos++;
      final value = _parseAdditive();
      _skipWhitespace();
      if (_pos >= _input.length || _input[_pos] != ')') {
        throw _Unsupported('parenthèse fermante manquante');
      }
      _pos++;
      return value;
    }

    if (_input[_pos] == '"') {
      final end = _input.indexOf('"', _pos + 1);
      if (end == -1) throw _Unsupported('chaîne non terminée');
      final str = _input.substring(_pos + 1, end);
      _pos = end + 1;
      return str;
    }

    // Pas d'ancre `^` avec matchAsPrefix : elle désignerait le début de la
    // chaîne entière et ferait échouer tout motif situé après la position 0.
    final numMatch =
        RegExp(r'[0-9]+\.[0-9]+').matchAsPrefix(_input, _pos);
    if (numMatch != null) {
      _pos = numMatch.end;
      return double.parse(numMatch.group(0)!);
    }
    final intMatch = RegExp(r'[0-9]+').matchAsPrefix(_input, _pos);
    if (intMatch != null) {
      _pos = intMatch.end;
      return int.parse(intMatch.group(0)!);
    }

    if (_input.startsWith('true', _pos) &&
        !_isIdentChar(_charAt(_pos + 4))) {
      _pos += 4;
      return true;
    }
    if (_input.startsWith('false', _pos) &&
        !_isIdentChar(_charAt(_pos + 5))) {
      _pos += 5;
      return false;
    }

    final identMatch =
        RegExp(r'[A-Za-z_][A-Za-z0-9_]*').matchAsPrefix(_input, _pos);
    if (identMatch != null) {
      final name = identMatch.group(0)!;
      _pos = identMatch.end;
      final variable = vars[name];
      if (variable == null) {
        throw _SimError('error[E0425]: cannot find value `$name` in this scope');
      }
      return variable.value;
    }

    throw _Unsupported('expression non prise en charge près de `${_input.substring(_pos)}`');
  }

  String? _charAt(int i) => i < _input.length ? _input[i] : null;
  bool _isIdentChar(String? c) =>
      c != null && RegExp(r'[A-Za-z0-9_]').hasMatch(c);

  void _skipWhitespace() {
    while (_pos < _input.length && _input[_pos] == ' ') {
      _pos++;
    }
  }

  Object applyBinary(String op, Object a, Object b) {
    if (a is String || b is String) {
      if (op == '+') return '${a.toString()}${b.toString()}';
      throw _Unsupported('opérateur `$op` invalide sur des chaînes');
    }
    final an = a as num;
    final bn = b as num;
    final bothInt = a is int && b is int;
    switch (op) {
      case '+':
        return bothInt ? an + bn as int : an + bn;
      case '-':
        return bothInt ? an - bn as int : an - bn;
      case '*':
        return bothInt ? an * bn as int : an * bn;
      case '/':
        if (bn == 0) {
          throw _SimError('thread \'main\' panicked at: attempt to divide by zero');
        }
        return bothInt ? (an ~/ bn) : an / bn;
      case '%':
        return bothInt ? an % bn as int : an % bn;
      default:
        throw _Unsupported('opérateur `$op` non pris en charge');
    }
  }
}
