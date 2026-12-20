// L-2 내보내기 — 다크패턴 예시 표시 · ✕는 4단계, ○는 한 번
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swatch_v2/main.dart';

import 'fakes.dart';

Future<void> _openExport(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(SwatchApp(
    references: FakeReferenceRepository(seed: sampleReferences),
    boards: FakeBoardRepository(),
    memos: FakeMemoRepository(),
  ));
  await tester.pumpAndSettle();
  await openTab(tester, '보관함');
  await tester.tap(find.widgetWithText(OutlinedButton, '내보내기'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('✕ 다크패턴: 표시가 보이고, 설문에 답해야 다음으로 간다', (tester) async {
    await _openExport(tester);
    expect(find.text('다크패턴 예시'), findsOneWidget);
    expect(find.text('단계 1 / 4'), findsOneWidget);

    await tester.tap(find.text('그래도 내보내기'));
    await tester.pumpAndSettle();
    expect(find.text('단계 2 / 4'), findsOneWidget);
    // 답하기 전에는 '다음'이 막혀 있다
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, '다음')).onPressed, isNull);

    await tester.tap(find.text('잘 안 써요'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();
    expect(find.text('단계 3 / 4'), findsOneWidget);
  });

  testWidgets('○ 정직한 버전: 한 번 누르면 끝', (tester) async {
    await _openExport(tester);
    await tester.tap(find.text('○ 정직한 버전'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('바로 내보내기'));
    await tester.pump();
    expect(find.text('내보내기 파일을 만들었어요 (데모 — 실제 파일 없음)'), findsOneWidget);
  });
}
