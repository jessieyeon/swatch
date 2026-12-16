// S-1 보관함 (홈) — 요소 번호는 docs/디자인가이드.md와 같다
// │ S1-1  │ TextField (검색)                    │ 보관함 검색          │ P06 │
// │ S1-2  │ FilterChip 목록                      │ 태그 칩              │ P06 │
// │ S1-3  │ GridView + Card + Image              │ 레퍼런스 카드 (사진만) │ P08 │
// │ S1-4  │ Card 길게 누르기 + CircleAvatar 체크   │ 선택 모드            │ P07 │
// │ S1-5  │ BottomAppBar + TextButton            │ 정리 액션바           │ P07 · P03 │
// │ S1-6  │ CircularProgressIndicator · ErrorView · EmptyView │ 4상태 (로딩 · 오류 · 빈 · 데이터) │ P01 · P09 │
// │ S1-7  │ FloatingActionButton                 │ 레퍼런스 저장 (+)     │ P07 │
// │ S1-8  │ AppBar                               │ 보관함 제목 줄 · 선택 제목 줄 │ P01 · P03 │
// │ S1-9  │ BottomSheet + ListTile               │ 보드로 옮기기 시트 (PATCH) │ P06 │
// │ S1-10 │ AlertDialog                          │ 삭제 확인             │ P05 │
// │ S1-11 │ LayoutBuilder + Row                  │ 상세 2단 (넓은 화면)   │ P06 · P07 │
// │ S1-12 │ SnackBar                             │ 결과 알림 (옮기기는 실제, 삭제는 데모) │ P01 │
import 'package:flutter/material.dart';

import '../data/board_repository.dart';
import '../data/reference_repository.dart';
import '../models.dart';
import '../widgets.dart';
import 'reference_detail.dart';
import 'save_sheet.dart';
import 'search_result_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, required this.references, required this.boards});

  // 서버 호출은 Repository로만 (화면은 http를 모른다)
  final ReferenceRepository references;
  final BoardRepository boards;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  // STATE: 선택한 태그 → 레퍼런스 그리드(S1-3) 다시 불러오기 — 지금은 setState로 화면 표시만
  String? _tag;
  late Future<List<Reference>> _future = widget.references.fetchAll();
  late final Future<List<String>> _tags = widget.boards.fetchTags();

  // STATE: 선택 모드 · 선택 목록 → 정리 액션바(S1-5) — v2 이후 상태관리로 구현 (지금은 표시만)
  final Set<String> _selected = {};
  bool get _selecting => _selected.isNotEmpty;

  // STATE: 넓은 화면에서 오른쪽 2단에 보여 줄 레퍼런스
  Reference? _focused;

  final _searchController = TextEditingController();

  // 다시 시도 — setState 안에서 Future를 돌려주면 오류가 나므로 { } 블록으로 대입만 한다
  void _reload() {
    setState(() {
      _future = widget.references.fetchAll(tag: _tag);
    });
  }

  void _selectTag(String? tag) {
    setState(() {
      _tag = tag;
      _future = widget.references.fetchAll(tag: tag);
    });
  }

  // S1-7 저장 → S-3 저장 시트. 저장에 성공하면 보관함을 다시 불러와 새 레퍼런스가 바로 보인다
  Future<void> _openSave() async {
    final saved = await showSaveSheet(context, widget.references, widget.boards);
    if (saved != null && mounted) _reload();
  }

  void _toggle(Reference r) {
    setState(() {
      if (!_selected.remove(r.id)) _selected.add(r.id);
    });
  }

  void _openSearch(String keyword) {
    if (keyword.trim().isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SearchResultScreen(
        keyword: keyword.trim(),
        references: widget.references,
        boards: widget.boards,
      )),
    );
  }

  void _open(Reference r, bool wide) {
    if (_selecting) {
      _toggle(r);
      return;
    }
    if (wide) {
      setState(() => _focused = r);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ReferenceDetailScreen(reference: r)),
      );
    }
  }

  // S1-9 보드로 옮기기 시트 — 보드 목록(GET /boards)에서 고르면 고른 레퍼런스마다 PATCH로 boardId를 바꾼다
  Future<void> _moveToBoard() async {
    final count = _selected.length;
    final board = await showModalBottomSheet<Board>(
      context: context,
      showDragHandle: true,
      builder: (context) => FutureBuilder<List<Board>>(
        future: widget.boards.fetchBoards(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const SizedBox(height: 200, child: LoadingView(label: '보드를 불러오는 중…'));
          }
          if (snap.hasError) {
            return SizedBox(
              height: 240,
              child: ErrorView(onRetry: () => Navigator.pop(context)),
            );
          }
          final boards = snap.data!;
          return ListView(
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Text('$count개를 옮길 보드',
                    style: Theme.of(context).textTheme.titleMedium),
              ),
              for (final b in boards)
                ListTile(
                  leading: const Icon(Icons.dashboard_outlined),
                  title: Text(b.name),
                  subtitle: Text(b.description),
                  onTap: () => Navigator.pop(context, b),
                ),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
    if (!mounted || board == null) return;
    final ids = _selected.toList();
    try {
      // PATCH /references/:id — boardId만 바뀌고 저장 이유 · 태그는 그대로 남는다
      for (final id in ids) {
        await widget.references.moveToBoard(id, board.id);
      }
      if (!mounted) return;
      setState(_selected.clear);
      _reload();
      showDemoSnackBar(context, '$count개를 ‘${board.name}’ 보드로 옮겼어요'); // S1-12 (P01)
    } catch (_) {
      // 실패하면 선택을 그대로 두어 바로 다시 시도할 수 있게 한다 (P09)
      if (mounted) showDemoSnackBar(context, '보드로 옮기지 못했어요. 서버를 확인하고 다시 시도해 주세요.');
    }
  }

  // S1-10 삭제 확인 — 확인 대화상자 후 SnackBar로만 결과를 보여 준다 (P03 · P05)
  Future<void> _delete() async {
    final count = _selected.length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('레퍼런스 $count개를 지울까요?'),
        content: const Text('지운 레퍼런스의 저장 이유와 태그도 함께 사라져요.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('취소')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('지우기')),
        ],
      ),
    );
    if (!mounted || ok != true) return;
    setState(_selected.clear);
    showDemoSnackBar(context, '$count개를 지웠어요 (데모 — 실제로 지우지 않음)');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth >= 720; // 넓은 화면: 목록 + 상세 2단
      final list = _buildList(wide);
      return Scaffold(
        appBar: _selecting
            // S1-8 제목 줄 — 선택 모드에서는 선택 개수와 취소 버튼 (P01 · P03)
            ? AppBar(
                leading: IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: '선택 취소',
                  onPressed: () => setState(_selected.clear),
                ),
                title: Text('${_selected.length}개 선택'),
              )
            : AppBar(title: const Text('보관함')),
        // S1-11 상세 2단 (넓은 화면)
        body: wide
            ? Row(
                children: [
                  Expanded(flex: 3, child: list),
                  const VerticalDivider(width: 1),
                  Expanded(
                    flex: 2,
                    child: _focused == null
                        ? const EmptyView(
                            icon: Icons.touch_app_outlined,
                            title: '레퍼런스를 고르면 여기에 저장 이유가 보여요',
                          )
                        : ReferenceDetail(reference: _focused!),
                  ),
                ],
              )
            : list,
        // S1-7 레퍼런스 저장 (+) → S-3 저장 시트
        floatingActionButton: _selecting
            ? null
            : FloatingActionButton.extended(
                onPressed: () => _openSave(),
                icon: const Icon(Icons.add),
                label: const Text('저장'),
              ),
        // S1-5 정리 액션바
        bottomNavigationBar: _selecting
            ? BottomAppBar(
                child: Row(
                  children: [
                    Text('${_selected.length}개 선택됨'),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: _moveToBoard,
                      icon: const Icon(Icons.drive_file_move_outline),
                      label: const Text('보드로 옮기기'),
                    ),
                    TextButton.icon(
                      onPressed: _delete,
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('삭제'),
                    ),
                  ],
                ),
              )
            : null,
      );
    });
  }

  Widget _buildList(bool wide) {
    return Column(
      children: [
        // S1-1 보관함 검색 — P06 이미지 대신 이유 · 태그로 찾는다
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: _openSearch,
            decoration: InputDecoration(
              hintText: '저장 이유나 태그로 찾기',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                tooltip: '검색',
                icon: const Icon(Icons.arrow_forward),
                onPressed: () => _openSearch(_searchController.text),
              ),
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        // S1-2 태그 칩 — P06 태그를 기억하지 않고 고른다
        SizedBox(
          height: 48,
          child: FutureBuilder<List<String>>(
            future: _tags,
            builder: (context, snap) {
              final tags = snap.data ?? const <String>[];
              return ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: const Text('전체'),
                      selected: _tag == null,
                      onSelected: (_) => _selectTag(null),
                    ),
                  ),
                  for (final t in tags)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(t),
                        selected: _tag == t,
                        onSelected: (_) => _selectTag(_tag == t ? null : t),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Reference>>(
            future: _future,
            builder: (context, snap) {
              // S1-6 4상태 — 지금 무슨 일이 일어나는지 항상 화면에 보인다 (P01 · P09)
              // ① 로딩: 응답을 기다리는 중
              if (snap.connectionState != ConnectionState.done) {
                return const LoadingView(label: '보관함을 불러오는 중…');
              }
              // ② 오류: 서버가 꺼졌거나 응답이 이상함 → 다시 시도
              if (snap.hasError) {
                return ErrorView(onRetry: _reload);
              }
              final items = snap.data ?? const <Reference>[];
              // ③ 빈 상태: 성공했지만 0개 → 다음 행동(첫 저장)을 알려 준다
              if (items.isEmpty) {
                return EmptyView(
                  icon: Icons.collections_bookmark_outlined,
                  title: _tag == null ? '아직 모은 레퍼런스가 없어요' : '‘$_tag’ 태그의 레퍼런스가 없어요',
                  message: '마음에 드는 디자인을 저장하면서 좋은 이유를 남겨 보세요.',
                  actions: [
                    FilledButton.icon(
                      onPressed: () => _openSave(),
                      icon: const Icon(Icons.add),
                      label: const Text('첫 레퍼런스 저장'),
                    ),
                    if (_tag != null)
                      OutlinedButton(
                        onPressed: () => _selectTag(null),
                        child: const Text('전체 보기'),
                      ),
                  ],
                );
              }
              // ④ 데이터
              // S1-3 레퍼런스 카드 — 사진만 (P08), 내가 저장한 것만 (추천 · 광고 없음)
              return ReferenceGrid(
                items: items,
                itemBuilder: (context, r) => ReferenceCard(
                  reference: r,
                  selectionMode: _selecting,
                  selected: _selected.contains(r.id),
                  highlighted: wide && _focused?.id == r.id,
                  onTap: () => _open(r, wide),
                  onLongPress: () => _toggle(r), // S1-4 선택 모드 — P07
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
