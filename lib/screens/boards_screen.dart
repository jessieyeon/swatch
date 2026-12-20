// B-1 보드 목록 (탭) — BoardViewModel(보드) + ReferenceViewModel(보드별 개수 · 꽂힌 사진)을 읽는다
// │ B1-1 │ Text + OutlinedButton │ 보드 제목 줄 · 새 보드 (AlertDialog → POST /boards) │ P03 · P07 │
// │ B1-2 │ GridView + 보드 카드  │ 색 타일 위에 레퍼런스 3장이 겹쳐 꽂힌 카드 + 개수   │ P02 · P06 │
// │ B1-3 │ LoadingView · ErrorView · EmptyView │ 4상태                       │ P01 · P09 │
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

  // B1-1 새 보드 만들기 — 이름 · 설명을 입력하면 BoardViewModel이 POST /boards로 만들고 목록에 넣는다
  Future<void> _addBoard() async {
    final name = TextEditingController();
    final description = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('새 보드'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              autofocus: true,
              decoration: const InputDecoration(labelText: '보드 이름', hintText: '예) 졸업 작품 포트폴리오'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: description,
              decoration: const InputDecoration(labelText: '설명 (선택)', hintText: '예) 첫 화면 · 작품 카드 레이아웃'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('취소')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('만들기')),
        ],
      ),
    );
    final boardName = name.text.trim();
    if (!mounted || ok != true || boardName.isEmpty) return;
    try {
      await context.read<BoardViewModel>().createBoard(boardName, description.text.trim()); // POST /boards
      if (!mounted) return;
      showDemoSnackBar(context, '‘$boardName’ 보드를 만들었어요');
    } catch (_) {
      if (mounted) showDemoSnackBar(context, '‘$boardName’ 보드를 만들지 못했어요. 서버를 확인해 주세요.');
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
            itemBuilder: (context, i) => _BoardCard(board: boards[i], index: i),
          );
        });
      },
    );
  }
}

/// B1-2 보드 카드 — 코르크 보드처럼 색 타일 위에 최근 레퍼런스 3장이 비스듬히 꽂혀 있다 (P02)
class _BoardCard extends StatelessWidget {
  const _BoardCard({required this.board, required this.index});
  final Board board;
  final int index;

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
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => BoardDetailScreen(board: board)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: _colors[index % _colors.length],
                  borderRadius: BorderRadius.circular(18),
                ),
                child: LayoutBuilder(builder: (context, c) {
                  final w = c.maxWidth * 0.56;
                  if (photos.isEmpty) {
                    return const Center(child: PixelIcon(PixelGlyph.board, size: 36, color: SwatchColors.violet));
                  }
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      for (var i = photos.length - 1; i >= 0; i--)
                        Transform.translate(
                          offset: Offset((i - 1) * c.maxWidth * 0.16, (i - 1).abs() * 6.0),
                          child: Transform.rotate(
                            angle: _angles[i],
                            child: Container(
                              width: w,
                              height: w * 1.2,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.white, width: 3),
                                boxShadow: const [
                                  BoxShadow(color: Color(0x22000000), blurRadius: 6, offset: Offset(0, 2)),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.network(
                                photos[i],
                                fit: BoxFit.cover,
                                excludeFromSemantics: true,
                                errorBuilder: (_, __, ___) =>
                                    const ColoredBox(color: SwatchColors.line),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                }),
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
                        style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                  // 보드에 든 레퍼런스 개수 — 보관함에서 옮기거나 저장하면 바로 바뀐다 (Provider 공유 상태)
                  Text('${inBoard.length}개', style: monoLabel.copyWith(color: SwatchColors.inkMuted, fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
