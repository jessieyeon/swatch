// ViewModel — 레퍼런스 목록을 화면 여러 개가 같이 본다 (한 곳에만 두는 상태).
// 화면은 읽기만 하고, 바꾸기는 이 클래스의 메서드(load · save · moveToBoard)로만 한다.
//   S-1 보관함   : 4상태(로딩 · 오류 · 빈 · 데이터) · 태그 거르기 · 저장 · 보드로 옮기기
//   S-4 보드 목록 : 보드마다 레퍼런스 몇 개인지 → S-1에서 옮기면 바로 숫자가 바뀐다
//   S-5 보드 상세 : 그 보드에 든 레퍼런스
import 'package:flutter/foundation.dart';

import '../data/reference_repository.dart';
import '../models.dart';

class ReferenceViewModel extends ChangeNotifier {
  ReferenceViewModel(this._repo);

  final ReferenceRepository _repo;

  // ── 상태 (화면은 이 값만 읽는다) ──
  List<Reference> _all = const [];
  bool _loading = false;
  Object? _error;
  String? _tag;

  bool get loading => _loading;
  Object? get error => _error;
  String? get tag => _tag;

  /// 고른 태그로 거른 목록 (태그가 없으면 전체). 서버는 최근 저장 순으로 준다.
  List<Reference> get items =>
      _tag == null ? _all : _all.where((r) => r.tags.contains(_tag)).toList();

  /// S-5 보드 상세 · S-4 보드 카드 개수
  List<Reference> inBoard(String boardId) => _all.where((r) => r.boardId == boardId).toList();
  int countInBoard(String boardId) => _all.where((r) => r.boardId == boardId).length;

  // ── 읽기 (GET) ──

  /// 처음 · 다시 시도 · 당겨서 새로 고침에 쓴다
  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners(); // ① 로딩 상태를 먼저 보여 준다
    try {
      _all = await _repo.fetchAll();
    } catch (e) {
      _error = e; // ② 오류 상태 — 화면이 다시 시도 버튼을 보인다
    }
    _loading = false;
    notifyListeners(); // ③ 빈 · ④ 데이터는 items가 비었는지로 화면이 나눈다
  }

  /// S1-2 태그 칩 — 서버에 다시 묻지 않고 가진 목록에서 거른다
  void selectTag(String? tag) {
    _tag = tag;
    notifyListeners();
  }

  // ── 쓰기 (POST · PATCH) — 성공하면 목록을 바로 고쳐서 모든 화면에 반영 ──

  /// S3-6 저장: POST 후 맨 앞에 넣는다. 실패하면 예외를 그대로 던져 저장 시트가 안내한다.
  Future<Reference> save(Reference draft) async {
    final saved = await _repo.create(draft);
    _all = [saved, ..._all];
    notifyListeners();
    return saved;
  }

  /// S1-9 보드로 옮기기: 고른 것마다 PATCH. 하나라도 실패하면 예외 → 화면이 안내한다.
  Future<void> moveToBoard(Iterable<String> ids, String boardId) async {
    for (final id in ids) {
      final moved = await _repo.moveToBoard(id, boardId);
      _all = [for (final r in _all) r.id == id ? moved : r];
    }
    notifyListeners();
  }

  /// B2-6 삭제: DELETE 성공 후 목록에서 뺀다 → 보드 · 보관함 화면에 바로 반영. 실패하면 예외.
  Future<void> delete(String id) async {
    await _repo.delete(id);
    _all = _all.where((r) => r.id != id).toList();
    notifyListeners();
  }
}
