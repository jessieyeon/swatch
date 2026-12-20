// M-2 공유 시트 (다크패턴 예시) — B-2 갤러리 알약의 '공유'에서 아래에서 올라온다.
// 과제 규칙(AGENTS.md 5절): 다크패턴은 이 시트 1곳만, '다크패턴 예시' 표시 + ✕/○ 토글로 정직한 버전과 비교.
// 유형: 특정옵션 사전선택(전자상거래법 6유형) — 내가 고르지 않은 옵션이 미리 켜져 있다.
// 실제 공개 업로드 · 수집은 없다. 실제로 하는 일은 클립보드 복사뿐.
// │ M2-1 │ Container + SegmentedButton │ '다크패턴 예시' 표시 + ✕/○ 토글        │ 과제 규칙 │
// │ M2-2 │ CheckboxListTile × 2        │ 공개 갤러리에도 올리기 · 추천 문구 붙이기 │ ✕ 미리 켜짐 / ○ 꺼짐 │
// │ M2-3 │ Container                   │ ✕ 여기가 다크패턴: … 설명                │ 발표 · 리뷰용 │
// │ M2-4 │ FilledButton                │ 복사하기 → 클립보드 · SnackBar           │ P01 │
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../theme.dart';

/// B2-8 공유 버튼에서 부른다
Future<void> showShareSheet(BuildContext context, Reference reference) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => ShareSheet(reference: reference),
  );
}

class ShareSheet extends StatefulWidget {
  const ShareSheet({super.key, required this.reference});
  final Reference reference;

  @override
  State<ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<ShareSheet> {
  // 이 시트 안 표시만 바꾸는 상태 (setState 허용) — 서버에 아무것도 보내지 않는다
  bool _dark = true; // M2-1 ✕ = 다크패턴, ○ = 정직한 버전
  late bool _public = _dark; // M2-2 ✕면 미리 켜짐
  late bool _promo = _dark;

  void _toggle(bool dark) => setState(() {
        _dark = dark;
        // 토글할 때마다 각 버전의 기본값으로 돌아간다 → 차이가 바로 보인다
        _public = dark;
        _promo = dark;
      });

  Future<void> _copy() async {
    final r = widget.reference;
    final lines = [
      r.title,
      if (r.reason.isNotEmpty) r.reason,
      // 사진첩 사진(data:)은 너무 길어서 링크만 넣는다
      if (r.imageUrl.startsWith('http')) r.imageUrl,
      if (_promo) '스와치에서 모았어요 · 지금 가입하면 보드 3개 무료!',
    ];
    await Clipboard.setData(ClipboardData(text: lines.join('\n')));
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(
      content: Text(_public
          ? '복사했어요 · 공개 갤러리에도 올렸어요 (데모 — 실제로 올리지 않음)'
          : '복사했어요. 메신저에 붙여 넣어 공유하세요.'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    // ✕는 옵션 설명을 작고 흐리게 숨긴다, ○는 또렷하게 보인다
    final hintStyle = _dark
        ? const TextStyle(fontSize: 10, color: Color(0xFFB5B1A8))
        : const TextStyle(fontSize: 13, color: SwatchColors.inkMuted);
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            20, 0, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // M2-1 다크패턴 예시 표시 + ✕/○ 토글
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1EC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: SwatchColors.orange),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: SwatchColors.orange, size: 20),
                      SizedBox(width: 6),
                      Text('다크패턴 예시',
                          style: TextStyle(fontWeight: FontWeight.w700, color: SwatchColors.ink)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '수업 과제용 비교예요. ✕는 ‘특정옵션 사전선택’ 다크패턴, ○는 정직한 버전이에요. '
                    '실제로 공개되거나 수집되는 것은 없어요.',
                    style: TextStyle(fontSize: 12, height: 1.5, color: SwatchColors.inkMuted),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: true, label: Text('✕ 다크패턴')),
                      ButtonSegment(value: false, label: Text('○ 정직한 버전')),
                    ],
                    selected: {_dark},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) => _toggle(s.first),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text('공유하기', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 2),
            Text(widget.reference.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: SwatchColors.inkMuted)),
            const SizedBox(height: 8),
            // M2-2 옵션 — ✕는 미리 켜져 있다
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _public,
              onChanged: (v) => setState(() => _public = v ?? false),
              title: const Text('공개 갤러리에도 올리기'),
              subtitle: Text('켜면 모든 사용자가 이 레퍼런스와 내 코멘트를 볼 수 있어요', style: hintStyle),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _promo,
              onChanged: (v) => setState(() => _promo = v ?? false),
              title: const Text('스와치 추천 문구 붙이기'),
              subtitle: Text('복사한 글 끝에 가입 광고 한 줄이 붙어요', style: hintStyle),
            ),
            // M2-3 무엇이 다크패턴인지 화면에 바로 적는다
            if (_dark)
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F4F4),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  '✕ 여기가 다크패턴: 내가 고르지 않은 ‘공개’ · ‘광고 문구’가 미리 켜져 있고, '
                  '설명은 작고 흐려서 그대로 누르면 공개돼요.',
                  style: TextStyle(fontSize: 12, color: SwatchColors.inkMuted, height: 1.5),
                ),
              ),
            const SizedBox(height: 16),
            // M2-4 복사하기
            FilledButton.icon(
              onPressed: _copy,
              icon: const Icon(Icons.copy, size: 18),
              label: const Text('복사하기'),
            ),
          ],
        ),
      ),
    );
  }
}
