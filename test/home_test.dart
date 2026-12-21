// H-1 홈 테스트 — 결정 AI 규칙 · 모드 칩 · 메모 저장(POST)이 보관함 상태에 들어가는지
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swatch_v2/main.dart';
import 'package:swatch_v2/data/ai_repository.dart';
import 'package:swatch_v2/viewmodels/home_view_model.dart';

import 'fakes.dart';

void main() {
  group('결정 AI 규칙 (H1-5)', () {
    test('질문이면 찾기, 링크면 저장, 나머지는 메모', () {
      expect(guessMode('따뜻한 포스터 뭐 있었지?'), HomeMode.find);
      expect(guessMode('https://pin.it/abc'), HomeMode.save);
      expect(guessMode('랜딩 첫 화면은 로고 하나만 크게'), HomeMode.memo);
      expect(guessMode('   '), isNull);
    });

    test('사용자가 고르면 AI보다 우선, 한 번 더 누르면 AI에게 맡긴다', () {
      final vm = HomeViewModel()..setText('뭐 있었지?');
      expect(vm.mode, HomeMode.find);
      vm.pick(HomeMode.memo);
      expect(vm.mode, HomeMode.memo);
      vm.pick(HomeMode.memo);
      expect(vm.mode, HomeMode.find);
    });

    test('AI 자리: 고르는 동안 생각 중, 끝나면 준비된 답', () async {
      final vm = HomeViewModel(
        ai: const PreparedAiRepository(thinkTime: Duration(milliseconds: 20)),
        debounce: Duration.zero,
      )..setText('따뜻한 포스터 뭐 있었지?');
      expect(vm.aiMode, isNull); // 아직 답 없음
      await Future<void>.delayed(const Duration(milliseconds: 5));
      expect(vm.thinking, isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(vm.thinking, isFalse);
      expect(vm.aiMode, HomeMode.find);
    });
  });

  testWidgets('모드 칩은 저장 · 찾기 · 메모 순으로 늘 보이고, 메모로 보내면 POST /memos', (tester) async {
    final memos = FakeMemoRepository();
    await tester.pumpWidget(SwatchApp(
      references: FakeReferenceRepository(seed: sampleReferences),
      boards: FakeBoardRepository(),
      memos: memos,
    ));
    await tester.pumpAndSettle();

    expect(find.text('오늘은 어떤 레퍼런스를 모을까요?'), findsOneWidget);
    // H1-4 칩은 + 없이 늘 보이고, 저장이 맨 앞
    final chips = tester
        .widgetList<ChoiceChip>(find.byType(ChoiceChip))
        .map((c) => (c.label as Text).data)
        .toList();
    expect(chips, ['저장', '찾기', '메모']);

    await tester.enterText(find.byType(TextField), '랜딩 첫 화면은 로고 하나만 크게');
    await tester.pump();
    expect(find.text('AI'), findsOneWidget); // AI가 고른 모드에는 AI 표시

    await tester.tap(find.widgetWithText(ChoiceChip, '메모'));
    await tester.pump();
    await tester.tap(find.byTooltip('메모로 보내기'));
    await tester.pumpAndSettle();

    expect(memos.memos.single.text, '랜딩 첫 화면은 로고 하나만 크게');
    expect(find.text('메모를 보관함에 남겼어요'), findsOneWidget);
  });

  testWidgets('입력칸 바깥을 누르면 키보드가 닫힌다 (사용자 리뷰 A-1)', (tester) async {
    await tester.pumpWidget(SwatchApp(
      references: FakeReferenceRepository(seed: sampleReferences),
      boards: FakeBoardRepository(),
      memos: FakeMemoRepository(),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue); // 키보드 열림

    await tester.tapAt(const Offset(10, 300)); // 화면 왼쪽 빈 곳
    await tester.pump();
    expect(tester.testTextInput.isVisible, isFalse); // 키보드 닫힘
  });

  testWidgets('? 를 누르면 처음 쓰는 사람 안내가 뜨고 닫힌다 (사용자 리뷰 A-3)', (tester) async {
    await tester.pumpWidget(SwatchApp(
      references: FakeReferenceRepository(seed: sampleReferences),
      boards: FakeBoardRepository(),
      memos: FakeMemoRepository(),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('사용 안내'));
    await tester.pumpAndSettle();
    expect(find.text('스와치는 이렇게 써요'), findsOneWidget);
    expect(find.text('도토리처럼 모아 두기'), findsOneWidget); // 저장이 첫 줄

    await tester.tap(find.text('알겠어요'));
    await tester.pumpAndSettle();
    expect(find.text('스와치는 이렇게 써요'), findsNothing);
  });
}
