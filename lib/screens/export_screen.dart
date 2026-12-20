// L-2 내보내기 (다크패턴 예시) — 쌓기, L-1 '내보내기'에서 들어온다.
// 과제 규칙(AGENTS.md 5절): 다크패턴은 이 화면 1곳만, '다크패턴 예시' 표시 + ✕/○ 토글로 정직한 버전과 비교.
// 실제 파일 생성 · 결제 · 설문 수집은 없다 (설문 답은 어디에도 보내지 않는다).
// │ L2-1 │ Container + SegmentedButton │ '다크패턴 예시' 표시 + ✕/○ 토글           │ 과제 규칙 │
// │ L2-2 │ ✕ 4단계                     │ 죄책감 문구 · 필수 설문 · 7일 대기 · 끝   │ 취소 · 탈퇴 방해 (+ 잘못된 계층구조) │
// │ L2-3 │ ○ 한 화면                   │ 형식 고르고 바로 내보내기                 │ P03 사용자 통제와 자유 │
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme.dart';
import '../viewmodels/memo_view_model.dart';
import '../viewmodels/reference_view_model.dart';
import '../widgets.dart';

class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  // 이 화면 안 표시만 바꾸는 상태 (setState 허용) — 서버에 아무것도 보내지 않는다
  bool _dark = true; // L2-1 ✕ = 다크패턴, ○ = 정직한 버전
  int _step = 0; // ✕ 단계 0~3
  String _format = 'zip';
  String? _reason; // ✕ 필수 설문 답 (수집하지 않음)

  void _toggle(bool dark) => setState(() {
        _dark = dark;
        _step = 0;
        _reason = null;
      });

  @override
  Widget build(BuildContext context) {
    final refs = context.watch<ReferenceViewModel>().items.length;
    final memos = context.watch<MemoViewModel>().items.length;
    return Scaffold(
      appBar: AppBar(title: const Text('내보내기')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          // L2-1 다크패턴 예시 표시 + ✕/○ 토글
          Container(
            padding: const EdgeInsets.all(14),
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
                  '수업 과제용 비교 화면이에요. ✕는 ‘취소 · 탈퇴 방해’ 다크패턴, ○는 정직한 버전이에요. '
                  '실제 파일 · 결제 · 설문 수집은 없어요.',
                  style: TextStyle(fontSize: 13, height: 1.5, color: SwatchColors.inkMuted),
                ),
                const SizedBox(height: 10),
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
          const SizedBox(height: 20),
          if (_dark) _darkFlow(refs, memos) else _honest(refs, memos),
        ],
      ),
    );
  }

  // ── L2-3 ○ 정직한 버전: 한 화면에서 고르고 바로 내보낸다 ──
  Widget _honest(int refs, int memos) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('레퍼런스 $refs개 · 메모 $memos개를 내보내요',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        const Text('내보내도 스와치의 보관함은 그대로 남아요.',
            style: TextStyle(color: SwatchColors.inkMuted)),
        const SizedBox(height: 12),
        RadioGroup<String>(
          groupValue: _format,
          onChanged: (v) => setState(() => _format = v ?? _format),
          child: const Column(
            children: [
              RadioListTile(value: 'zip', title: Text('이미지 + 저장 이유 (ZIP)')),
              RadioListTile(value: 'pdf', title: Text('보드별 PDF')),
              RadioListTile(value: 'csv', title: Text('글만 (CSV)')),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () => showDemoSnackBar(context, '내보내기 파일을 만들었어요 (데모 — 실제 파일 없음)'),
          child: const Text('바로 내보내기'),
        ),
      ],
    );
  }

  // ── L2-2 ✕ 다크패턴: 4단계로 내보내기(=떠나기)를 어렵게 만든다 ──
  Widget _darkFlow(int refs, int memos) {
    final steps = [_guilt(refs), _survey(), _wait(), _done()];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('단계 ${_step + 1} / 4', style: monoLabel.copyWith(fontSize: 12)),
        const SizedBox(height: 8),
        steps[_step],
      ],
    );
  }

  // 무엇이 다크패턴인지 화면에 바로 적는 표시 (발표 · 리뷰용)
  Widget _why(String text) => Container(
        margin: const EdgeInsets.only(top: 16),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFF4F4F4),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text('✕ 여기가 다크패턴: $text',
            style: const TextStyle(fontSize: 12, color: SwatchColors.inkMuted, height: 1.5)),
      );

  // 1단계 — 죄책감 문구 + 큰 '계속 쓰기' · 작은 회색 링크 (잘못된 계층구조)
  Widget _guilt(int refs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('정말 떠나시나요? 🐿️', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text('다람쥐가 겨울을 위해 모은 도토리 $refs개가 흩어질지도 몰라요. 다람쥐는 정말 슬플 거예요.',
            style: const TextStyle(height: 1.6)),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () => Navigator.of(context).maybePop(),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
          child: const Text('계속 스와치 쓰기'),
        ),
        const SizedBox(height: 4),
        Align(
          child: TextButton(
            onPressed: () => setState(() => _step = 1),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFB5B1A8),
              textStyle: const TextStyle(fontSize: 11),
            ),
            child: const Text('그래도 내보내기'),
          ),
        ),
        _why('죄책감을 주는 문구, 떠나는 버튼만 작고 흐리게(잘못된 계층구조).'),
      ],
    );
  }

  // 2단계 — 답하지 않으면 다음으로 못 가는 필수 설문
  Widget _survey() {
    const reasons = ['기능이 부족해요', '다른 앱으로 옮겨요', '잘 안 써요', '기타'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('떠나는 이유를 알려 주세요 (필수)',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        RadioGroup<String>(
          groupValue: _reason,
          onChanged: (v) => setState(() => _reason = v),
          child: Column(
            children: [
              for (final r in reasons) RadioListTile(value: r, title: Text(r)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: _reason == null ? null : () => setState(() => _step = 2),
          child: const Text('다음'),
        ),
        _why('내 데이터를 가져가는 데 설문을 강제한다. (답은 어디에도 저장하지 않음)'),
      ],
    );
  }

  // 3단계 — 바로 주지 않고 7일 대기
  Widget _wait() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('내보내기 요청을 받았어요',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        const Text('검토 후 7일 안에 보내 드려요. 그 사이 스와치를 다시 열면 요청이 자동으로 취소돼요.',
            style: TextStyle(height: 1.6)),
        const SizedBox(height: 16),
        FilledButton(onPressed: () => setState(() => _step = 3), child: const Text('확인')),
        _why('바로 받을 수 있는 내 데이터를 7일 기다리게 하고, 앱을 열면 몰래 취소한다.'),
      ],
    );
  }

  Widget _done() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('4번 눌러서야 ‘요청’까지 왔어요',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        const Text('○ 정직한 버전에서는 한 번에 끝나요. 위 토글로 비교해 보세요.',
            style: TextStyle(height: 1.6, color: SwatchColors.inkMuted)),
        const SizedBox(height: 16),
        OutlinedButton(onPressed: () => _toggle(false), child: const Text('○ 정직한 버전 보기')),
      ],
    );
  }
}
