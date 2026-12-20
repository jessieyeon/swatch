// ViewModel — 메모 목록. H-1 홈에서 남기면 L-1 보관함에 바로 보인다 (한 곳에만 두는 상태).
import 'package:flutter/foundation.dart';

import '../data/memo_repository.dart';
import '../models.dart';

class MemoViewModel extends ChangeNotifier {
  MemoViewModel(this._repo);

  final MemoRepository _repo;

  List<Memo> _items = const [];
  bool _loading = false;
  Object? _error;

  List<Memo> get items => _items;
  bool get loading => _loading;
  Object? get error => _error;

  /// GET /memos — 처음 · 다시 시도
  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _items = await _repo.fetchAll();
    } catch (e) {
      _error = e;
    }
    _loading = false;
    notifyListeners();
  }

  /// M-3 메모 남기기: POST 후 맨 앞에 넣는다. 실패하면 예외를 던져 홈이 안내한다.
  Future<Memo> add(String text) async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final memo = await _repo.create(text.trim(), today);
    _items = [memo, ..._items];
    notifyListeners();
    return memo;
  }
}
