// M-4 처음 쓰는 사람 안내 — H-1 오른쪽 위 ? 버튼(H1-7)으로 연다 (사용자 리뷰 A-3)
// │ M4-1 │ Text                    │ 안내 제목                         │ P10 │
// │ M4-2 │ Row(PixelTile + Text) × 4 │ 할 수 있는 일 4가지 (저장 · 보드 · 보관함 · 찾기·메모) │ P06 · P10 │
// │ M4-3 │ FilledButton            │ 알겠어요 (닫기)                    │ P03 │
import 'package:flutter/material.dart';

import '../pixel_icon.dart';
import '../theme.dart';

Future<void> showHelpSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const HelpSheet(),
  );
}

class HelpSheet extends StatelessWidget {
  const HelpSheet({super.key});

  // M4-2 안내 줄 — 앱의 목적(저장)이 먼저 오게 순서를 정했다
  static const _steps = [
    (
      PixelGlyph.acorn,
      '도토리처럼 모아 두기',
      '홈 입력창 아래 저장을 누르고, 사진을 고르고 "왜 좋았는지"를 적으면 보관함에 들어가요.'
    ),
    (
      PixelGlyph.board,
      '보드에서 넘겨 보기',
      '보드를 누르면 갤러리로 넘겨 봐요. 카드를 누르거나 뒤집기를 누르면 내 코멘트 · 출처 · 저장한 날이 보여요.'
    ),
    (PixelGlyph.pin, '보관함에서 정리하기', '제목 옆 선택을 누르고 여러 개를 골라 다른 보드로 옮기거나 지워요.'),
    (
      PixelGlyph.find,
      '찾기 · 메모',
      '"핑크색 포스터 뭐 있었지?"처럼 물으면 찾아 주고, 떠오른 생각은 메모로 남겨요. AI가 먼저 골라 주지만 칩으로 바꿀 수 있어요.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // M4-1 안내 제목
            Text('스와치는 이렇게 써요',
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('마음에 든 디자인을 이유와 함께 모아 두는 앱이에요.',
                style: text.bodyMedium?.copyWith(color: SwatchColors.inkMuted)),
            const SizedBox(height: 20),
            for (final (glyph, title, body) in _steps) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PixelTile(glyph, size: 36),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: text.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(body, style: text.bodyMedium),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            const SizedBox(height: 4),
            // M4-3 닫기
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('알겠어요'),
            ),
          ],
        ),
      ),
    );
  }
}
