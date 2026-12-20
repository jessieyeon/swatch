// Repository — 레퍼런스를 서버에서 가져오는 곳은 여기뿐이다. 화면은 이 파일의 약속(추상 클래스)만 안다.
// 테스트에서는 FakeReferenceRepository(test/fakes.dart)로 바꿔 끼운다 → 서버 없이 4상태 테스트.
// 출처: 교수 스타터 lib/data/place_repository.dart (추상 클래스 + Http 구현) 구조를 빌려 옴.
import 'package:http/http.dart' as http;

import '../models.dart';
import 'http_json.dart';

/// 화면이 기대하는 약속(인터페이스). 구현은 바꿔 끼울 수 있다.
/// GET(읽기) · POST(저장) · PATCH(보드 옮기기) · DELETE(삭제).
abstract class ReferenceRepository {
  /// S-1 보관함: 전체 또는 태그 하나로 거른 레퍼런스
  Future<List<Reference>> fetchAll({String? tag});

  /// S-6 검색 결과: 제목 · 저장 이유 · 태그에서 찾는다
  Future<List<Reference>> search(String keyword);

  /// S-5 보드 상세: 한 보드에 든 레퍼런스
  Future<List<Reference>> fetchByBoard(String boardId);

  /// S3-6 저장: 새 레퍼런스를 서버에 남긴다 → 서버가 id를 붙여 돌려준다
  Future<Reference> create(Reference draft);

  /// S1-9 보드로 옮기기: boardId 한 필드만 고친다
  Future<Reference> moveToBoard(String id, String boardId);

  /// B2-6 삭제: 갤러리에서 확인 창을 거친 뒤 레퍼런스 하나를 지운다
  Future<void> delete(String id);
}

/// json-server(GET /references)를 쓰는 실제 구현
class HttpReferenceRepository implements ReferenceRepository {
  HttpReferenceRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  // 최근 저장한 것이 먼저 보이도록 savedAt 내림차순
  static const _sort = '_sort=savedAt&_order=desc';

  Future<List<Reference>> _get(String query) async {
    final list = await getJsonList(_client, 'references?$query');
    return list.map((e) => Reference.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// GET /references?tags_like=<태그>
  @override
  Future<List<Reference>> fetchAll({String? tag}) {
    if (tag == null) return _get(_sort);
    return _get('tags_like=${Uri.encodeQueryComponent(tag)}&$_sort');
  }

  /// GET /references?q=<검색어>
  @override
  Future<List<Reference>> search(String keyword) =>
      _get('q=${Uri.encodeQueryComponent(keyword)}&$_sort');

  /// GET /references?boardId=<보드 id>
  @override
  Future<List<Reference>> fetchByBoard(String boardId) =>
      _get('boardId=${Uri.encodeQueryComponent(boardId)}&$_sort');

  /// POST /references
  @override
  Future<Reference> create(Reference draft) async {
    final json = await sendJson(_client, 'POST', 'references', draft.toJson());
    return Reference.fromJson(json);
  }

  /// PATCH /references/<id> — 보낸 필드(boardId)만 바뀌고 저장 이유 · 태그는 그대로 남는다
  @override
  Future<Reference> moveToBoard(String id, String boardId) async {
    final json = await sendJson(
        _client, 'PATCH', 'references/${Uri.encodeComponent(id)}', {'boardId': boardId});
    return Reference.fromJson(json);
  }

  /// DELETE /references/<id>
  @override
  Future<void> delete(String id) =>
      deleteJson(_client, 'references/${Uri.encodeComponent(id)}');
}
