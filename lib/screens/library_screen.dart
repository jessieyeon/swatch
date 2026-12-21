// L-1 보관함 (탭) — 레퍼런스와 메모를 한곳에서 본다. 요소 번호는 docs/디자인가이드.md 0-3과 같다
// │ L1-1  │ Text                                 │ 보관함 제목           │ —   │
// │ L1-2  │ TextField (검색)                    │ 보관함 검색          │ P06 │
// │ L1-3  │ ChoiceChip + FilterChip              │ 종류 칩(전체 · 레퍼런스 · 메모) + 태그 칩 │ P06 │
// │ L1-4  │ GridView + 사진 카드 · 메모 카드      │ 2열 그리드           │ P08 │
// │ L1-5  │ LoadingView · ErrorView · EmptyView  │ 4상태                │ P01 · P09 │
// │ L1-6  │ OutlinedButton                       │ 선택 → 여러 개 고르기  │ P07 │
// v1(S-1)에서 이어 온 요소 — 번호는 v1 표 그대로 둔다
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
import 'package:provider/provider.dart';

import '../models.dart';
import '../pixel_icon.dart';
import '../theme.dart';
import '../viewmodels/board_view_model.dart';
import '../viewmodels/memo_view_model.dart';
import '../viewmodels/reference_view_model.dart';
import '../widgets.dart';
import 'board_detail_screen.dart';
import 'reference_detail.dart';
import 'save_sheet.dart';
import 'search_result_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  // 목록 · 태그 · 고른 태그는 ViewModel(Provider)에 있다. 여기 setState는 이 화면 안 표시만 다룬다.
  // 선택 모드 · 선택 목록 → 정리 액션바(S1-5) — 이 화면에서만 쓰므로 화면 상태로 둔다
  final Set<String> _selected = {};
  // L1-6 '선택' 버튼으로 들어온 선택 모드 — 길게 누르기를 몰라도 여러 개를 고를 수 있게 (P07)
  bool _selectMode = false;
  bool get _selecting => _selectMode || _selected.isNotEmpty;

  void _endSelect() => setState(() {
        _selectMode = false;
        _selected.clear();
      });

  // STATE: 넓은 화면에서 오른쪽 2단에 보여 줄 레퍼런스
  Reference? _focused;

  final _searchController = TextEditingController();

  // L1-3 종류 칩 — 이 화면 안 표시만 바꾸므로 화면 상태로 둔다
  _Kind _kind = _Kind.all;

  // 다시 시도 — 바꾸기는 ViewModel 메서드로만
  void _reload() => context.read<ReferenceViewModel>().load();

  // S1-2 태그 칩 — 고른 태그도 ViewModel에 둔다
  void _selectTag(String? tag) =>
      context.read<ReferenceViewModel>().selectTag(tag);

  // S1-7 저장 → S-3 저장 시트. 저장하면 ViewModel 목록이 바뀌어 보관함에 바로 보인다
  Future<void> _openSave() => showSaveSheet(context);

  void _toggle(Reference r) {
    setState(() {
      if (!_selected.remove(r.id)) _selected.add(r.id);
    });
  }

  void _openSearch(String keyword) {
    if (keyword.trim().isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => SearchResultScreen(keyword: keyword.trim())),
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
      // 좁은 화면: 그 레퍼런스가 든 보드의 B-2 갤러리를 누른 카드부터 연다. 보드가 없으면 상세로
      final boards = context.read<BoardViewModel>().boards;
      final board = boards.where((b) => b.id == r.boardId).firstOrNull;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => board == null
              ? ReferenceDetailScreen(reference: r)
              : BoardDetailScreen(board: board, initialReferenceId: r.id),
        ),
      );
    }
  }

  // S1-9 보드로 옮기기 시트 — BoardViewModel의 보드 목록에서 고르면 ViewModel이 PATCH로 boardId를 바꾼다
  Future<void> _moveToBoard() async {
    final count = _selected.length;
    final board = await showModalBottomSheet<Board>(
      context: context,
      showDragHandle: true,
      builder: (context) => Builder(
        builder: (context) {
          final boardVm = context.watch<BoardViewModel>();
          if (boardVm.loading) {
            return const SizedBox(
                height: 200, child: LoadingView(label: '보드를 불러오는 중…'));
          }
          if (boardVm.error != null) {
            return SizedBox(
                height: 240, child: ErrorView(onRetry: boardVm.load));
          }
          final boards = boardVm.boards;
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
    try {
      // PATCH /references/:id — boardId만 바뀌고 저장 이유 · 태그는 그대로 남는다
      await context
          .read<ReferenceViewModel>()
          .moveToBoard(_selected.toList(), board.id);
      if (!mounted) return;
      _endSelect();
      showDemoSnackBar(
          context, '$count개를 ‘${board.name}’ 보드로 옮겼어요'); // S1-12 (P01)
    } catch (_) {
      // 실패하면 선택을 그대로 두어 바로 다시 시도할 수 있게 한다 (P09)
      if (mounted) {
        showDemoSnackBar(context, '보드로 옮기지 못했어요. 서버를 확인하고 다시 시도해 주세요.');
      }
    }
  }

  // S1-10 삭제 확인 — 확인 대화상자 후 DELETE, 결과는 SnackBar (P03 · P05)
  Future<void> _delete() async {
    final count = _selected.length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('레퍼런스 $count개를 지울까요?'),
        content: const Text('지운 레퍼런스의 저장 이유와 태그도 함께 사라져요.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('취소')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('지우기')),
        ],
      ),
    );
    if (!mounted || ok != true) return;
    try {
      // DELETE /references/:id — 고른 것마다. ViewModel 목록에서도 빠져 보드 화면에 바로 반영
      final vm = context.read<ReferenceViewModel>();
      for (final id in _selected.toList()) {
        await vm.delete(id);
      }
      if (!mounted) return;
      _endSelect();
      showDemoSnackBar(context, '$count개를 지웠어요');
    } catch (_) {
      // 실패하면 남은 선택을 그대로 두어 다시 시도할 수 있게 (P09)
      if (mounted) {
        setState(() => _selected.removeWhere(
            (id) => !context.read<ReferenceViewModel>().items.any((r) => r.id == id)));
        showDemoSnackBar(context, '지우지 못했어요. 서버를 확인하고 다시 시도해 주세요.');
      }
    }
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
                  onPressed: _endSelect,
                ),
                title: Text('${_selected.length}개 선택'),
              )
            // L1-1 보관함 제목
            : AppBar(
                titleSpacing: 20,
                title: Row(
                  children: [
                    const PixelTile(PixelGlyph.acorn, size: 30),
                    const SizedBox(width: 10),
                    Text('보관함',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700)),
                  ],
                ),
                // L1-6 여러 개 선택 → 정리 액션바(보드로 옮기기 · 삭제)
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: OutlinedButton.icon(
                      onPressed: () => setState(() => _selectMode = true),
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: const Text('선택'),
                    ),
                  ),
                ],
              ),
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
                // 탭 두 화면이 IndexedStack에 함께 있어 기본 Hero 태그가 겹친다 → 화면 이동 때 오류. 태그를 따로 준다
                heroTag: 'fab-save',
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
            onTapOutside: dismissKeyboard, // 바깥 누르면 키보드 닫기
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
          // 태그 목록은 BoardViewModel에서 읽기만 한다
          child: Builder(
            builder: (context) {
              final tags = context.watch<BoardViewModel>().tags;
              final refCount = context.watch<ReferenceViewModel>().items.length;
              final memoCount = context.watch<MemoViewModel>().items.length;
              return ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  // L1-3 종류 칩 — 레퍼런스 · 메모 개수를 같이 보여 준다 (P01)
                  for (final k in _Kind.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        showCheckmark: false,
                        label: Text(switch (k) {
                          _Kind.all => '전체',
                          _Kind.references => '레퍼런스 $refCount',
                          _Kind.memos => '메모 $memoCount',
                        }),
                        selected: _kind == k,
                        onSelected: (_) => setState(() => _kind = k),
                      ),
                    ),
                  if (_kind != _Kind.memos) ...[
                    const Padding(
                      padding: EdgeInsets.fromLTRB(4, 12, 12, 12),
                      child: VerticalDivider(width: 1),
                    ),
                    for (final t in tags)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(t),
                          selected:
                              context.watch<ReferenceViewModel>().tag == t,
                          onSelected: (_) => _selectTag(
                              context.read<ReferenceViewModel>().tag == t
                                  ? null
                                  : t),
                        ),
                      ),
                  ],
                ],
              );
            },
          ),
        ),
        Expanded(
          // ReferenceViewModel 하나를 S-1 · S-4 · S-5가 같이 본다 — 여기서는 읽기만
          child: Builder(
            builder: (context) {
              if (_kind == _Kind.memos) return _memoList();
              final vm = context.watch<ReferenceViewModel>();
              final tag = vm.tag;
              // 전체 보기 · 태그를 고르지 않았을 때만 메모를 섞는다
              final memos = _kind == _Kind.all && tag == null
                  ? context.watch<MemoViewModel>().items
                  : const <Memo>[];
              // S1-6 4상태 — 지금 무슨 일이 일어나는지 항상 화면에 보인다 (P01 · P09)
              // ① 로딩: 응답을 기다리는 중
              if (vm.loading) {
                return const LoadingView(label: '보관함을 불러오는 중…');
              }
              // ② 오류: 서버가 꺼졌거나 응답이 이상함 → 다시 시도
              if (vm.error != null) {
                return ErrorView(onRetry: _reload);
              }
              final items = vm.items;
              // ③ 빈 상태: 성공했지만 0개 → 다음 행동(첫 저장)을 알려 준다
              if (items.isEmpty && memos.isEmpty) {
                return EmptyView(
                  icon: Icons.collections_bookmark_outlined,
                  title:
                      tag == null ? '아직 모은 레퍼런스가 없어요' : '‘$tag’ 태그의 레퍼런스가 없어요',
                  message: '마음에 드는 디자인을 저장하면서 좋은 이유를 남겨 보세요.',
                  actions: [
                    FilledButton.icon(
                      onPressed: () => _openSave(),
                      icon: const Icon(Icons.add),
                      label: const Text('첫 레퍼런스 저장'),
                    ),
                    if (tag != null)
                      OutlinedButton(
                        onPressed: () => _selectTag(null),
                        child: const Text('전체 보기'),
                      ),
                  ],
                );
              }
              // ④ 데이터
              // S1-3 레퍼런스 카드 — 사진만 (P08), 내가 저장한 것만 (추천 · 광고 없음)
              // L1-4 사진 카드 + 메모 카드 — 날짜 순으로 섞는다
              final mixed = <Object>[...items, ...memos]
                ..sort((a, b) => _dateOf(b).compareTo(_dateOf(a)));
              return _grid(mixed.length, (context, i) {
                final item = mixed[i];
                if (item is Memo) return MemoCard(memo: item, index: i);
                final r = item as Reference;
                return ReferenceCard(
                  reference: r,
                  selectionMode: _selecting,
                  selected: _selected.contains(r.id),
                  highlighted: wide && _focused?.id == r.id,
                  onTap: () => _open(r, wide),
                  onLongPress: () => _toggle(r), // S1-4 선택 모드 — P07
                );
              });
            },
          ),
        ),
      ],
    );
  }

  static String _dateOf(Object o) =>
      o is Memo ? o.createdAt : (o as Reference).savedAt;

  Widget _grid(int count, IndexedWidgetBuilder builder) {
    return LayoutBuilder(builder: (context, c) {
      final columns = (c.maxWidth / 220).floor().clamp(2, 5);
      return GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.75,
        ),
        itemCount: count,
        itemBuilder: builder,
      );
    });
  }

  // L1-3 '메모'를 고르면 메모만 — MemoViewModel의 4상태 (L1-5)
  Widget _memoList() {
    final vm = context.watch<MemoViewModel>();
    if (vm.loading) return const LoadingView(label: '메모를 불러오는 중…');
    if (vm.error != null) return ErrorView(onRetry: vm.load);
    if (vm.items.isEmpty) {
      return const EmptyView(
        icon: Icons.sticky_note_2_outlined,
        title: '아직 남긴 메모가 없어요',
        message: '홈 입력창에 떠오른 생각을 적고 ‘메모’로 보내 보세요.',
      );
    }
    return _grid(
        vm.items.length, (context, i) => MemoCard(memo: vm.items[i], index: i));
  }
}

enum _Kind { all, references, memos }

/// L1-4 메모 카드 — 색 종이 위 글. 날짜는 티켓처럼 고정폭 글씨
class MemoCard extends StatelessWidget {
  const MemoCard({super.key, required this.memo, required this.index});

  final Memo memo;
  final int index;

  static const _paper = [
    Color(0xFFFBE3F4),
    Color(0xFFF3F8C9),
    Color(0xFFE3F6F7)
  ];

  @override
  Widget build(BuildContext context) {
    final date = memo.createdAt.length >= 10
        ? memo.createdAt.substring(5, 10).replaceAll('-', '.')
        : '';
    return Semantics(
      label: '메모, $date',
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _paper[index % _paper.length],
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const PixelTile(PixelGlyph.memo, size: 18),
                const SizedBox(width: 6),
                Text('MEMO · $date',
                    style: monoLabel.copyWith(color: SwatchColors.inkMuted)),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Text(memo.text,
                  overflow: TextOverflow.fade,
                  style: const TextStyle(
                      fontSize: 14, height: 1.5, color: SwatchColors.ink)),
            ),
          ],
        ),
      ),
    );
  }
}
