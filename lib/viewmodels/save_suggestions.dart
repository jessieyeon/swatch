// 결정 AI (M1-3) — 저장 이유를 보고 보드 · 키워드를 제안한다. 사용자가 칩을 눌러야 반영된다 (AGENTS.md 5절).
// 지금은 내 보관함 데이터로 고르는 규칙 기반 준비된 답이다. 서버 AI로 바꿀 때는 suggestForSave만 바꾼다.
import '../models.dart';

class SaveSuggestion {
  const SaveSuggestion({this.board, this.keywords = const []});

  /// 이 보드가 어울려요 (없으면 null)
  final Board? board;

  /// 붙이면 좋을 태그
  final List<String> keywords;

  bool get isEmpty => board == null && keywords.isEmpty;
}

// 두 글자 이상 낱말 (한글 · 영문 · 숫자)
Iterable<String> _words(String text) =>
    RegExp(r'[가-힣A-Za-z0-9]{2,}').allMatches(text).map((m) => m.group(0)!.toLowerCase());

/// 저장 이유 [reason]에 나온 태그를 키워드로, 낱말 · 태그가 가장 많이 겹치는 보드를 보드로 고른다.
SaveSuggestion suggestForSave({
  required String reason,
  required List<Reference> library,
  required List<Board> boards,
  required List<String> tags,
}) {
  final text = reason.trim();
  if (text.length < 4) return const SaveSuggestion();

  // 키워드: 이유 안에 나온 기존 태그 (최대 3개)
  final keywords = [
    for (final t in tags)
      if (text.contains(t)) t,
  ].take(3).toList();

  // 보드: 보드마다 (겹친 낱말 수 + 겹친 태그 수 × 2)
  final mine = _words(text).toSet();
  Board? best;
  var bestScore = 0;
  for (final b in boards) {
    var score = 0;
    for (final r in library.where((r) => r.boardId == b.id)) {
      score += _words('${r.title} ${r.reason}').toSet().intersection(mine).length;
      score += r.tags.where(keywords.contains).length * 2;
    }
    if (score > bestScore) {
      bestScore = score;
      best = b;
    }
  }
  return SaveSuggestion(board: best, keywords: keywords);
}
