// S-5 보드 상세 (쌓기) — ReferenceViewModel에서 이 보드에 든 레퍼런스만 읽는다
// (보관함에서 옮기거나 저장하면 이 화면에도 바로 반영된다 — Provider 공유 상태)
// │ S5-1 │ AppBar                   │ 보드 이름 제목 줄       │ P01 │
// │ S5-2 │ GridView + Card          │ 레퍼런스 카드 (S1-3과 같음) │ P04 · P08 │
// │ S5-3 │ EmptyView + FilledButton │ 빈 보드 안내 + 저장     │ P01 · P09 │
// │ S5-4 │ CircularProgressIndicator · ErrorView │ 불러오는 중 · 실패 │ P01 · P09 │
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../viewmodels/reference_view_model.dart';
import '../widgets.dart';
import 'reference_detail.dart';
import 'save_sheet.dart';

class BoardDetailScreen extends StatelessWidget {
  const BoardDetailScreen({super.key, required this.board});
  final Board board;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReferenceViewModel>();
    return Scaffold(
      appBar: AppBar(title: Text(board.name)), // S5-1
      body: Builder(
        builder: (context) {
          // S5-4 불러오는 중 · 실패
          if (vm.loading) {
            return const LoadingView(label: '보드를 여는 중…');
          }
          if (vm.error != null) {
            return ErrorView(onRetry: vm.load);
          }
          final items = vm.inBoard(board.id);
          // S5-3 빈 보드 안내 + 저장
          if (items.isEmpty) {
            return EmptyView(
              icon: Icons.inbox_outlined,
              title: '‘${board.name}’ 보드가 비어 있어요',
              message: '보관함에서 레퍼런스를 길게 눌러 이 보드로 옮기거나, 새로 저장해 보세요.',
              actions: [
                FilledButton.icon(
                  onPressed: () => showSaveSheet(context),
                  icon: const Icon(Icons.add),
                  label: const Text('레퍼런스 저장'),
                ),
              ],
            );
          }
          // S5-2 레퍼런스 카드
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
