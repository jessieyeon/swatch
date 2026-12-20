// 픽셀 아이콘 격자 모양 · 타일 접근성 이름 확인
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swatch_v2/pixel_icon.dart';

void main() {
  test('모든 픽셀 그림은 10×10 격자다', () {
    for (final g in PixelGlyph.values) {
      final rows = pixelGlyphs[g]!;
      expect(rows.length, 10, reason: g.name);
      expect(rows.every((r) => r.length == 10), isTrue, reason: g.name);
      expect(pixelTileColors.containsKey(g), isTrue, reason: g.name);
    }
  });

  testWidgets('타일은 화면 읽기용 이름을 갖는다', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Center(child: PixelTile(PixelGlyph.acorn, semanticLabel: '보관함')),
    ));
    expect(find.bySemanticsLabel('보관함'), findsOneWidget);
  });
}
