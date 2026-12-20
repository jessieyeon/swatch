// 픽셀 아이콘 · 타일 (디자인 가이드 0-1, 피그마 1번 아이콘)
// 10×10 격자를 CustomPainter로 칸마다 칠한다 — 아이콘 패키지 없이 같은 모양을 모든 화면에서 쓴다.
import 'package:flutter/material.dart';

import 'theme.dart';

/// 스와치에서 쓰는 픽셀 그림 이름
enum PixelGlyph { find, acorn, memo, board, pin, share, spark, heart }

/// 10×10 격자. '#' = 칠하는 칸
const Map<PixelGlyph, List<String>> pixelGlyphs = {
  PixelGlyph.find: ['..####....', '.##..##...', '##....##..', '#......#..', '#......#..', '##....##..', '.##..##...', '..######..', '......###.', '.......###'],
  PixelGlyph.acorn: ['....##....', '..######..', '.########.', '##########', '..........', '..######..', '..######..', '..######..', '...####...', '....##....'],
  PixelGlyph.memo: ['.#######..', '.#.....##.', '.#......#.', '.#.####.#.', '.#......#.', '.#.####.#.', '.#......#.', '.#.###..#.', '.#......#.', '.########.'],
  PixelGlyph.board: ['..........', '####..####', '####..####', '####..####', '..........', '..........', '####..####', '####..####', '####..####', '..........'],
  PixelGlyph.pin: ['...####...', '...####...', '..######..', '..######..', '.########.', '##########', '....##....', '....##....', '....##....', '....#.....'],
  PixelGlyph.share: ['..########', '..########', '......####', '.....#####', '....######', '...####.##', '..####..##', '.####...##', '####......', '###.......'],
  PixelGlyph.spark: ['....##....', '....##....', '...####...', '..######..', '##########', '##########', '..######..', '...####...', '....##....', '....##....'],
  PixelGlyph.heart: ['..........', '.###..###.', '##########', '##########', '##########', '.########.', '..######..', '...####...', '....##....', '..........'],
};

/// 타일 색 짝(바탕, 그림) — 찾기=라임 · 저장=주황 · 메모=분홍 · 보드=하늘+보라 · 핀=초록+빨강
const Map<PixelGlyph, (Color, Color)> pixelTileColors = {
  PixelGlyph.find: (SwatchColors.lime, SwatchColors.ink),
  PixelGlyph.acorn: (SwatchColors.orange, Colors.white),
  PixelGlyph.memo: (SwatchColors.pink, SwatchColors.berry),
  PixelGlyph.board: (SwatchColors.sky, SwatchColors.violet),
  PixelGlyph.pin: (SwatchColors.green, SwatchColors.red),
  PixelGlyph.share: (SwatchColors.orange, Colors.white),
  PixelGlyph.spark: (SwatchColors.lime, SwatchColors.ink),
  PixelGlyph.heart: (SwatchColors.pink, SwatchColors.berry),
};

/// 픽셀 그림 하나 (바탕 없음)
class PixelIcon extends StatelessWidget {
  const PixelIcon(this.glyph, {super.key, this.size = 24, this.color = SwatchColors.ink});

  final PixelGlyph glyph;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _PixelPainter(pixelGlyphs[glyph]!, color)),
    );
  }
}

/// 색 타일 위 픽셀 그림 — 탭 막대(A-1) · 브랜드 타일(H1-1) · 보드 카드에 쓴다.
class PixelTile extends StatelessWidget {
  const PixelTile(this.glyph, {super.key, this.size = 42, this.semanticLabel});

  final PixelGlyph glyph;
  final double size;

  /// 화면 읽기 프로그램이 읽을 이름. 글자 없이 아이콘만 있는 버튼에 꼭 넣는다.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = pixelTileColors[glyph]!;
    final tile = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(size * 0.24)),
      child: PixelIcon(glyph, size: size * 0.6, color: fg),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: tile);
    return Semantics(label: semanticLabel, child: ExcludeSemantics(child: tile));
  }
}

class _PixelPainter extends CustomPainter {
  _PixelPainter(this.rows, this.color);

  final List<String> rows;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / 10;
    final paint = Paint()
      ..color = color
      ..isAntiAlias = false; // 픽셀 가장자리를 또렷하게
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < rows[y].length; x++) {
        if (rows[y][x] == '#') {
          // 칸 사이에 실금이 생기지 않게 살짝 겹쳐 칠한다
          canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell + 0.5, cell + 0.5), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_PixelPainter old) => old.rows != rows || old.color != color;
}
