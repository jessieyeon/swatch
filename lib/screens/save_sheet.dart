// M-1 저장 시트 — 덮기(showModalBottomSheet). Form으로 입력을 확인한 뒤 POST /references로 저장한다.
// │ M1-1 │ OutlinedButton · TextButton │ 사진첩에서 고르기(image_picker) · 링크 붙이기 │ P02 │
// │ M1-0 │ TextFormField               │ 제목 (필수)                              │ P06 │
// │ M1-2 │ TextFormField               │ 왜 좋았나요?(내 코멘트 = 저장 이유, 10자 이상) │ P06 · P05 │
// │ M1-3 │ ActionChip + AI 표시         │ AI 제안(보드 · 키워드 · 유형) — 눌러야 반영  │ P03 │
// │ M1-4 │ FilterChip + ActionChip     │ 직접 고르기(태그 · 보드 · 새 태그 · 새 보드) │ P06 · P07 │
// │ M1-5 │ FilledButton                │ 저장 → POST → 도토리 애니메이션 · SnackBar   │ P01 · P09 │
// │ M1-6 │ LoadingView · ErrorView     │ 불러오는 중 · 실패                        │ P01 · P09 │
// AI 제안은 실제 이미지 분석이 아니라 내 보관함 데이터 · db.json의 준비된 답으로 고른다 (셀프 논증 쟁점 4).
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../acorn_drop.dart';
import '../data/board_repository.dart';
import '../data/photo_source.dart';
import '../models.dart';
import '../viewmodels/board_view_model.dart';
import '../viewmodels/reference_view_model.dart';
import '../viewmodels/save_suggestions.dart';
import '../theme.dart';
import '../widgets.dart';

/// 저장 시트를 열고, 저장에 성공하면 서버가 돌려준 레퍼런스를 돌려준다 (취소하면 null).
/// H-1 홈에서 열면 입력창의 글을 [initialText]로 넘긴다 — 링크면 이미지 링크 칸, 아니면 저장 이유 칸에 넣는다.
Future<Reference?> showSaveSheet(BuildContext context, {String initialText = ''}) async {
  final saved = await showModalBottomSheet<Reference>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => SaveSheet(initialText: initialText),
  );
  if (saved != null && context.mounted) {
    playAcornDrop(context); // M1-5 저장 도토리 — 보관함으로 들어갔다는 결과를 눈으로 (P01)
    showDemoSnackBar(context, '‘${saved.title}’을 보관함에 저장했어요');
  }
  return saved;
}

class SaveSheet extends StatefulWidget {
  const SaveSheet({super.key, this.initialText = ''});

  final String initialText;

  @override
  State<SaveSheet> createState() => _SaveSheetState();
}

class _SaveSheetState extends State<SaveSheet> {
  // AI 추천 유형 — GET /aiTypeSuggestions (쟁점 4: AI는 제안만, 확정은 사용자). 보드 · 태그는 BoardViewModel에서 읽는다.
  late Future<List<String>> _suggestions;

  @override
  void initState() {
    super.initState();
    _suggestions = context.read<BoardRepository>().fetchTypeSuggestions();
    final t = widget.initialText.trim();
    if (t.startsWith('http')) {
      _link.text = t;
    } else {
      _reason.text = t;
    }
  }

  // Form — 저장 버튼을 누르면 validator가 한 번에 검사한다 (P05 오류 예방)
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _link = TextEditingController();
  final _type = TextEditingController();
  final _reason = TextEditingController();
  final Set<String> _tags = {};
  String? _boardId;

  // M1-1 사진첩에서 고른 사진 · 링크 칸 보이기
  PickedPhoto? _photo;
  bool _showLink = false;

  Future<void> _pickPhoto() async {
    try {
      final photo = await context.read<PhotoSource>().pickFromGallery();
      if (!mounted || photo == null) return; // 취소
      setState(() => _photo = photo);
    } catch (_) {
      if (mounted) showDemoSnackBar(context, '사진을 불러오지 못했어요. 사진 접근 권한을 확인해 주세요.');
    }
  }

  // 저장 중이면 버튼을 막아 두 번 저장되지 않게 한다 · 실패하면 시트 안에 이유를 보인다 (P09)
  bool _saving = false;
  String? _saveError;

  // 새 태그는 이 레퍼런스에만 붙는다 · 새 보드는 BoardViewModel이 POST /boards로 만들어 모든 화면에 보인다
  final List<String> _newTags = [];

  // 새 태그 · 새 보드 이름 입력 창 (AlertDialog)
  Future<String?> _askName(String title, String hint) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          onTapOutside: dismissKeyboard, // 바깥 누르면 키보드 닫기
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: hint),
          onSubmitted: (v) => Navigator.pop(context, v.trim()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('취소')),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('만들기'),
          ),
        ],
      ),
    );
  }

  Future<void> _addTag() async {
    final name = await _askName('새 태그', '예) 랜딩, 카드 UI');
    if (!mounted || name == null || name.isEmpty) return;
    setState(() {
      if (!_newTags.contains(name)) _newTags.add(name);
      _tags.add(name);
    });
  }

  Future<void> _addBoard() async {
    final name = await _askName('새 보드', '예) 졸업 작품 포트폴리오');
    if (!mounted || name == null || name.isEmpty) return;
    try {
      final board = await context.read<BoardViewModel>().createBoard(name, ''); // POST /boards
      if (!mounted) return;
      setState(() => _boardId = board.id);
    } catch (_) {
      if (mounted) showDemoSnackBar(context, '‘$name’ 보드를 만들지 못했어요. 서버가 켜져 있는지 확인해 주세요.');
    }
  }

  // M1-5 저장 — 입력 확인(validate) → POST → 성공하면 시트를 닫고 저장된 레퍼런스를 돌려준다
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    final link = _link.text.trim();
    final draft = Reference(
      id: '', // json-server가 붙여 준다
      title: _title.text.trim(),
      source: _photo != null
          ? '사진첩'
          : link.isEmpty
              ? '직접 추가'
              : (Uri.tryParse(link)?.host ?? link),
      imageUrl: _photo?.dataUrl ?? link,
      types: [
        for (final t in _type.text.split(','))
          if (t.trim().isNotEmpty) t.trim(),
      ],
      reason: _reason.text.trim(),
      tags: _tags.toList(),
      boardId: _boardId ?? '',
      savedAt: DateTime.now().toIso8601String().substring(0, 10), // 2026-12-16
    );
    try {
      // POST → ReferenceViewModel 목록 맨 앞에 들어가 보관함 · 보드 화면에 바로 보인다
      final saved = await context.read<ReferenceViewModel>().save(draft);
      if (mounted) Navigator.pop(context, saved);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveError = '저장하지 못했어요. 입력한 내용은 그대로 있어요 — 서버를 확인하고 다시 눌러 주세요.';
      });
    }
  }

  // M1-1 사진 자리 — 고른 사진은 원본 비율로 미리 보기
  Widget _photoSection() {
    if (_photo != null) {
      return Stack(
        children: [
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: SwatchColors.paper,
              borderRadius: BorderRadius.circular(16),
            ),
            clipBehavior: Clip.antiAlias,
            child: RefImage(url: _photo!.dataUrl, fit: BoxFit.contain, semanticLabel: '고른 사진'),
          ),
          Positioned(
            top: 6,
            right: 6,
            child: IconButton.filledTonal(
              tooltip: '사진 빼기',
              onPressed: () => setState(() => _photo = null),
              icon: const Icon(Icons.close),
            ),
          ),
        ],
      );
    }
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _pickPhoto,
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('사진첩에서 고르기'),
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 56)),
          ),
        ),
        const SizedBox(width: 8),
        TextButton.icon(
          onPressed: () => setState(() => _showLink = !_showLink),
          icon: const Icon(Icons.link),
          label: Text(_showLink ? '링크 닫기' : '링크 붙이기'),
        ),
      ],
    );
  }

  // M1-3 AI 제안 칩 — 저장 이유가 바뀔 때마다 다시 고른다. 누르면 아래 '직접 고르기'에 반영된다
  Widget _aiSuggestions(List<String> types, List<Board> boards, List<String> tags) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _reason,
      builder: (context, value, _) {
        final s = suggestForSave(
          reason: value.text,
          library: context.read<ReferenceViewModel>().items,
          boards: boards,
          tags: tags,
        );
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: SwatchColors.aiBg.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  AiBadge(),
                  SizedBox(width: 6),
                  Text('AI 제안 · 눌러야 반영돼요',
                      style: TextStyle(fontSize: 12, color: SwatchColors.aiInk)),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  if (s.board != null)
                    ActionChip(
                      label: Text('보드 · ${s.board!.name}'),
                      onPressed: () => setState(() => _boardId = s.board!.id),
                    ),
                  for (final k in s.keywords)
                    ActionChip(
                      label: Text('#$k'),
                      onPressed: () => setState(() => _tags.add(k)),
                    ),
                  for (final type in types)
                    ActionChip(
                      label: Text('유형 · $type'),
                      onPressed: () => setState(() {
                        final current = _type.text.trim();
                        if (current.split(', ').contains(type)) return;
                        _type.text = current.isEmpty ? type : '$current, $type';
                      }),
                    ),
                  if (s.isEmpty && types.isEmpty)
                    const Text('왜 좋았는지 적으면 보드 · 키워드를 골라 드려요',
                        style: TextStyle(fontSize: 13, color: SwatchColors.inkMuted)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _link.dispose();
    _type.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: FutureBuilder<List<String>>(
        future: _suggestions,
        builder: (context, snap) {
          final boardVm = context.watch<BoardViewModel>();
          // M1-6 불러오는 중 · 실패 (P01 · P09)
          if (boardVm.loading || snap.connectionState != ConnectionState.done) {
            return const SizedBox(height: 240, child: LoadingView(label: '보드를 불러오는 중…'));
          }
          if (boardVm.error != null || snap.hasError) {
            return SizedBox(
              height: 280,
              child: ErrorView(onRetry: () {
                boardVm.load();
                setState(() {
                  _suggestions = context.read<BoardRepository>().fetchTypeSuggestions();
                });
              }),
            );
          }
          final boards = boardVm.boards;
          final tags = boardVm.tags;
          final suggestedTypes = snap.data ?? const <String>[];
          _boardId ??= boards.isNotEmpty ? boards.first.id : null;
          return SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // M1-1 사진첩에서 고르기 · 링크 붙이기
                  _photoSection(),
                  const SizedBox(height: 16),
                  // M1-0 제목 — 비어 있으면 저장하지 않는다
                  TextFormField(
                    onTapOutside: dismissKeyboard, // 바깥 누르면 키보드 닫기
                    controller: _title,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: '제목',
                      hintText: '예) 여백이 큰 포트폴리오 첫 화면',
                      border: OutlineInputBorder(),
                    ),
                    validator: validateTitle,
                  ),
                  const SizedBox(height: 12),
                  // M1-1 이미지 링크 — '링크 붙이기'를 눌렀을 때만
                  if (_showLink && _photo == null)
                  TextFormField(
                    onTapOutside: dismissKeyboard, // 바깥 누르면 키보드 닫기
                    controller: _link,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: '이미지 링크 (선택)',
                      hintText: 'https://…',
                      prefixIcon: Icon(Icons.link),
                      border: OutlineInputBorder(),
                    ),
                    validator: validateImageLink,
                  ),
                  const SizedBox(height: 16),
                  // M1-2 왜 좋았나요? — 갤러리 카드 아래 코멘트가 된다 · 비거나 너무 짧으면 막는다 (P05)
                  TextFormField(
                    onTapOutside: dismissKeyboard, // 바깥 누르면 키보드 닫기
                    controller: _reason,
                    validator: validateReason,
                    minLines: 2,
                    maxLines: 6,
                    keyboardType: TextInputType.multiline,
                    decoration: const InputDecoration(
                      labelText: '왜 좋았나요?',
                      hintText: '예) 제목 하나만 크게 두고 여백을 과감히 비운 점',
                      helperText: '보드 갤러리에서 그림 아래 코멘트로 보여요',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // M1-3 AI 제안 — AI는 제안만, 눌러야 반영된다 (P03 · AGENTS.md 5절)
                  _aiSuggestions(suggestedTypes, boards, tags),
                  const SizedBox(height: 8),
                  TextFormField(
                    onTapOutside: dismissKeyboard, // 바깥 누르면 키보드 닫기
                    controller: _type,
                    decoration: const InputDecoration(
                      labelText: '유형',
                      hintText: '예) 포스터, PPT, 타이포그래피',
                      helperText: 'AI 제안을 누르거나 직접 써 주세요',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // M1-4 직접 고르기 — 태그
                  Text('태그', style: t.labelLarge),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final tag in [...tags, ..._newTags])
                        FilterChip(
                          label: Text(tag),
                          selected: _tags.contains(tag),
                          onSelected: (v) => setState(() => v ? _tags.add(tag) : _tags.remove(tag)),
                        ),
                      ActionChip(
                        avatar: const Icon(Icons.add, size: 18),
                        label: const Text('새 태그'),
                        onPressed: _addTag,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // M1-4 직접 고르기 — 보드 (전체 목록, P06)
                  Text('보드', style: t.labelLarge),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final b in boards)
                        FilterChip(
                          label: Text(b.name),
                          selected: _boardId == b.id,
                          showCheckmark: false,
                          onSelected: (_) => setState(() => _boardId = b.id),
                        ),
                      ActionChip(
                        avatar: const Icon(Icons.add, size: 18),
                        label: const Text('새 보드'),
                        onPressed: _addBoard,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // M1-5 저장 실패 안내 — 색만이 아니라 글자로도 알린다 (P09)
                  if (_saveError != null) ...[
                    Text(_saveError!,
                        style: t.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error)),
                    const SizedBox(height: 8),
                  ],
                  // M1-5 저장 — 저장 중에는 버튼을 막고 진행 표시 (P01)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _saving ? null : _save,
                      child: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('저장'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── 입력 확인 규칙 (validator) — 테스트에서도 그대로 부른다 ──

/// M1-0 제목: 비어 있으면 안 된다
String? validateTitle(String? value) {
  if (value == null || value.trim().isEmpty) return '제목을 적어 주세요';
  return null;
}

/// M1-1 이미지 링크: 비워도 되지만, 적었다면 http:// 또는 https://로 시작해야 한다
String? validateImageLink(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return null;
  if (!v.startsWith('http://') && !v.startsWith('https://')) {
    return 'http:// 또는 https://로 시작하는 링크를 넣어 주세요';
  }
  return null;
}

/// M1-2 저장 이유(왜 좋았나요?): 스와치의 핵심 데이터라 비우거나 너무 짧으면 저장하지 않는다 (goal.md 3절)
const minReasonLength = 10;
String? validateReason(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return '왜 저장하는지 적어 주세요 — 나중에 이 문장으로 다시 찾아요';
  if (v.length < minReasonLength) {
    return '$minReasonLength자 이상 적어 주세요 (지금 ${v.length}자)';
  }
  return null;
}
