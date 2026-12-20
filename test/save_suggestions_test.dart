// M1-3 AI 제안 규칙 — 저장 이유에서 키워드 · 보드를 고른다
import 'package:flutter_test/flutter_test.dart';
import 'package:swatch_v2/models.dart';
import 'package:swatch_v2/viewmodels/save_suggestions.dart';

import 'fakes.dart';

void main() {
  const boards = [
    Board(id: 'b1', name: '랜딩', description: '', coverUrl: ''),
    Board(id: 'b2', name: '로고', description: '', coverUrl: ''),
  ];
  final library = [
    sampleReferences[0], // b1 · 레이아웃
    const Reference(
      id: 'r9',
      title: '산 로고',
      source: '',
      imageUrl: '',
      types: [],
      reason: '글자 전체가 산처럼 보이는 로고',
      tags: ['로고'],
      boardId: 'b2',
      savedAt: '2026-09-01',
    ),
  ];

  test('이유에 나온 태그를 키워드로, 많이 겹치는 보드를 고른다', () {
    final s = suggestForSave(
      reason: '글자가 산처럼 이어지는 로고',
      library: library,
      boards: boards,
      tags: const ['레이아웃', '로고'],
    );
    expect(s.keywords, ['로고']);
    expect(s.board?.id, 'b2');
  });

  test('너무 짧으면 제안하지 않는다', () {
    final s = suggestForSave(reason: '좋음', library: library, boards: boards, tags: const ['로고']);
    expect(s.isEmpty, isTrue);
  });
}
