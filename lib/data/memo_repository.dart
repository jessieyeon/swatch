// Repository — 메모(M-3)를 서버에서 읽고 쓰는 곳은 여기뿐이다.
// 테스트에서는 FakeMemoRepository(test/fakes.dart)로 바꿔 끼운다.
import 'package:http/http.dart' as http;

import '../models.dart';
import 'http_json.dart';

abstract class MemoRepository {
  /// L-1 보관함: 최근 메모부터
  Future<List<Memo>> fetchAll();

  /// H-1 홈 '메모'로 보내기: POST /memos
  Future<Memo> create(String text, String createdAt);
}

/// json-server(GET · POST /memos)를 쓰는 실제 구현
class HttpMemoRepository implements MemoRepository {
  HttpMemoRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// GET /memos?_sort=createdAt&_order=desc
  @override
  Future<List<Memo>> fetchAll() async {
    final list = await getJsonList(_client, 'memos?_sort=createdAt&_order=desc');
    return list.map((e) => Memo.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// POST /memos
  @override
  Future<Memo> create(String text, String createdAt) async {
    final json = await sendJson(
        _client, 'POST', 'memos', Memo(id: '', text: text, createdAt: createdAt).toJson());
    return Memo.fromJson(json);
  }
}
