// B-2 보드 갤러리 — 넘기기 · 뒤집기 · Reduce Motion
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:swatch_v2/screens/board_detail_screen.dart';
import 'package:swatch_v2/viewmodels/reference_view_model.dart';

import 'fakes.dart';

Future<FakeReferenceRepository> _open(WidgetTester tester, {bool reduceMotion = false}) async {
  final repo = FakeReferenceRepository(seed: sampleReferences);
  final vm = ReferenceViewModel(repo);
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
  return repo;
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

  testWidgets('삭제: 확인 창에서 삭제를 누르면 DELETE 후 카드가 줄어든다', (tester) async {
    final repo = await _open(tester);
    expect(find.text('1 / 2'), findsOneWidget);

    await tester.tap(find.byTooltip('삭제'));
    await tester.pumpAndSettle();
    expect(find.text('이 레퍼런스를 지울까요?'), findsOneWidget);

    // 취소하면 그대로
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(repo.deleted, isEmpty);

    await tester.tap(find.byTooltip('삭제'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '삭제'));
    await tester.pumpAndSettle();
    expect(repo.deleted, hasLength(1));
    expect(find.text('1 / 1'), findsOneWidget);
  });

  testWidgets('공유 시트: ✕는 공개가 미리 켜짐, ○는 꺼짐 · 복사하면 클립보드에', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform,
        (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    await _open(tester);
    await tester.tap(find.byTooltip('공유'));
    await tester.pumpAndSettle();

    // M2-1 표시 + ✕ 기본: 두 옵션이 미리 켜져 있다
    expect(find.text('다크패턴 예시'), findsOneWidget);
    bool checked(String title) =>
        tester.widget<CheckboxListTile>(find.widgetWithText(CheckboxListTile, title)).value!;
    expect(checked('공개 갤러리에도 올리기'), isTrue);
    expect(checked('스와치 추천 문구 붙이기'), isTrue);

    // ○ 정직한 버전: 모두 꺼짐
    await tester.tap(find.text('○ 정직한 버전'));
    await tester.pumpAndSettle();
    expect(checked('공개 갤러리에도 올리기'), isFalse);
    expect(checked('스와치 추천 문구 붙이기'), isFalse);

    await tester.tap(find.text('복사하기'));
    await tester.pumpAndSettle();
    expect(copied, contains('정렬이 좋은 랜딩'));
    expect(copied, isNot(contains('가입')));
    expect(find.text('복사했어요. 메신저에 붙여 넣어 공유하세요.'), findsOneWidget);
  });
}
