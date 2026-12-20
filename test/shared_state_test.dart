// Provider 공유 상태 테스트 — S-1 보관함에서 바꾸면 S-4 보드 목록 · S-5 보드 상세에 바로 반영되는지.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swatch_v2/main.dart';
import 'package:swatch_v2/models.dart';
import 'package:swatch_v2/screens/board_detail_screen.dart';
import 'package:swatch_v2/widgets.dart';

import 'fakes.dart';

void main() {
  testWidgets('S-1에서 길게 눌러 다른 보드로 옮기면 S-4 개수와 S-5 상세가 바로 바뀐다 (PATCH)', (tester) async {
    final refs = FakeReferenceRepository(seed: sampleReferences);
    final boards = FakeBoardRepository(boards: const [
      Board(id: 'b1', name: '포트폴리오', description: '', coverUrl: ''),
      Board(id: 'b2', name: '로고 모음', description: '', coverUrl: ''),
    ]);
    await tester.pumpWidget(SwatchApp(references: refs, boards: boards, memos: FakeMemoRepository()));
    await tester.pumpAndSettle();
    await openTab(tester, '보관함');

    // S1-4 길게 눌러 선택 → S1-5 보드로 옮기기 → S1-9 '로고 모음'
    await tester.longPress(find.byType(ReferenceCard).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('보드로 옮기기'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, '로고 모음'));
    await tester.pumpAndSettle();

    expect(refs.references.where((r) => r.boardId == 'b2').length, 1); // 서버(가짜)에 PATCH됨
    expect(find.text('1개를 ‘로고 모음’ 보드로 옮겼어요'), findsOneWidget);

    // 보드 탭으로 — 다시 불러오지 않아도 개수가 1 · 1
    await openTab(tester, '보드');
    expect(find.text('1개'), findsNWidgets(2));

    // S-5 보드 상세 '로고 모음'에 옮긴 카드 1장 (아래쪽을 가리는 SnackBar가 사라진 뒤 누른다)
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('로고 모음'));
    await tester.pumpAndSettle();
    expect(find.byType(TicketCard), findsOneWidget); // B-2 갤러리에 1장
    expect(find.text('1 / 1'), findsOneWidget);
    expect(refs.calls, 1); // 처음 한 번만 GET — 나머지는 ViewModel 상태로 반영
  });

  testWidgets('S-4에서 새 보드를 만들면 POST되고 목록에 바로 보인다', (tester) async {
    final boards = FakeBoardRepository();
    await tester.pumpWidget(
        SwatchApp(
        references: FakeReferenceRepository(seed: sampleReferences),
        boards: boards,
        memos: FakeMemoRepository()));
    await tester.pumpAndSettle();

    await openTab(tester, '보드');
    await tester.tap(find.widgetWithText(OutlinedButton, '새 보드'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, '보드 이름'), '졸업 작품');
    await tester.tap(find.text('만들기'));
    await tester.pumpAndSettle();

    expect(boards.boards.last.name, '졸업 작품');
    expect(find.text('졸업 작품'), findsOneWidget);
  });

  testWidgets('B1-4 보드 편집: 이름을 바꾸면 PATCH, 삭제하면 DELETE', (tester) async {
    final boards = FakeBoardRepository();
    await tester.pumpWidget(SwatchApp(
        references: FakeReferenceRepository(seed: sampleReferences),
        boards: boards,
        memos: FakeMemoRepository()));
    await tester.pumpAndSettle();
    await openTab(tester, '보드');

    await tester.tap(find.text('편집'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('포트폴리오 이름 바꾸기'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, '보드 이름'), '졸업 포트폴리오');
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();
    expect(boards.boards.first.name, '졸업 포트폴리오');
    expect(find.text('졸업 포트폴리오'), findsOneWidget);

    final before = boards.boards.length;
    await tester.tap(find.byTooltip('졸업 포트폴리오 삭제'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('보드 삭제'));
    await tester.pumpAndSettle();
    expect(boards.boards.length, before - 1);
    expect(find.text('졸업 포트폴리오'), findsNothing);
  });
}
