// B-2 보드 갤러리 — 넘기기 · 뒤집기 · Reduce Motion
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:swatch_v2/screens/board_detail_screen.dart';
import 'package:swatch_v2/viewmodels/reference_view_model.dart';

import 'fakes.dart';

Future<void> _open(WidgetTester tester, {bool reduceMotion = false}) async {
  final vm = ReferenceViewModel(FakeReferenceRepository(seed: sampleReferences));
  await vm.load();
  await tester.pumpWidget(ChangeNotifierProvider.value(
    value: vm,
    child: MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(size: const Size(390, 844), disableAnimations: reduceMotion),
        child: BoardDetailScreen(board: sampleBoards.first),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('다음을 누르면 두 번째 카드, 뒤집으면 뒷면에 태그', (tester) async {
    await _open(tester);
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('정렬이 좋은 랜딩'), findsOneWidget); // 알약 제목

    await tester.tap(find.byTooltip('다음'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);

    await tester.tap(find.text('뒤집기'));
    await tester.pumpAndSettle();
    expect(find.text('#로고'), findsOneWidget); // 뒷면 태그
    expect(find.text('앞면'), findsOneWidget);
  });

  testWidgets('Reduce Motion이면 뒤집기가 한 프레임에 끝난다', (tester) async {
    await _open(tester, reduceMotion: true);
    await tester.tap(find.text('뒤집기'));
    await tester.pump(); // 애니메이션 없이 바로
    await tester.pump();
    expect(find.text('#레이아웃'), findsOneWidget);
  });
}
