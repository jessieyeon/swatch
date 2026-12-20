// 저장 도토리 (디자인 가이드 0-4) — 저장이 끝나면 도토리가 화면 가운데에서 탭 막대(보관함) 쪽으로 떨어진다.
// 왜 움직이나: 저장 · 분류가 끝나 보관함에 들어갔다는 결과를 눈으로 알린다 (P01).
// Reduce Motion(MediaQuery.disableAnimations)이면 움직이지 않고 SnackBar 글자만 남긴다.
import 'package:flutter/material.dart';

import 'pixel_icon.dart';

void playAcornDrop(BuildContext context) {
  if (MediaQuery.of(context).disableAnimations) return;
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _AcornDrop(onDone: () => entry.remove()),
  );
  overlay.insert(entry);
}

class _AcornDrop extends StatefulWidget {
  const _AcornDrop({required this.onDone});
  final VoidCallback onDone;

  @override
  State<_AcornDrop> createState() => _AcornDropState();
}

class _AcornDropState extends State<_AcornDrop> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward().whenComplete(widget.onDone);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    // 가운데 위 → 오른쪽 아래(보관함 탭) 로 포물선처럼, 끝에서 작아지며 사라진다
    final fall = CurvedAnimation(parent: _c, curve: Curves.easeInCubic);
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = fall.value;
          final x = size.width / 2 + (size.width * 0.16) * t - 28;
          final y = size.height * 0.35 + (size.height * 0.58) * t - 28;
          final scale = 1.2 - 0.6 * t;
          final opacity = _c.value < 0.85 ? 1.0 : (1 - (_c.value - 0.85) / 0.15);
          return Stack(
            children: [
              Positioned(
                left: x,
                top: y,
                child: Opacity(
                  opacity: opacity.clamp(0, 1),
                  child: Transform.rotate(
                    angle: -0.4 + 0.8 * t, // 떨어지며 살짝 돈다
                    child: Transform.scale(
                      scale: scale,
                      child: const PixelTile(PixelGlyph.acorn, size: 56),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
