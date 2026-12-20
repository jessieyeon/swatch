// B-2 보드 갤러리 (쌓기) — 보드 안 레퍼런스를 티켓 카드로 한 장씩 넘겨 본다 (피그마 3번).
// 흑백 UI(monoTheme): 회색 바탕 · 흰 카드 · 검정 글씨. 색은 레퍼런스 이미지에만 남는다 (P08).
// ReferenceViewModel에서 이 보드에 든 레퍼런스만 읽는다 — 보관함에서 옮기거나 저장하면 바로 반영 (Provider 공유 상태)
// │ B2-1 │ Row(알약)                │ 뒤로 · 썸네일 · 제목 · 보드 이름 · n/전체 │ P01 │
// │ B2-2 │ PageView + TicketCard    │ 그림(원본 비율, 위) + 내 코멘트 3줄 · 날짜(아래) │ P06 │
// │ B2-3 │ TicketCard 뒷면          │ 전체 코멘트 · 태그 · 출처 · 저장한 날   │ P06 │
// │ B2-4 │ IconButton × 2           │ 이전 · 다음 (밀어서도 넘김)            │ P07 │
// │ B2-5 │ 독(썸네일 + 뒤집기)        │ 건너뛰기 · 뒤집기                      │ P06 · P07 │
// │ B2-6 │ IconButton(삭제)          │ 확인 창 → DELETE, 같은 크기 버튼(정직한 계층) │ P01 │
// │ B2-8 │ IconButton(공유)          │ 제목 · 코멘트 · 링크를 클립보드에 복사  │ P01 │
// │ B2-7 │ LoadingView · ErrorView · EmptyView │ 4상태                     │ P01 · P09 │
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../theme.dart';
import '../viewmodels/reference_view_model.dart';
import '../widgets.dart';
import 'save_sheet.dart';

class BoardDetailScreen extends StatelessWidget {
  const BoardDetailScreen({super.key, required this.board, this.initialReferenceId});
  final Board board;

  /// L-1 보관함에서 누른 카드부터 보여 줄 때
  final String? initialReferenceId;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReferenceViewModel>();
    return Theme(
      data: monoTheme,
      child: Builder(builder: (context) {
        Widget body;
        // B2-7 로딩 · 오류 · 빈 · 데이터
        if (vm.loading) {
          body = const LoadingView(label: '보드를 여는 중…');
        } else if (vm.error != null) {
          body = ErrorView(onRetry: vm.load);
        } else {
          final items = vm.inBoard(board.id);
          if (items.isEmpty) {
            body = EmptyView(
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
          } else {
            final start = items.indexWhere((r) => r.id == initialReferenceId);
            return _Gallery(board: board, items: items, initialIndex: start < 0 ? 0 : start);
          }
        }
        return Scaffold(appBar: AppBar(title: Text(board.name)), body: body);
      }),
    );
  }
}

class _Gallery extends StatefulWidget {
  const _Gallery({required this.board, required this.items, required this.initialIndex});
  final Board board;
  final List<Reference> items;
  final int initialIndex;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  // 화면 안 표시만 바꾸는 상태 — 지금 몇 번째 카드인지 · 뒤집혔는지
  late final PageController _pages = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;
  bool _flipped = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Duration get _motion => MediaQuery.of(context).disableAnimations
      ? Duration.zero
      : const Duration(milliseconds: 320);

  void _go(int i) {
    if (i < 0 || i >= widget.items.length) return;
    if (_motion == Duration.zero) {
      _pages.jumpToPage(i);
    } else {
      _pages.animateToPage(i, duration: _motion, curve: Curves.easeOutCubic);
    }
  }

  /// B2-8 공유 — 패키지 없이 클립보드로 복사한다 (폰 공유 창은 share_plus 필요 · 은서 확인 전)
  Future<void> _share(Reference r) async {
    final lines = [
      r.title,
      if (r.reason.isNotEmpty) r.reason,
      // 사진첩 사진(data:)은 너무 길어서 링크만 넣는다
      if (r.imageUrl.startsWith('http')) r.imageUrl,
      '— 스와치에서 공유',
    ];
    await Clipboard.setData(ClipboardData(text: lines.join('\n')));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('복사했어요. 메신저에 붙여 넣어 공유하세요.')));
  }

  /// B2-6 확인 창 — 되돌릴 수 없어서 한 번 묻는다. 취소 · 삭제 버튼은 같은 크기(정직한 버전).
  Future<void> _confirmDelete(Reference r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('이 레퍼런스를 지울까요?'),
        content: Text('‘${r.title}’이(가) 보드와 보관함에서 모두 사라져요.'),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<ReferenceViewModel>().delete(r.id);
      messenger.showSnackBar(const SnackBar(content: Text('삭제했어요')));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('삭제하지 못했어요. 잠시 뒤 다시 시도해 주세요.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    // 옮기기 등으로 목록이 줄었을 때 범위를 벗어나지 않게
    final index = _index.clamp(0, items.length - 1);
    final current = items[index];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // B2-1 알약 — 지금 어느 보드의 몇 번째인지 (P01)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: Container(
                padding: const EdgeInsets.fromLTRB(4, 4, 14, 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: SwatchColors.monoLine),
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: '뒤로',
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.arrow_back),
                    ),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: SizedBox.square(
                        dimension: 30,
                        child: RefImage(url: current.imageUrl, fit: BoxFit.cover),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(current.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                          Text(widget.board.name.toUpperCase(),
                              maxLines: 1, overflow: TextOverflow.ellipsis, style: monoLabel),
                        ],
                      ),
                    ),
                    Text('${index + 1} / ${items.length}',
                        style: monoLabel.copyWith(fontSize: 12, color: SwatchColors.ink)),
                    // B2-8 공유 — 지금 보는 카드
                    IconButton(
                      tooltip: '공유',
                      onPressed: () => _share(current),
                      icon: const Icon(Icons.ios_share),
                    ),
                    // B2-6 삭제 — 지금 보는 카드
                    IconButton(
                      tooltip: '삭제',
                      onPressed: () => _confirmDelete(current),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              ),
            ),
            // B2-2 티켓 카드 — 밀어서 넘긴다
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: items.length,
                onPageChanged: (i) => setState(() {
                  _index = i;
                  _flipped = false; // 새 카드는 앞면부터
                }),
                itemBuilder: (context, i) => Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: TicketCard(
                        reference: items[i],
                        flipped: i == index && _flipped,
                        duration: _motion,
                        onTap: () => setState(() => _flipped = !_flipped),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // B2-4 이전 · 다음 + B2-5 독(썸네일 · 뒤집기)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
              child: Row(
                children: [
                  IconButton(
                    tooltip: '이전',
                    onPressed: index > 0 ? () => _go(index - 1) : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 6),
                        itemBuilder: (context, i) => Semantics(
                          button: true,
                          selected: i == index,
                          label: '${i + 1}번째 ${items[i].title}',
                          child: GestureDetector(
                            onTap: () => _go(i),
                            child: AnimatedContainer(
                              duration: _motion,
                              width: i == index ? 44 : 36,
                              margin: EdgeInsets.symmetric(vertical: i == index ? 0 : 4),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: i == index ? SwatchColors.ink : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: RefImage(url: items[i].imageUrl, fit: BoxFit.cover),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: '다음',
                    onPressed: index < items.length - 1 ? () => _go(index + 1) : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                  const SizedBox(width: 4),
                  FilledButton.icon(
                    onPressed: () => setState(() => _flipped = !_flipped),
                    icon: const Icon(Icons.flip, size: 18),
                    label: Text(_flipped ? '앞면' : '뒤집기'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// B2-2 · B2-3 티켓 카드 — 앞면은 그림 + 코멘트 3줄, 뒷면은 전체 코멘트 · 태그 · 출처
class TicketCard extends StatelessWidget {
  const TicketCard({
    super.key,
    required this.reference,
    required this.flipped,
    required this.duration,
    required this.onTap,
  });

  final Reference reference;
  final bool flipped;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // 왜 움직이나: 카드가 세로축으로 돌아 앞(그림)과 뒤(코멘트)가 같은 카드임을 보인다.
    // Reduce Motion이면 duration이 0이라 돌지 않고 바로 뒷면이 된다.
    return TweenAnimationBuilder<double>(
      tween: Tween(end: flipped ? math.pi : 0),
      duration: duration,
      curve: Curves.easeInOutCubic,
      builder: (context, angle, _) {
        final showBack = angle > math.pi / 2;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012) // 원근감
            ..rotateY(angle),
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: SwatchColors.monoLine),
              ),
              clipBehavior: Clip.antiAlias,
              child: showBack
                  // 뒷면 글자가 거울처럼 뒤집혀 보이지 않게 한 번 더 돌린다
                  ? Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.rotationY(math.pi),
                      child: _Back(reference: reference),
                    )
                  : _Front(reference: reference),
            ),
          ),
        );
      },
    );
  }
}

String _dotDate(String iso) => iso.length >= 10 ? iso.substring(0, 10).replaceAll('-', '.') : iso;

class _Front extends StatelessWidget {
  const _Front({required this.reference});
  final Reference reference;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 그림 — 원본 비율 그대로(contain), 잘리지 않게
        Expanded(
          child: Container(
            color: const Color(0xFFF7F7F7),
            padding: const EdgeInsets.all(12),
            child: RefImage(
              url: reference.imageUrl,
              fit: BoxFit.contain,
              semanticLabel: reference.title,
            ),
          ),
        ),
        // 티켓 절취선
        const _Perforation(),
        // 내 코멘트(저장 이유) 3줄 + 날짜
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                reference.reason,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, height: 1.55, color: SwatchColors.ink),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text('SAVED ${_dotDate(reference.savedAt)}', style: monoLabel),
                  const Spacer(),
                  Text(reference.source.toUpperCase(), style: monoLabel),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Back extends StatelessWidget {
  const _Back({required this.reference});
  final Reference reference;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('MY NOTE', style: monoLabel.copyWith(fontSize: 11)),
        const SizedBox(height: 6),
        Text(reference.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        Text(reference.reason, style: const TextStyle(fontSize: 14, height: 1.65)),
        const SizedBox(height: 16),
        if (reference.tags.isNotEmpty)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final t in reference.tags)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: SwatchColors.ink),
                  ),
                  child: Text('#$t', style: const TextStyle(fontSize: 12)),
                ),
            ],
          ),
        const SizedBox(height: 16),
        const Divider(),
        _row('출처', reference.source.isEmpty ? '—' : reference.source),
        _row('저장한 날', _dotDate(reference.savedAt)),
        if (reference.types.isNotEmpty) _row('유형', reference.types.join(' · ')),
      ],
    );
  }

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            SizedBox(width: 72, child: Text(k, style: monoLabel.copyWith(fontSize: 11))),
            Expanded(child: Text(v, style: const TextStyle(fontSize: 14))),
          ],
        ),
      );
}

/// 티켓 절취선 — 점선
class _Perforation extends StatelessWidget {
  const _Perforation();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 1,
      child: LayoutBuilder(builder: (context, c) {
        final n = (c.maxWidth / 8).floor();
        return Row(
          children: [
            for (var i = 0; i < n; i++)
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  color: i.isEven ? SwatchColors.monoLine : Colors.transparent,
                ),
              ),
          ],
        );
      }),
    );
  }
}
