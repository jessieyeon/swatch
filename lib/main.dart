// 스와치 v2 (기말) — 탭 3개(홈 H · 보드 B · 보관함 L) + 시트(M). 디자인 가이드 0절.
//
// 화면 목록
// │ H-1 │ HomeScreen         │ 홈 (탭, 첫 화면)            │
// │ H-2 │ SearchResultScreen │ 찾은 레퍼런스 (쌓기)        │
// │ B-1 │ BoardsScreen       │ 보드 목록 (탭)              │
// │ B-2 │ BoardDetailScreen  │ 보드 갤러리 (쌓기, 흑백 UI) │
// │ L-1 │ LibraryScreen      │ 보관함 (탭)                 │
// │ M-1 │ SaveSheet          │ 저장 시트 (덮기)            │
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/ai_repository.dart';
import 'data/board_repository.dart';
import 'data/memo_repository.dart';
import 'data/photo_source.dart';
import 'data/reference_repository.dart';
import 'pixel_icon.dart';
import 'screens/boards_screen.dart';
import 'screens/home_screen.dart';
import 'screens/library_screen.dart';
import 'theme.dart';
import 'viewmodels/board_view_model.dart';
import 'viewmodels/home_view_model.dart';
import 'viewmodels/memo_view_model.dart';
import 'viewmodels/reference_view_model.dart';

// 실제 실행은 json-server를 쓰는 Http Repository. 테스트는 가짜 Repository를 넣는다 (test/fakes.dart).
void main() => runApp(SwatchApp(
      references: HttpReferenceRepository(),
      boards: HttpBoardRepository(),
      memos: HttpMemoRepository(),
      ai: const PreparedAiRepository(),
    ));

class SwatchApp extends StatelessWidget {
  const SwatchApp({
    super.key,
    required this.references,
    required this.boards,
    required this.memos,
    this.photos,
    this.ai,
  });

  // 서버와 이야기하는 곳 — 화면은 이 세 약속(추상 클래스)만 안다
  final ReferenceRepository references;
  final BoardRepository boards;
  final MemoRepository memos;

  /// M1-1 사진첩 — 테스트는 가짜를 넣는다. 없으면 image_picker를 쓰는 실제 구현
  final PhotoSource? photos;

  /// 결정 AI — 지금은 준비된 답(PreparedAiRepository). 테스트는 null(로딩 없이 규칙)을 넣는다
  final AiRepository? ai;

  @override
  Widget build(BuildContext context) {
    // Provider — 화면 위에 ViewModel 두 개를 한 번만 만들어 두고, 아래 모든 화면이 같은 것을 본다.
    // Repository도 같이 내려 두어 검색 · AI 추천처럼 한 화면에서만 쓰는 읽기는 바로 묻는다.
    return MultiProvider(
      providers: [
        Provider<ReferenceRepository>.value(value: references),
        Provider<BoardRepository>.value(value: boards),
        Provider<PhotoSource>.value(value: photos ?? GalleryPhotoSource()),
        ChangeNotifierProvider(create: (_) => ReferenceViewModel(references)..load()),
        ChangeNotifierProvider(create: (_) => BoardViewModel(boards)..load()),
        ChangeNotifierProvider(create: (_) => MemoViewModel(memos)..load()),
        ChangeNotifierProvider(create: (_) => HomeViewModel(ai: ai)),
      ],
      child: MaterialApp(
        title: '스와치',
        debugShowCheckedModeBanner: false,
        // 색 · 글꼴은 lib/theme.dart 한 곳에서 (디자인 가이드 0-1). B-2 갤러리만 monoTheme으로 덮는다.
        theme: paperTheme,
        home: const AppShell(),
      ),
    );
  }
}

/// 탭 뼈대 — A-1 탭 막대: 글자 없이 픽셀 타일 42px, 지금 탭은 아래 점, 배경 없음 (P04 같은 자리)
/// 창 너비 840 이상이면 같은 타일을 왼쪽 세로로 놓는다 (적응형)
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  // 화면 안 표시만 바꾸는 setState (허용) — 선택된 탭
  int _index = 0;

  static const _tabs = [
    (glyph: PixelGlyph.find, label: '홈'),
    (glyph: PixelGlyph.board, label: '보드'),
    (glyph: PixelGlyph.acorn, label: '보관함'),
  ];

  List<Widget> _buttons() => [
        for (var i = 0; i < _tabs.length; i++)
          _TabButton(
            glyph: _tabs[i].glyph,
            label: _tabs[i].label,
            selected: i == _index,
            onTap: () => setState(() => _index = i),
          ),
      ];

  @override
  Widget build(BuildContext context) {
    const pages = [HomeScreen(), BoardsScreen(), LibraryScreen()];
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth >= 840;
      final body = IndexedStack(index: _index, children: pages);
      if (wide) {
        return Scaffold(
          body: Row(
            children: [
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                  child: Column(
                    children: [
                      for (final b in _buttons()) ...[b, const SizedBox(height: 20)],
                    ],
                  ),
                ),
              ),
              Expanded(child: body),
            ],
          ),
        );
      }
      return Scaffold(
        body: body,
        // 흰 배경 없이 종이색 위에 타일만 놓는다
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final (i, b) in _buttons().indexed) ...[
                  if (i > 0) const SizedBox(width: 28),
                  b,
                ],
              ],
            ),
          ),
        ),
      );
    });
  }
}

/// A-1 탭 버튼 하나 — 픽셀 타일 + 지금 탭이면 아래 점. 글자가 없으니 Tooltip · Semantics로 이름을 준다.
class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.glyph,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final PixelGlyph glyph;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        child: InkResponse(
          onTap: onTap,
          radius: 32,
          child: SizedBox(
            width: 52,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PixelTile(glyph, size: 42),
                const SizedBox(height: 6),
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: selected ? SwatchColors.ink : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
