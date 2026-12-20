// Repository — 보드 · 태그 · AI 유형 추천을 서버에서 가져오는 곳. 화면은 추상 클래스만 안다.
// 테스트에서는 FakeBoardRepository(test/fakes.dart)로 바꿔 끼운다.
import 'package:http/http.dart' as http;

import '../models.dart';
import 'http_json.dart';

/// 화면이 기대하는 약속(인터페이스). GET(읽기) · POST(새 보드) · PATCH(이름 바꾸기) · DELETE(보드 삭제).
abstract class BoardRepository {
  /// S-3 저장 시트 · S-4 보드 목록 · S1-9 보드로 옮기기 시트
  Future<List<Board>> fetchBoards();

  /// S1-2 태그 칩 · S3-4 태그 고르기 · S6-4 대안 검색어
  Future<List<String>> fetchTags();

  /// S3-2 유형 AI 추천 — 실제 이미지 분석이 아니라 db.json에 미리 써 둔 가짜 응답 (셀프 논증 쟁점 4)
  Future<List<String>> fetchTypeSuggestions();

  /// S4-4 · S3-5 새 보드 만들기 → 서버가 id를 붙여 돌려준다
  Future<Board> createBoard(String name, String description);

  /// B1-4 보드 편집: 이름 · 설명만 고친다
  Future<Board> updateBoard(String id, String name, String description);

  /// B1-4 보드 삭제: 보드만 지운다 (든 레퍼런스는 보관함에 남는다)
  Future<void> deleteBoard(String id);
}

/// json-server(GET /boards · /tags · /aiTypeSuggestions)를 쓰는 실제 구현
class HttpBoardRepository implements BoardRepository {
  HttpBoardRepository({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;

  /// GET /boards
  @override
  Future<List<Board>> fetchBoards() async {
    final list = await getJsonList(_client, 'boards');
    return list.map((e) => Board.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// GET /tags → 이름만
  @override
  Future<List<String>> fetchTags() async {
    final list = await getJsonList(_client, 'tags');
    return list
        .map((e) => (e as Map<String, dynamic>)['name'] as String)
        .toList();
  }

  /// GET /aiTypeSuggestions → 유형 이름만
  @override
  Future<List<String>> fetchTypeSuggestions() async {
    final list = await getJsonList(_client, 'aiTypeSuggestions');
    return list
        .map((e) => (e as Map<String, dynamic>)['type'] as String)
        .toList();
  }

  /// POST /boards
  @override
  Future<Board> createBoard(String name, String description) async {
    final draft =
        Board(id: '', name: name, description: description, coverUrl: '');
    final json = await sendJson(_client, 'POST', 'boards', draft.toJson());
    return Board.fromJson(json);
  }

  /// PATCH /boards/<id>
  @override
  Future<Board> updateBoard(String id, String name, String description) async {
    final json = await sendJson(
        _client,
        'PATCH',
        'boards/${Uri.encodeComponent(id)}',
        {'name': name, 'description': description});
    return Board.fromJson(json);
  }

  /// DELETE /boards/<id>
  @override
  Future<void> deleteBoard(String id) =>
      deleteJson(_client, 'boards/${Uri.encodeComponent(id)}');
}
