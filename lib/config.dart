// 서버 주소는 이 파일 한 곳에서만 정한다. (다른 파일에 주소를 쓰지 않는다 — AGENTS.md 4절)
// 출처: 교수 스타터 lib/config.dart 구조를 스와치에 맞게 고침.
//
// 실행 대상별 주소
//   Chrome(웹) · macOS · iOS 시뮬레이터 → http://localhost:3000
//   Android 에뮬레이터                   → http://10.0.2.2:3000 (에뮬레이터 안의 localhost는 에뮬레이터 자신)
//   실기기 · 배포                        → --dart-define=API_BASE=<주소>
import 'package:flutter/foundation.dart';

const _apiBaseOverride = String.fromEnvironment('API_BASE');

/// json-server 주소. API_BASE를 넘기면 그 값, 아니면 실행 대상에 맞는 기본값.
String get apiBase {
  if (_apiBaseOverride.isNotEmpty) return _apiBaseOverride;
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:3000';
  }
  return 'http://localhost:3000';
}

/// 발표 데모용 상태 스위치: loading(=slow, 2초 로딩) · error(오류) · empty(빈 상태)
/// 예) flutter run -d chrome --dart-define=DEMO_STATE=error
const demoState = String.fromEnvironment('DEMO_STATE');

/// db.json의 이미지 경로(images/r01.jpg)를 json-server 주소로 바꾼다.
/// 이미지는 mock_server/public/images에 있고, json-server가 같은 주소에서 내려 준다.
/// 사진첩에서 고른 사진(data: URL)과 바깥 링크(http)는 그대로 둔다.
String imageUrlOf(String path) {
  if (path.isEmpty || path.startsWith('http') || path.startsWith('data:')) return path;
  return '$apiBase/$path';
}
