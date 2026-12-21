// H-1 홈 — 탭 첫 화면. 가운데 질문 하나 + 입력창 하나에서 찾기 · 저장 · 메모를 한다 (피그마 2번 UX).
// │ H1-1 │ PixelTile × 5               │ 브랜드 타일                        │ —         │
// │ H1-2 │ Text                        │ 질문 제목                          │ P08       │
// │ H1-3 │ TextField                   │ 입력창                             │ P07       │
// │ H1-4 │ IconButton(+) + ChoiceChip  │ + 옵션(찾기 · 저장 · 메모), 평소 숨김 │ P08       │
// │ H1-5 │ Text + AI 표시              │ 결정 AI가 고른 모드 안내            │ P01 · P03 │
// │ H1-6 │ IconButton                  │ 보내기                             │ P01       │
// │ H1-7 │ IconButton(?)               │ 처음 쓰는 사람 안내 → M-4           │ P10       │
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../pixel_icon.dart';
import '../theme.dart';
import '../viewmodels/home_view_model.dart';
import '../viewmodels/memo_view_model.dart';
import '../widgets.dart';
import 'help_sheet.dart';
import 'save_sheet.dart';
import 'search_result_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // 입력창 글자는 TextField가 갖고, 같은 값을 HomeViewModel에도 알려 AI가 모드를 고르게 한다
  final _input = TextEditingController();
  bool _sending = false; // 메모 POST 중 두 번 보내지 않게

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  // H1-6 보내기 — 고른(또는 AI가 고른) 모드로 실행
  Future<void> _send() async {
    final home = context.read<HomeViewModel>();
    final text = home.text.trim();
    switch (home.mode) {
      case HomeMode.find:
        await Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => SearchResultScreen(keyword: text), // H-2 찾은 레퍼런스
        ));
      case HomeMode.save:
        final saved = await showSaveSheet(context, initialText: text); // M-1 저장 시트
        if (saved == null) return; // 취소하면 입력을 그대로 둔다
      case HomeMode.memo:
        setState(() => _sending = true);
        try {
          await context.read<MemoViewModel>().add(text); // M-3 POST /memos
          if (mounted) showDemoSnackBar(context, '메모를 보관함에 남겼어요');
        } catch (_) {
          if (mounted) showDemoSnackBar(context, '메모를 남기지 못했어요. 서버가 켜져 있는지 확인해 주세요.');
          if (mounted) setState(() => _sending = false);
          return; // 실패하면 글을 지우지 않는다 (P09)
        }
        if (mounted) setState(() => _sending = false);
      case null:
        return;
    }
    if (!mounted) return;
    _input.clear();
    home.clear();
  }

  @override
  Widget build(BuildContext context) {
    final home = context.watch<HomeViewModel>();
    return Scaffold(
      // H1-7 ? — 처음 쓰는 사람이 + · 뒤집기 · 선택을 몰라서 (사용자 리뷰 A-3). 제목 없이 버튼만
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
        actions: [
          IconButton(
            tooltip: '사용 안내',
            onPressed: () => showHelpSheet(context),
            icon: const Icon(Icons.help_outline),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  // H1-1 브랜드 타일 — 1번 레퍼런스처럼 색 다양한 픽셀 아이콘
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      PixelTile(PixelGlyph.acorn, size: 46),
                      SizedBox(width: 8),
                      PixelTile(PixelGlyph.find, size: 46),
                      SizedBox(width: 8),
                      PixelTile(PixelGlyph.memo, size: 46),
                      SizedBox(width: 8),
                      PixelTile(PixelGlyph.board, size: 46),
                      SizedBox(width: 8),
                      PixelTile(PixelGlyph.pin, size: 46),
                    ],
                  ),
                  const SizedBox(height: 28),
                  // H1-2 질문 제목 — 저장이 먼저 떠오르게 '모으기'로 (사용자 리뷰 A-2)
                  Text(
                    '오늘은 어떤 레퍼런스를 모을까요?',
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.5),
                  ),
                  const SizedBox(height: 24),
                  _Composer(
                    controller: _input,
                    home: home,
                    sending: _sending,
                    onSend: _send,
                  ),
                  const SizedBox(height: 12),
                  _AiHint(home: home),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// H1-3 입력창 + H1-4 + 옵션 + H1-6 보내기
class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.home,
    required this.sending,
    required this.onSend,
  });

  final TextEditingController controller;
  final HomeViewModel home;
  final bool sending;
  final VoidCallback onSend;

  static const _hints = {
    null: '핑크색 레퍼런스 찾아줘.',
    HomeMode.find: '예) 따뜻한 색인데 질감 있는 포스터 뭐 있었지?',
    HomeMode.save: '저장할 링크나 저장 이유를 적어 보세요 (사진은 다음 화면에서)',
    HomeMode.memo: '떠오른 생각을 그냥 적어 두세요',
  };

  @override
  Widget build(BuildContext context) {
    final vm = context.read<HomeViewModel>();
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: SwatchColors.lineStrong),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            onTapOutside: dismissKeyboard, // 바깥 누르면 키보드 닫기
            controller: controller,
            minLines: 2,
            maxLines: 6,
            onChanged: vm.setText,
            textInputAction: TextInputAction.newline,
            decoration: InputDecoration(
              hintText: _hints[home.userPicked ? home.mode : null],
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
          Row(
            children: [
              // H1-4 + — 눌러야 찾기 · 저장 · 메모 칩이 보인다
              IconButton(
                tooltip: home.optionsOpen ? '옵션 닫기' : '옵션 열기',
                onPressed: vm.toggleOptions,
                icon: AnimatedRotation(
                  // 왜 움직이나: +가 ✕로 돌아가 '열림'을 알린다. Reduce Motion이면 바로 바뀐다.
                  turns: home.optionsOpen ? 0.125 : 0,
                  duration: MediaQuery.of(context).disableAnimations
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  child: const Icon(Icons.add),
                ),
                style: IconButton.styleFrom(
                  side: const BorderSide(color: SwatchColors.lineStrong),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: home.optionsOpen
                    ? Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final m in HomeMode.values)
                            ChoiceChip(
                              label: Text(m.label),
                              selected: home.userPicked && home.mode == m,
                              showCheckmark: false,
                              onSelected: (_) => vm.pick(m),
                            ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
              // H1-6 보내기
              IconButton.filled(
                tooltip: home.mode == null ? '보내기' : '${home.mode!.label}로 보내기',
                onPressed: home.canSend && !sending ? onSend : null,
                icon: sending
                    ? const SizedBox.square(
                        dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.arrow_upward),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// H1-5 AI 안내 줄 — 결정 AI가 고른 모드를 보여 주고, 사용자가 바꿀 수 있음을 알린다
class _AiHint extends StatelessWidget {
  const _AiHint({required this.home});

  final HomeViewModel home;

  @override
  Widget build(BuildContext context) {
    final String? message;
    var ai = false;
    if (home.userPicked) {
      message = '‘${home.mode!.label}’로 보낼게요. 칩을 한 번 더 누르면 AI에게 맡겨요.';
    } else if (home.thinking) {
      ai = true;
      message = 'AI가 고르는 중…';
    } else if (home.aiMode != null) {
      ai = true;
      // 지금 AI는 준비된 답이라는 것을 숨기지 않는다 (발표 · 리뷰에서도 같은 설명)
      message = '‘${home.aiMode!.label}’ 같아요 (준비된 답). 다르면 + 를 눌러 바꿔 주세요.';
    } else {
      // 아무것도 안 적었을 땐 안내를 숨긴다 (은서 검사: 홈 글자 줄이기). 높이는 남겨 흔들림 방지
      message = null;
    }
    if (message == null) return const SizedBox(height: 18);
    return Semantics(
      liveRegion: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (ai) ...[const AiBadge(), const SizedBox(width: 6)],
          Flexible(
            child: Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: SwatchColors.inkMuted, fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
