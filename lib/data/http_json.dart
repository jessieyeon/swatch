// json-server와 JSON을 주고받는 공통 함수(GET · POST · PATCH · DELETE) — Repository(lib/data/)만 쓴다.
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

const _jsonHeaders = {'Content-Type': 'application/json; charset=utf-8'};

/// POST(새로 쓰기) · PATCH(바뀐 필드만 고치기) → 서버가 돌려준 JSON 객체 하나.
/// json-server는 POST에 201, PATCH에 200을 돌려준다.
Future<Map<String, dynamic>> sendJson(
  http.Client client,
  String method,
  String path,
  Map<String, dynamic> body,
) async {
  if (demoState == 'error') {
    throw Exception('DEMO_STATE=error');
  }
  final uri = Uri.parse('$apiBase/$path');
  final encoded = jsonEncode(body);
  final res = await (method == 'PATCH'
          ? client.patch(uri, headers: _jsonHeaders, body: encoded)
          : client.post(uri, headers: _jsonHeaders, body: encoded))
      .timeout(_timeout);
  if (res.statusCode < 200 || res.statusCode >= 300) {
    throw http.ClientException('HTTP ${res.statusCode}', res.request?.url);
  }
  final decoded = jsonDecode(utf8.decode(res.bodyBytes));
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('응답 형식이 다릅니다');
  }
  return decoded;
}

/// DELETE <apiBase>/<path> — json-server는 지운 뒤 200과 빈 객체를 돌려준다.
Future<void> deleteJson(http.Client client, String path) async {
  if (demoState == 'error') {
    throw Exception('DEMO_STATE=error');
  }
  final res = await client.delete(Uri.parse('$apiBase/$path')).timeout(_timeout);
  if (res.statusCode < 200 || res.statusCode >= 300) {
    throw http.ClientException('HTTP ${res.statusCode}', res.request?.url);
  }
}
