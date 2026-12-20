// ViewModel — H-1 홈 입력창의 모드(찾기 · 저장 · 메모)를 정한다.
// 결정 AI(H1-5): 입력을 보고 AiRepository가 모드를 먼저 골라 준다.
// 지금은 규칙 기반 준비된 답(guessMode) + 생각 중 로딩 — 화면에 'AI · 준비된 답'으로 표시한다.
// 사용자가 + 옵션 칩으로 고르면 그 값이 이긴다 (P03).
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/ai_repository.dart';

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

/// 준비된 답 규칙: 링크면 저장, 질문이면 찾기, 나머지는 메모. 빈 입력이면 null(안내만).
HomeMode? guessMode(String text) {
  final t = text.trim();
  if (t.isEmpty) return null;
  if (t.contains('http://') || t.contains('https://') || t.startsWith('www.')) return HomeMode.save;
  if (t.endsWith('?') || _askWords.any(t.contains)) return HomeMode.find;
  return HomeMode.memo;
}

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({AiRepository? ai, this.debounce = const Duration(milliseconds: 700)}) : _ai = ai;

  final AiRepository? _ai;

  /// 타자를 멈춘 뒤 이만큼 기다렸다가 AI에게 묻는다 (글자마다 묻지 않게)
  final Duration debounce;

  String _text = '';
  HomeMode? _picked; // 사용자가 직접 고른 모드
  bool _optionsOpen = false; // + 를 눌러야 칩이 보인다 (H1-4)

  // AI 답 — 어떤 글에 대한 답인지 같이 둔다 (글이 바뀌면 버린다)
  HomeMode? _answer;
  String? _answerFor;
  bool _thinking = false;
  Timer? _timer;
  int _ask = 0; // 늦게 온 옛 답이 새 답을 덮지 않게

  String get text => _text;
  bool get optionsOpen => _optionsOpen;

  /// AI에게 묻는 중 (H1-5에 '생각 중…')
  bool get thinking => _thinking;

  /// AI가 고른 모드. AiRepository가 없으면(테스트) 규칙을 바로 쓴다.
  /// 생각 중이거나 지금 글에 대한 답이 아직 없으면 null
  HomeMode? get aiMode {
    if (_ai == null) return guessMode(_text);
    return _answerFor == _text.trim() ? _answer : null;
  }

  /// 사용자가 골랐는지 — 고른 경우 AI 안내 줄을 숨긴다
  bool get userPicked => _picked != null;

  /// 실제로 쓸 모드: 사용자가 고른 것 > AI가 고른 것
  HomeMode? get mode => _picked ?? aiMode;

  bool get canSend => _text.trim().isNotEmpty || _picked == HomeMode.save;

  void setText(String value) {
    _text = value;
    _timer?.cancel();
    if (_ai != null && value.trim().length >= 2) {
      _timer = Timer(debounce, _askAi);
    } else {
      _thinking = false;
    }
    notifyListeners();
  }

  Future<void> _askAi() async {
    final asked = _text.trim();
    final id = ++_ask;
    _thinking = true;
    notifyListeners();
    try {
      final m = await _ai!.decideMode(asked);
      if (id != _ask) return;
      _answer = m;
      _answerFor = asked;
    } catch (_) {
      // 실패하면 규칙으로 바로 고른다
      _answer = guessMode(asked);
      _answerFor = asked;
    }
    if (id != _ask) return;
    _thinking = false;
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
    _timer?.cancel();
    _ask++;
    _text = '';
    _picked = null;
    _optionsOpen = false;
    _thinking = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
