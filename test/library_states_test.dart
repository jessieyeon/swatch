// S-1 보관함 4상태 테스트 (S1-6) — 가짜 Repository를 넣어 서버 없이 돈다.
// 로딩 · 오류 · 빈 · 데이터가 각각 화면에 보이는지 확인한다 (P01 · P09).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swatch_v2/main.dart';
import 'package:swatch_v2/widgets.dart';

import 'fakes.dart';

Widget _app(FakeReferenceRepository references) =>
    SwatchApp(references: references, boards: FakeBoardRepository(), memos: FakeMemoRepository());

void main() {
  testWidgets('① 로딩: 응답을 기다리는 동안 진행 표시와 안내 문장', (tester) async {
    await tester.pumpWidget(_app(FakeReferenceRepository(hang: true)));
    await openTab(tester, '보관함', settle: false);
    await tester.pump(); // 끝나지 않는 응답이라 pumpAndSettle 대신 한 번만 그린다

    expect(find.text('보관함을 불러오는 중…'), findsOneWidget);
    expect(find.byType(ReferenceCard), findsNothing);
  });

  testWidgets('② 오류: 실패하면 안내와 다시 시도, 누르면 다시 불러온다', (tester) async {
    final repo = FakeReferenceRepository(seed: sampleReferences, fail: true);
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();
    await openTab(tester, '보관함');

    expect(find.text('불러오지 못했어요'), findsOneWidget);
    expect(find.text('다시 시도'), findsOneWidget);

    // 서버가 살아났다고 치고 다시 시도 → 데이터가 보인다
    repo.fail = false;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();

    expect(repo.calls, 2);
    expect(find.byType(ReferenceCard), findsNWidgets(2));
  });

  testWidgets('③ 빈 상태: 0개면 안내와 첫 저장 버튼', (tester) async {
    await tester.pumpWidget(_app(FakeReferenceRepository()));
    await tester.pumpAndSettle();
    await openTab(tester, '보관함');

    expect(find.text('아직 모은 레퍼런스가 없어요'), findsOneWidget);
    expect(find.text('첫 레퍼런스 저장'), findsOneWidget);
  });

  testWidgets('④ 데이터: 받은 레퍼런스 수만큼 카드, 태그를 고르면 그 태그만', (tester) async {
    await tester.pumpWidget(_app(FakeReferenceRepository(seed: sampleReferences)));
    await tester.pumpAndSettle();
    await openTab(tester, '보관함');

    expect(find.byType(ReferenceCard), findsNWidgets(2));

    // S1-2 태그 칩 '로고' → 로고 태그가 붙은 1개만
    await tester.tap(find.widgetWithText(FilterChip, '로고'));
    await tester.pumpAndSettle();
    expect(find.byType(ReferenceCard), findsOneWidget);
  });

  testWidgets('L1-6 선택 버튼: 눌러서 카드 2개를 고르면 정리 액션바', (tester) async {
    await tester.pumpWidget(_app(FakeReferenceRepository(seed: sampleReferences)));
    await tester.pumpAndSettle();
    await openTab(tester, '보관함');

    await tester.tap(find.widgetWithText(OutlinedButton, '선택'));
    await tester.pumpAndSettle();
    expect(find.text('0개 선택'), findsOneWidget);

    await tester.tap(find.byType(ReferenceCard).first);
    await tester.tap(find.byType(ReferenceCard).last);
    await tester.pumpAndSettle();
    expect(find.text('2개 선택'), findsOneWidget);
    expect(find.text('보드로 옮기기'), findsOneWidget);

    await tester.tap(find.byTooltip('선택 취소'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(OutlinedButton, '선택'), findsOneWidget);
  });

  testWidgets('S1-10 여러 개 삭제: 확인하면 DELETE 후 카드가 사라진다', (tester) async {
    final repo = FakeReferenceRepository(seed: sampleReferences);
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();
    await openTab(tester, '보관함');

    await tester.tap(find.widgetWithText(OutlinedButton, '선택'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ReferenceCard).first);
    await tester.tap(find.byType(ReferenceCard).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('삭제'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('지우기'));
    await tester.pumpAndSettle();

    expect(repo.deleted, hasLength(2));
    expect(find.byType(ReferenceCard), findsNothing);
    expect(find.text('2개를 지웠어요'), findsOneWidget);
  });
}
