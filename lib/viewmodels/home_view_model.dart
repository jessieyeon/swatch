// ViewModel — H-1 홈 입력창의 모드(찾기 · 저장 · 메모)를 정한다.
// 결정 AI(H1-5): 입력을 보고 모드를 먼저 골라 준다. 사용자가 + 옵션 칩으로 고르면 그 값이 이긴다 (P03).
// 지금은 규칙 기반으로 고르는 준비된 답이다(기말 가이드 허용). 서버 AI로 바꿀 때는 guessMode만 바꾼다.
import 'package:flutter/foundation.dart';

/// H1-4 + 옵션 세 가지
enum HomeMode { find, save, memo }

extension HomeModeLabel on HomeMode {
  String get label => switch (this) {
        HomeMode.find => '찾기',
        HomeMode.save => '저장',
        HomeMode.memo => '메모',
      };
}

// 무엇을 찾는 말투인지 — '뭐 있었지?' '찾아 줘' 같은 질문
const _askWords = ['찾아', '있었지', '있었나', '뭐 있', '어디', '보여', '추천', '어떤'];

/// 결정 AI 규칙: 링크면 저장, 질문이면 찾기, 나머지는 메모. 빈 입력이면 null(안내만).
HomeMode? guessMode(String text) {
  final t = text.trim();
  if (t.isEmpty) return null;
  if (t.contains('http://') || t.contains('https://') || t.startsWith('www.')) return HomeMode.save;
  if (t.endsWith('?') || _askWords.any(t.contains)) return HomeMode.find;
  return HomeMode.memo;
}

class HomeViewModel extends ChangeNotifier {
  String _text = '';
  HomeMode? _picked; // 사용자가 직접 고른 모드
  bool _optionsOpen = false; // + 를 눌러야 칩이 보인다 (H1-4)

  String get text => _text;
  bool get optionsOpen => _optionsOpen;

  /// AI가 고른 모드 (사용자가 고르지 않았을 때만 의미 있음)
  HomeMode? get aiMode => guessMode(_text);

  /// 사용자가 골랐는지 — 고른 경우 AI 안내 줄을 숨긴다
  bool get userPicked => _picked != null;

  /// 실제로 쓸 모드: 사용자가 고른 것 > AI가 고른 것
  HomeMode? get mode => _picked ?? aiMode;

  bool get canSend => _text.trim().isNotEmpty || _picked == HomeMode.save;

  void setText(String value) {
    _text = value;
    notifyListeners();
  }

  void toggleOptions() {
    _optionsOpen = !_optionsOpen;
    notifyListeners();
  }

  /// 같은 칩을 한 번 더 누르면 고른 것을 풀고 AI에게 맡긴다
  void pick(HomeMode m) {
    _picked = _picked == m ? null : m;
    notifyListeners();
  }

  /// 보내기를 마치면 입력과 고른 모드를 비운다
  void clear() {
    _text = '';
    _picked = null;
    _optionsOpen = false;
    notifyListeners();
  }
}
