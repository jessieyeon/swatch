// B-1 보드 목록 (탭) — BoardViewModel(보드) + ReferenceViewModel(보드별 개수 · 꽂힌 사진)을 읽는다
// │ B1-1 │ Text + OutlinedButton │ 보드 제목 줄 · 새 보드 (AlertDialog → POST /boards) │ P03 · P07 │
// │ B1-2 │ GridView + 보드 카드  │ 색 타일 위에 레퍼런스 3장이 겹쳐 꽂힌 카드 + 개수   │ P02 · P06 │
// │ B1-3 │ LoadingView · ErrorView · EmptyView │ 4상태                       │ P01 · P09 │
// │ B1-4 │ TextButton(편집) + 카드 위 ✎ · 🗑 │ 이름 · 설명 바꾸기(PATCH) · 보드 삭제(DELETE) │ P03 · P05 │
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../pixel_icon.dart';
import '../theme.dart';
import '../viewmodels/board_view_model.dart';
import '../viewmodels/reference_view_model.dart';
import '../widgets.dart';
import 'board_detail_screen.dart';

class BoardsScreen extends StatefulWidget {
  const BoardsScreen({super.key});

  @override
  State<BoardsScreen> createState() => _BoardsScreenState();
}

class _BoardsScreenState extends State<BoardsScreen> {
  // 다시 시도 — 바꾸기는 ViewModel 메서드로만
  void _reload() => context.read<BoardViewModel>().load();

  // B1-4 편집 모드 — 이 화면 안 표시만 바꾸는 상태
  bool _editing = false;

  /// 보드 이름 · 설명 입력 창 — 새 보드(B1-1)와 편집(B1-4)이 같이 쓴다. 취소면 null
  Future<(String, String)?> _boardDialog({Board? board}) async {
    final name = TextEditingController(text: board?.name);
    final description = TextEditingController(text: board?.description);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(board == null ? '새 보드' : '보드 편집'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              onTapOutside: dismissKeyboard, // 바깥 누르면 키보드 닫기
              controller: name,
              autofocus: true,
              decoration: const InputDecoration(
                  labelText: '보드 이름', hintText: '예) 졸업 작품 포트폴리오'),
            ),
            const SizedBox(height: 12),
            TextField(
              onTapOutside: dismissKeyboard, // 바깥 누르면 키보드 닫기
              controller: description,
              decoration: const InputDecoration(
                  labelText: '설명 (선택)', hintText: '예) 첫 화면 · 작품 카드 레이아웃'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('취소')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(board == null ? '만들기' : '저장')),
        ],
      ),
    );
    final boardName = name.text.trim();
    if (ok != true || boardName.isEmpty) return null;
    return (boardName, description.text.trim());
  }

  // B1-1 새 보드 만들기 — BoardViewModel이 POST /boards로 만들고 목록에 넣는다
  Future<void> _addBoard() async {
    final input = await _boardDialog();
    if (!mounted || input == null) return;
    final (boardName, description) = input;
    try {
      await context
          .read<BoardViewModel>()
          .createBoard(boardName, description); // POST /boards
      if (!mounted) return;
      showDemoSnackBar(context, '‘$boardName’ 보드를 만들었어요');
    } catch (_) {
      if (mounted) {
        showDemoSnackBar(context, '‘$boardName’ 보드를 만들지 못했어요. 서버를 확인해 주세요.');
      }
    }
  }

  // B1-4 보드 편집 — PATCH /boards/<id>
  Future<void> _editBoard(Board board) async {
    final input = await _boardDialog(board: board);
    if (!mounted || input == null) return;
    final (boardName, description) = input;
    try {
      await context
          .read<BoardViewModel>()
          .updateBoard(board.id, boardName, description);
      if (!mounted) return;
      showDemoSnackBar(context, '‘$boardName’(으)로 바꿨어요');
    } catch (_) {
      if (mounted) showDemoSnackBar(context, '보드를 바꾸지 못했어요. 서버를 확인해 주세요.');
    }
  }

  // B1-4 보드 삭제 — 확인 후 DELETE /boards/<id>. 든 레퍼런스는 지우지 않는다
  Future<void> _deleteBoard(Board board) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('‘${board.name}’ 보드를 지울까요?'),
        content: const Text('보드만 사라지고, 안에 있던 레퍼런스는 보관함에 남아요.'),
        actions: [
          OutlinedButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('취소')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('보드 삭제')),
        ],
      ),
    );
    if (!mounted || ok != true) return;
    try {
      await context.read<BoardViewModel>().deleteBoard(board.id);
      if (!mounted) return;
      showDemoSnackBar(context, '‘${board.name}’ 보드를 지웠어요');
    } catch (_) {
      if (mounted) showDemoSnackBar(context, '보드를 지우지 못했어요. 서버를 확인해 주세요.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // B1-1 보드 제목 줄 · 새 보드
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
              child: Row(
                children: [
                  const PixelTile(PixelGlyph.board, size: 30),
                  const SizedBox(width: 10),
                  Text('보드',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const Spacer(),
                  // B1-4 편집 ↔ 완료
                  TextButton(
                    onPressed: () => setState(() => _editing = !_editing),
                    child: Text(_editing ? '완료' : '편집'),
                  ),
                  const SizedBox(width: 4),
                  OutlinedButton.icon(
                    onPressed: _addBoard,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('새 보드'),
                  ),
                ],
              ),
            ),
            Expanded(child: _body()),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    return Builder(
      builder: (context) {
        final vm = context.watch<BoardViewModel>();
        // B1-3 로딩 · 오류 · 빈 · 데이터 (P01 · P09)
        if (vm.loading) {
          return const LoadingView(label: '보드를 불러오는 중…');
        }
        if (vm.error != null) {
          return ErrorView(onRetry: _reload);
        }
        final boards = vm.boards;
        if (boards.isEmpty) {
          return const EmptyView(
            icon: Icons.dashboard_outlined,
            title: '아직 만든 보드가 없어요',
            message: '프로젝트별로 보드를 만들어 레퍼런스를 묶어 보세요.',
          );
        }
        // B1-2 보드 카드 — 창 너비에 맞춰 2~4열
        return LayoutBuilder(builder: (context, c) {
          final columns = (c.maxWidth / 220).floor().clamp(2, 4);
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: 16,
              crossAxisSpacing: 12,
              childAspectRatio: 0.78,
            ),
            itemCount: boards.length,
            itemBuilder: (context, i) => _BoardCard(
              board: boards[i],
              index: i,
              editing: _editing,
              onEdit: () => _editBoard(boards[i]),
              onDelete: () => _deleteBoard(boards[i]),
            ),
          );
        });
      },
    );
  }
}

/// B1-2 보드 카드 — 코르크 보드처럼 색 타일 위에 최근 레퍼런스 3장이 비스듬히 꽂혀 있다 (P02)
class _BoardCard extends StatelessWidget {
  const _BoardCard({
    required this.board,
    required this.index,
    required this.editing,
    required this.onEdit,
    required this.onDelete,
  });
  final Board board;
  final int index;
  final bool editing;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  // 보드마다 돌아가며 쓰는 타일 색 (픽셀 아이콘 5색)
  static const _colors = [
    SwatchColors.sky,
    SwatchColors.lime,
    SwatchColors.pink,
    Color(0xFFFFD9C7), // 주황을 옅게 — 사진이 잘 보이게
  ];
  static const _angles = [-0.08, 0.05, -0.02];

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final refs = context.watch<ReferenceViewModel>();
    final inBoard = refs.inBoard(board.id);
    // 꽂을 사진: 보드의 최근 3장, 없으면 커버 한 장
    final photos = [
      for (final r in inBoard.take(3)) r.imageUrl,
      if (inBoard.isEmpty && board.coverUrl.isNotEmpty) board.coverUrl,
    ];
    return Semantics(
      button: true,
      label: '${board.name} 보드, 레퍼런스 ${inBoard.length}개',
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        // 편집 중에는 카드를 눌러도 이름 바꾸기
        onTap: editing
            ? onEdit
            : () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => BoardDetailScreen(board: board)),
                ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: _colors[index % _colors.length],
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: LayoutBuilder(builder: (context, c) {
                      final w = c.maxWidth * 0.56;
                      if (photos.isEmpty) {
                        return const Center(
                            child: PixelIcon(PixelGlyph.board,
                                size: 36, color: SwatchColors.violet));
                      }
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          for (var i = photos.length - 1; i >= 0; i--)
                            Transform.translate(
                              offset: Offset((i - 1) * c.maxWidth * 0.16,
                                  (i - 1).abs() * 6.0),
                              child: Transform.rotate(
                                angle: _angles[i],
                                child: Container(
                                  width: w,
                                  height: w * 1.2,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                        color: Colors.white, width: 3),
                                    boxShadow: const [
                                      BoxShadow(
                                          color: Color(0x22000000),
                                          blurRadius: 6,
                                          offset: Offset(0, 2)),
                                    ],
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: RefImage(url: photos[i]),
                                ),
                              ),
                            ),
                        ],
                      );
                    }),
                  ),
                  // B1-4 편집 중에만 보이는 이름 바꾸기 · 삭제 버튼
                  if (editing)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Row(
                        children: [
                          IconButton.filledTonal(
                            tooltip: '${board.name} 이름 바꾸기',
                            onPressed: onEdit,
                            icon: const Icon(Icons.edit_outlined, size: 18),
                          ),
                          IconButton.filledTonal(
                            tooltip: '${board.name} 삭제',
                            onPressed: onDelete,
                            icon: const Icon(Icons.delete_outline, size: 18),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(board.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                  // 보드에 든 레퍼런스 개수 — 보관함에서 옮기거나 저장하면 바로 바뀐다 (Provider 공유 상태)
                  Text('${inBoard.length}개',
                      style: monoLabel.copyWith(
                          color: SwatchColors.inkMuted, fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
