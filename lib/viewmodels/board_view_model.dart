// ViewModel — 보드 · 태그 목록을 S-1(옮기기 시트 · 태그 칩) · S-3(저장 시트) · S-4(보드 목록)가 같이 본다.
// 어디서 새 보드를 만들든(S-3 · S-4) 한 목록에 들어가 모든 화면에 바로 보인다.
import 'package:flutter/foundation.dart';

import '../data/board_repository.dart';
import '../models.dart';

class BoardViewModel extends ChangeNotifier {
  BoardViewModel(this._repo);

  final BoardRepository _repo;

  List<Board> _boards = const [];
  List<String> _tags = const [];
  bool _loading = false;
  Object? _error;

  List<Board> get boards => _boards;
  List<String> get tags => _tags;
  bool get loading => _loading;
  Object? get error => _error;

  /// GET /boards · /tags
  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _boards = await _repo.fetchBoards();
      _tags = await _repo.fetchTags();
    } catch (e) {
      _error = e;
    }
    _loading = false;
    notifyListeners();
  }

  /// S4-4 · S3-5 새 보드: POST 후 목록 끝에 넣는다
  Future<Board> createBoard(String name, String description) async {
    final board = await _repo.createBoard(name, description);
    _boards = [..._boards, board];
    notifyListeners();
    return board;
  }

  /// B1-4 보드 편집: PATCH 후 같은 자리의 보드를 바꾼다 → 저장 시트 · 옮기기 시트에도 새 이름
  Future<void> updateBoard(String id, String name, String description) async {
    final updated = await _repo.updateBoard(id, name, description);
    _boards = [for (final b in _boards) b.id == id ? updated : b];
    notifyListeners();
  }

  /// B1-4 보드 삭제: DELETE 후 목록에서 뺀다
  Future<void> deleteBoard(String id) async {
    await _repo.deleteBoard(id);
    _boards = _boards.where((b) => b.id != id).toList();
    notifyListeners();
  }
}
