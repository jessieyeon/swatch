// 결정 AI 자리 — 화면 · ViewModel은 이 약속(AiRepository)만 안다.
// 지금은 PreparedAiRepository: 규칙으로 고른 준비된 답을 잠깐 생각하는 시간 뒤에 돌려준다
// (기말 가이드: 준비된 답 + 로딩 허용). 실제 AI로 바꿀 때는 이 파일에 서버 구현만 추가하고
// main.dart에서 바꿔 끼운다 — 키는 앱이 아니라 서버에만 둔다 (AGENTS.md 5절).
import '../viewmodels/home_view_model.dart' show HomeMode, guessMode;

abstract class AiRepository {
  /// H1-5 입력을 찾기 · 저장 · 메모 중 하나로 고른다
  Future<HomeMode?> decideMode(String text);
}

class PreparedAiRepository implements AiRepository {
  const PreparedAiRepository({this.thinkTime = const Duration(milliseconds: 1200)});

  /// AI가 생각하는 것처럼 보이는 로딩 시간 (가이드 허용 5초 안)
  final Duration thinkTime;

  @override
  Future<HomeMode?> decideMode(String text) async {
    await Future<void>.delayed(thinkTime);
    return guessMode(text);
  }
}
