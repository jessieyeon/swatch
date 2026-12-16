// S-5 보드 상세 (쌓기) — GET /references?boardId=
// │ S5-1 │ AppBar                   │ 보드 이름 제목 줄       │ P01 │
// │ S5-2 │ GridView + Card          │ 레퍼런스 카드 (S1-3과 같음) │ P04 · P08 │
// │ S5-3 │ EmptyView + FilledButton │ 빈 보드 안내 + 저장     │ P01 · P09 │
// │ S5-4 │ CircularProgressIndicator · ErrorView │ 불러오는 중 · 실패 │ P01 · P09 │
import 'package:flutter/material.dart';

import '../data/board_repository.dart';
import '../data/reference_repository.dart';
import '../models.dart';
import '../widgets.dart';
import 'reference_detail.dart';
import 'save_sheet.dart';

class BoardDetailScreen extends StatefulWidget {
  const BoardDetailScreen({
    super.key,
    required this.board,
    required this.references,
    required this.boards,
  });
  final Board board;

  // 서버 호출은 Repository로만 (화면은 http를 모른다)
  final ReferenceRepository references;
  final BoardRepository boards;

  @override
  State<BoardDetailScreen> createState() => _BoardDetailScreenState();
}

class _BoardDetailScreenState extends State<BoardDetailScreen> {
  late Future<List<Reference>> _future = widget.references.fetchByBoard(widget.board.id);

  // 다시 시도 — setState 안에서 Future를 돌려주면 오류가 나므로 { } 블록으로 대입만 한다
  void _reload() {
    setState(() {
      _future = widget.references.fetchByBoard(widget.board.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.board.name)),
      body: FutureBuilder<List<Reference>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const LoadingView(label: '보드를 여는 중…');
          }
          if (snap.hasError) {
            return ErrorView(onRetry: _reload);
          }
          final items = snap.data!;
          if (items.isEmpty) {
            return EmptyView(
              icon: Icons.inbox_outlined,
              title: '‘${widget.board.name}’ 보드가 비어 있어요',
              message: '보관함에서 레퍼런스를 길게 눌러 이 보드로 옮기거나, 새로 저장해 보세요.',
              actions: [
                FilledButton.icon(
                  onPressed: () async {
                    final saved = await showSaveSheet(context, widget.references, widget.boards);
                    if (saved != null) _reload();
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('레퍼런스 저장'),
                ),
              ],
            );
          }
          return ReferenceGrid(
            items: items,
            itemBuilder: (context, r) => ReferenceCard(
              reference: r,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ReferenceDetailScreen(reference: r)),
              ),
            ),
          );
        },
      ),
    );
  }
}
