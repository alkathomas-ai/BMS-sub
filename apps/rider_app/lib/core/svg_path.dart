import 'dart:ui';

/// Minimal SVG path parser (M/L/H/V/C/Z, absolute and relative, implicit
/// repeats) for the map geometry and filled glyphs. Arcs are not supported —
/// stroke icons with arcs go through `BmsIcon`.
abstract final class SvgPathParser {
  static final Map<String, Path> _cache = {};
  static final RegExp _token = RegExp(r'[MmLlHhVvCcZz]|-?(?:\d+\.?\d*|\.\d+)(?:e-?\d+)?');

  static Path parse(String d) => _cache.putIfAbsent(d, () => _parse(d));

  static Path _parse(String d) {
    final path = Path();
    final tokens = _token.allMatches(d).map((m) => m.group(0)!).toList();
    var i = 0;
    var cmd = 'M';
    var x = 0.0;
    var y = 0.0;
    var sx = 0.0;
    var sy = 0.0;
    bool isCmd(String s) => RegExp('[A-Za-z]').hasMatch(s);
    double n() => double.parse(tokens[i++]);
    while (i < tokens.length) {
      if (isCmd(tokens[i])) cmd = tokens[i++];
      final rel = cmd.toLowerCase() == cmd;
      switch (cmd.toUpperCase()) {
        case 'M':
          final nx = n() + (rel ? x : 0);
          final ny = n() + (rel ? y : 0);
          path.moveTo(nx, ny);
          x = sx = nx;
          y = sy = ny;
          cmd = rel ? 'l' : 'L';
        case 'L':
          x = n() + (rel ? x : 0);
          y = n() + (rel ? y : 0);
          path.lineTo(x, y);
        case 'H':
          x = n() + (rel ? x : 0);
          path.lineTo(x, y);
        case 'V':
          y = n() + (rel ? y : 0);
          path.lineTo(x, y);
        case 'C':
          final ox = rel ? x : 0.0;
          final oy = rel ? y : 0.0;
          final c = [n() + ox, n() + oy, n() + ox, n() + oy, n() + ox, n() + oy];
          path.cubicTo(c[0], c[1], c[2], c[3], c[4], c[5]);
          x = c[4];
          y = c[5];
        case 'Z':
          path.close();
          x = sx;
          y = sy;
          cmd = 'L';
          if (i < tokens.length && !isCmd(tokens[i])) i++;
        default:
          i++;
      }
    }
    return path;
  }
}
