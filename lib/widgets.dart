import 'package:flutter/material.dart';

import 'models.dart';
import 'theme.dart';

/// S1-6 불러오는 중 — P01 시스템 상태의 가시성
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.label = '불러오는 중…'});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 12),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

/// S1-6 불러오기 실패 + 다시 시도 — P09 오류를 알아보고 복구하도록
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    this.title = '불러오지 못했어요',
    this.message = '서버(json-server)가 켜져 있는지 확인한 뒤 다시 시도해 주세요.',
    required this.onRetry,
  });
  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_outlined,
                size: 48, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 12),
            Text(title, style: t.titleMedium),
            const SizedBox(height: 4),
            Text(message, style: t.bodyMedium, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('다시 시도'),
            ),
          ],
        ),
      ),
    );
  }
}

/// S1-6 · S6-2 빈 상태 — 비어 있다는 사실과 다음 행동을 함께 보여 준다 (P01 · P09)
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actions = const [],
  });
  final IconData icon;
  final String title;
  final String? message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(title, style: t.titleMedium, textAlign: TextAlign.center),
            if (message != null) ...[
              const SizedBox(height: 4),
              Text(message!, style: t.bodyMedium, textAlign: TextAlign.center),
            ],
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: actions,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// S1-3 레퍼런스 카드 — 사진만 보여 준다 (제목 · 이유 · 태그는 S-2 상세에서)
/// P08 내가 저장한 것만, 군더더기 없이 사진으로 훑어본다
class ReferenceCard extends StatelessWidget {
  const ReferenceCard({
    super.key,
    required this.reference,
    required this.onTap,
    this.onLongPress,
    this.selectionMode = false,
    this.selected = false,
    this.highlighted = false,
  });

  final Reference reference;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool selectionMode;
  final bool selected;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected || highlighted ? scheme.primary : scheme.outlineVariant,
          width: selected || highlighted ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                      reference.imageUrl,
                      fit: BoxFit.cover,
                      semanticLabel: reference.title, // 글자가 없어도 화면 낭독기에는 제목을 읽어 준다
                      errorBuilder: (_, __, ___) => Container(
                        color: scheme.surfaceContainerHighest,
                        child: const Icon(Icons.image_not_supported_outlined),
                      ),
                  ),
                  // S1-4 선택 모드 — 체크 표시
                  if (selectionMode)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: CircleAvatar(
                        radius: 14,
                        backgroundColor: selected ? scheme.primary : scheme.surface,
                        child: Icon(
                          selected ? Icons.check : Icons.circle_outlined,
                          size: 18,
                          color: selected ? scheme.onPrimary : scheme.outline,
                        ),
                      ),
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

/// 레퍼런스 그리드 — 창 너비에 맞춰 열 개수를 바꾼다 (적응형)
class ReferenceGrid extends StatelessWidget {
  const ReferenceGrid({
    super.key,
    required this.items,
    required this.itemBuilder,
  });
  final List<Reference> items;
  final Widget Function(BuildContext, Reference) itemBuilder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final columns = (c.maxWidth / 220).floor().clamp(2, 5);
      return GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.75,
        ),
        itemCount: items.length,
        itemBuilder: (context, i) => itemBuilder(context, items[i]),
      );
    });
  }
}

void showDemoSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
    ));
}

/// AI 생성물 표시 (AGENTS.md 5절) — AI가 고르거나 제안한 것 옆에 붙인다
class AiBadge extends StatelessWidget {
  const AiBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: SwatchColors.aiBg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: const Text('AI',
          style: TextStyle(color: SwatchColors.aiInk, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}

/// 레퍼런스 이미지 한 장 — 서버 주소(http)와 사진첩에서 고른 사진(data: URL) 모두 그린다
class RefImage extends StatelessWidget {
  const RefImage({super.key, required this.url, this.fit = BoxFit.cover, this.semanticLabel});

  final String url;
  final BoxFit fit;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    Widget fallback(BuildContext _, Object __, StackTrace? ___) => const ColoredBox(
          color: SwatchColors.monoLine,
          child: Center(child: Icon(Icons.image_not_supported_outlined, color: SwatchColors.monoMuted)),
        );
    if (url.startsWith('data:')) {
      // 사진첩 사진은 json-server에 파일을 둘 수 없어 data URL(base64)로 저장한다
      final data = Uri.tryParse(url)?.data;
      if (data == null) return fallback(context, '', null);
      return Image.memory(data.contentAsBytes(),
          fit: fit, semanticLabel: semanticLabel, errorBuilder: fallback);
    }
    if (url.isEmpty) return fallback(context, '', null);
    return Image.network(url,
        fit: fit,
        semanticLabel: semanticLabel,
        excludeFromSemantics: semanticLabel == null,
        errorBuilder: fallback);
  }
}
