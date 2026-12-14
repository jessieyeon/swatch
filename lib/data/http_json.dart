// json-server에서 JSON 배열을 GET으로 받아 오는 공통 함수 — Repository(lib/data/)만 쓴다.
// 화면은 이 파일을 모른다. (AGENTS.md 4절: 서버 호출은 Repository에만)
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';

const _timeout = Duration(seconds: 3);

/// GET <apiBase>/<path> → JSON 배열. DEMO_STATE 스위치(로딩 · 오류 · 빈)도 여기서 처리한다.
Future<List<dynamic>> getJsonList(http.Client client, String path) async {
  if (demoState == 'slow' || demoState == 'loading') {
    await Future.delayed(const Duration(seconds: 2));
  }
  if (demoState == 'error') {
    throw Exception('DEMO_STATE=error');
  }
  if (demoState == 'empty') {
    return const [];
  }
  final res = await client.get(Uri.parse('$apiBase/$path')).timeout(_timeout);
  if (res.statusCode != 200) {
    throw http.ClientException('HTTP ${res.statusCode}', res.request?.url);
  }
  // 한글이 깨지지 않도록 bytes를 UTF-8로 직접 디코딩한다.
  final decoded = jsonDecode(utf8.decode(res.bodyBytes));
  if (decoded is! List) {
    throw const FormatException('배열이 아닙니다');
  }
  return decoded;
}
