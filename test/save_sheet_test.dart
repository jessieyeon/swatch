// S-3 저장 시트 테스트 — 입력 확인(validator)과 POST 저장 뒤 보관함 반영. 가짜 Repository로 서버 없이 돈다.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swatch_v2/main.dart';
import 'package:swatch_v2/screens/save_sheet.dart';
import 'package:swatch_v2/widgets.dart';

import 'fakes.dart';

// 저장 시트가 길어서 저장 버튼이 화면 밖에 있을 수 있다 → 스크롤해서 보이게 한 뒤 누른다
Future<void> _tapSave(WidgetTester tester) async {
  // 저장 시트가 길어졌으니(사진 · AI 제안) 키 큰 폰 크기로 본다
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpAndSettle();
  final button = find.widgetWithText(FilledButton, '저장');
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  group('입력 확인 규칙', () {
    test('제목: 비우면 안내, 적으면 통과', () {
      expect(validateTitle('  '), '제목을 적어 주세요');
      expect(validateTitle('여백 큰 첫 화면'), isNull);
    });

    test('이미지 링크: 비워도 되고, 적으면 http로 시작해야 한다', () {
      expect(validateImageLink(''), isNull);
      expect(validateImageLink('pinterest.com/pin/1'), isNotNull);
      expect(validateImageLink('https://example.com/a.jpg'), isNull);
    });

    test('저장 이유: 비우거나 10자보다 짧으면 막는다', () {
      expect(validateReason(''), contains('왜 저장하는지'));
      expect(validateReason('좋아서'), '10자 이상 적어 주세요 (지금 3자)');
      expect(validateReason('제목 하나만 크게 두고 여백을 비웠다'), isNull);
    });
  });

  testWidgets('빈 채로 저장하면 안내가 보이고 서버에 보내지 않는다', (tester) async {
    final refs = FakeReferenceRepository(seed: sampleReferences);
    await tester.pumpWidget(
        SwatchApp(references: refs, boards: FakeBoardRepository(), memos: FakeMemoRepository()));
    await tester.pumpAndSettle();
    await openTab(tester, '보관함');

    await tester.tap(find.widgetWithText(FloatingActionButton, '저장'));
    await tester.pumpAndSettle();
    await _tapSave(tester);

    expect(find.text('제목을 적어 주세요'), findsOneWidget);
    expect(find.textContaining('왜 저장하는지'), findsOneWidget);
    expect(refs.created, isEmpty);
  });

  testWidgets('제대로 적고 저장하면 POST되고 보관함에 바로 보인다', (tester) async {
    final refs = FakeReferenceRepository(seed: sampleReferences);
    await tester.pumpWidget(
        SwatchApp(references: refs, boards: FakeBoardRepository(), memos: FakeMemoRepository()));
    await tester.pumpAndSettle();
    await openTab(tester, '보관함');
    expect(find.byType(ReferenceCard), findsNWidgets(2));

    await tester.tap(find.widgetWithText(FloatingActionButton, '저장'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, '제목'), '여백 큰 첫 화면');
    await tester.enterText(
        find.widgetWithText(TextFormField, '왜 좋았나요?'), '제목 하나만 크게 두고 여백을 과감히 비운 점');
    await _tapSave(tester);

    expect(refs.created.single.title, '여백 큰 첫 화면');
    expect(refs.created.single.boardId, 'b1'); // 보드를 고르지 않으면 첫 보드
    expect(find.byType(ReferenceCard), findsNWidgets(3));
    expect(find.text('‘여백 큰 첫 화면’을 보관함에 저장했어요'), findsOneWidget);
  });

  testWidgets('사진첩에서 고르면 미리 보기가 보이고 data URL로 저장된다 (M1-1) · AI 제안은 눌러야 반영 (M1-3)',
      (tester) async {
    final refs = FakeReferenceRepository(seed: sampleReferences);
    await tester.pumpWidget(SwatchApp(
      references: refs,
      boards: FakeBoardRepository(),
      memos: FakeMemoRepository(),
      photos: FakePhotoSource(),
    ));
    await tester.pumpAndSettle();
    await openTab(tester, '보관함');
    await tester.tap(find.widgetWithText(FloatingActionButton, '저장'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('사진첩에서 고르기'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('고른 사진'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, '제목'), '산 모양 로고 2');
    await tester.enterText(find.widgetWithText(TextFormField, '왜 좋았나요?'), '로고 글자가 산처럼 이어져 보인다');
    await tester.pumpAndSettle();
    // AI 제안 키워드 '#로고'는 누르기 전엔 반영되지 않는다
    expect(find.text('#로고'), findsOneWidget);
    await tester.tap(find.text('#로고'));
    await _tapSave(tester);

    final saved = refs.created.single;
    expect(saved.imageUrl, startsWith('data:image/png;base64,'));
    expect(saved.source, '사진첩');
    expect(saved.tags, contains('로고'));
  });
}
