// S-4 보드 목록 (탭) — BoardViewModel(보드) + ReferenceViewModel(보드별 개수)를 읽는다
// │ S4-1 │ AppBar          │ 보드 제목 줄    │ P04 │
// │ S4-2 │ GridView + Card │ 보드 카드 (2열 · 정사각형 커버 · 레퍼런스 개수) │ P02 · P06 │
// │ S4-3 │ CircularProgressIndicator · ErrorView · EmptyView │ 4상태 │ P01 · P09 │
// │ S4-4 │ FloatingActionButton + AlertDialog │ 새 보드 만들기 (POST /boards) │ P03 · P07 │
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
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

  // S4-4 새 보드 만들기 — 이름 · 설명을 입력하면 BoardViewModel이 POST /boards로 만들고 목록에 넣는다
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
      appBar: AppBar(title: const Text('보드')),
      // S4-4 새 보드 만들기
      floatingActionButton: FloatingActionButton.extended(
        // 탭 두 화면이 IndexedStack에 함께 있어 기본 Hero 태그가 겹친다 → 화면 이동 때 오류. 태그를 따로 준다
        heroTag: 'fab-new-board',
        onPressed: _addBoard,
        icon: const Icon(Icons.add),
        label: const Text('새 보드'),
      ),
      body: Builder(
        builder: (context) {
          final vm = context.watch<BoardViewModel>();
          // S4-3 로딩 · 오류 · 빈 · 데이터 (P01 · P09)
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
          // S4-2 보드 카드 — 2열 고정, 커버는 정사각형
          return LayoutBuilder(builder: (context, c) {
            const gap = 12.0;
            final cardWidth = (c.maxWidth - 16 * 2 - gap) / 2;
            return GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96), // FAB에 가리지 않게
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: gap,
                mainAxisExtent: cardWidth + 68, // 정사각형 커버 + 이름 · 설명 두 줄
              ),
              itemCount: boards.length,
              itemBuilder: (context, i) => _BoardCard(board: boards[i]),
            );
          });
        },
      ),
    );
  }
}

class _BoardCard extends StatelessWidget {
  const _BoardCard({required this.board});
  final Board board;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => BoardDetailScreen(board: board)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1, // 정사각형 커버
              child: board.coverUrl.isEmpty
                  ? ColoredBox(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      child: const Icon(Icons.dashboard_outlined),
                    )
                  : Image.network(
                      board.coverUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const ColoredBox(color: Colors.black12),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(board.name, style: t.titleSmall),
                  // 보드에 든 레퍼런스 개수 — 보관함에서 옮기거나 저장하면 바로 바뀐다 (Provider 공유 상태)
                  Text(
                      '${context.watch<ReferenceViewModel>().countInBoard(board.id)}개'
                      '${board.description.isEmpty ? '' : ' · ${board.description}'}',
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: t.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
