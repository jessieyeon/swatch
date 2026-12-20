// 가짜 Repository — 서버 없이 테스트하기 위해 메모리 목록으로 흉내 낸다.
// 출처: 교수 스타터 test/fakes.dart 방식(seed 목록 · fail 스위치)을 스와치 Repository에 맞게 고침.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:swatch_v2/data/board_repository.dart';
import 'package:swatch_v2/data/memo_repository.dart';
import 'package:swatch_v2/data/photo_source.dart';
import 'package:swatch_v2/data/reference_repository.dart';
import 'package:swatch_v2/models.dart';

class FakeReferenceRepository implements ReferenceRepository {
  FakeReferenceRepository({List<Reference>? seed, this.fail = false, this.hang = false})
      : references = [...?seed];

  final List<Reference> references;

  /// true면 GET이 실패한다 (오류 상태 테스트). 테스트 중에 false로 바꿔 "다시 시도"를 확인한다.
  bool fail;

  /// true면 응답이 끝나지 않는다 (로딩 상태 테스트)
  final bool hang;

  /// 몇 번 불렸는지 — 다시 시도를 눌렀을 때 다시 부르는지 확인
  int calls = 0;

  Future<List<Reference>> _answer(bool Function(Reference) test) {
    calls++;
    if (hang) return Completer<List<Reference>>().future;
    if (fail) return Future.error(Exception('가짜 서버 오류'));
    return Future.value(references.where(test).toList());
  }

  @override
  Future<List<Reference>> fetchAll({String? tag}) =>
      _answer((r) => tag == null || r.tags.contains(tag));

  @override
  Future<List<Reference>> search(String keyword) =>
      _answer((r) => r.title.contains(keyword) || r.reason.contains(keyword));

  @override
  Future<List<Reference>> fetchByBoard(String boardId) => _answer((r) => r.boardId == boardId);

  /// POST 흉내 — 서버처럼 id를 붙여 목록에 넣는다
  final List<Reference> created = [];
  int _nextId = 100;

  @override
  Future<Reference> create(Reference draft) async {
    if (fail) throw Exception('가짜 서버 오류');
    final saved = Reference(
      id: 'r${_nextId++}',
      title: draft.title,
      source: draft.source,
      imageUrl: draft.imageUrl,
      types: draft.types,
      reason: draft.reason,
      tags: draft.tags,
      boardId: draft.boardId,
      savedAt: draft.savedAt,
    );
    references.insert(0, saved);
    created.add(saved);
    return saved;
  }

  /// DELETE 흉내 — 목록에서 뺀다
  final List<String> deleted = [];

  @override
  Future<void> delete(String id) async {
    if (fail) throw Exception('가짜 서버 오류');
    references.removeWhere((r) => r.id == id);
    deleted.add(id);
  }

  /// PATCH 흉내 — boardId만 바꾼다
  @override
  Future<Reference> moveToBoard(String id, String boardId) async {
    if (fail) throw Exception('가짜 서버 오류');
    final i = references.indexWhere((r) => r.id == id);
    final old = references[i];
    final moved = Reference(
      id: old.id,
      title: old.title,
      source: old.source,
      imageUrl: old.imageUrl,
      types: old.types,
      reason: old.reason,
      tags: old.tags,
      boardId: boardId,
      savedAt: old.savedAt,
    );
    references[i] = moved;
    return moved;
  }
}

class FakeBoardRepository implements BoardRepository {
  FakeBoardRepository({List<Board> boards = sampleBoards, this.tags = const ['레이아웃', '로고']})
      : boards = [...boards];

  final List<Board> boards;
  final List<String> tags;

  @override
  Future<List<Board>> fetchBoards() async => List.of(boards); // 복사본 — 서버처럼 원본을 따로 둔다

  @override
  Future<List<String>> fetchTags() async => tags;

  @override
  Future<List<String>> fetchTypeSuggestions() async => const ['랜딩페이지'];

  @override
  Future<Board> createBoard(String name, String description) async {
    final board = Board(id: 'b${boards.length + 1}', name: name, description: description, coverUrl: '');
    boards.add(board);
    return board;
  }

  @override
  Future<Board> updateBoard(String id, String name, String description) async {
    final i = boards.indexWhere((b) => b.id == id);
    final board = Board(id: id, name: name, description: description, coverUrl: boards[i].coverUrl);
    boards[i] = board;
    return board;
  }

  @override
  Future<void> deleteBoard(String id) async => boards.removeWhere((b) => b.id == id);
}

// 샘플 데이터 — 실제 사람 정보 없음. 이미지는 테스트에서 불러오지 못해도 errorBuilder가 빈 칸으로 그린다.
const sampleReferences = [
  Reference(
    id: 'r1',
    title: '정렬이 좋은 랜딩',
    source: 'Pinterest',
    imageUrl: 'images/r01.jpg',
    types: ['랜딩페이지'],
    reason: '버튼이 많은데도 정렬이 맞아 깔끔하다.',
    tags: ['레이아웃'],
    boardId: 'b1',
    savedAt: '2026-09-02',
  ),
  Reference(
    id: 'r2',
    title: '산 모양 로고',
    source: 'Pinterest',
    imageUrl: 'images/r02.jpg',
    types: ['로고'],
    reason: '글자 전체가 하나의 산처럼 보인다.',
    tags: ['로고'],
    boardId: 'b1',
    savedAt: '2026-09-01',
  ),
];

const sampleBoards = [
  Board(id: 'b1', name: '포트폴리오', description: '첫 화면 레이아웃', coverUrl: ''),
];

class FakeMemoRepository implements MemoRepository {
  FakeMemoRepository({List<Memo>? seed, this.fail = false}) : memos = [...?seed];

  final List<Memo> memos;
  bool fail;

  @override
  Future<List<Memo>> fetchAll() async {
    if (fail) throw Exception('가짜 서버 오류');
    return List.of(memos);
  }

  @override
  Future<Memo> create(String text, String createdAt) async {
    if (fail) throw Exception('가짜 서버 오류');
    final memo = Memo(id: 'm${memos.length + 1}', text: text, createdAt: createdAt);
    memos.insert(0, memo);
    return memo;
  }
}

/// A-1 탭 막대는 글자가 없어서 Tooltip 이름으로 누른다 ('홈' · '보드' · '보관함')
Future<void> openTab(WidgetTester tester, String label, {bool settle = true}) async {
  await tester.tap(find.byTooltip(label));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

/// 사진첩 흉내 — 1×1 PNG를 고른 것으로 친다
class FakePhotoSource implements PhotoSource {
  static const png1x1 =
      'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';

  @override
  Future<PickedPhoto?> pickFromGallery() async => const PickedPhoto(dataUrl: png1x1, name: 'a.png');
}
