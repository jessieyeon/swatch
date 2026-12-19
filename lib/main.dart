// 스와치 v2 — 실제 앱 v2의 UI 프로토타입.
// 보이기는 동작하는 것처럼, 실제 동작(저장 · 로그인 · 결제)은 구현하지 않는다.
//
// 화면 목록 (디자인 가이드 · 기획 노트 5단계와 같은 번호)
// │ S-1 │ LibraryScreen      │ 보관함 (홈, 탭)            │
// │ S-2 │ ReferenceDetail    │ 레퍼런스 상세 (쌓기/2단)    │
// │ S-3 │ SaveSheet          │ 저장 시트 (덮기)            │
// │ S-4 │ BoardsScreen       │ 보드 목록 (탭)              │
// │ S-5 │ BoardDetailScreen  │ 보드 상세 (쌓기)            │
// │ S-6 │ SearchResultScreen │ 검색 결과 (쌓기)            │
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/board_repository.dart';
import 'data/reference_repository.dart';
import 'screens/boards_screen.dart';
import 'screens/library_screen.dart';
import 'viewmodels/board_view_model.dart';
import 'viewmodels/reference_view_model.dart';

// 실제 실행은 json-server를 쓰는 Http Repository. 테스트는 가짜 Repository를 넣는다 (test/fakes.dart).
void main() => runApp(SwatchApp(
      references: HttpReferenceRepository(),
      boards: HttpBoardRepository(),
    ));

class SwatchApp extends StatelessWidget {
  const SwatchApp({super.key, required this.references, required this.boards});

  // 서버와 이야기하는 곳 — 화면은 이 두 약속(추상 클래스)만 안다
  final ReferenceRepository references;
  final BoardRepository boards;

  @override
  Widget build(BuildContext context) {
    // Provider — 화면 위에 ViewModel 두 개를 한 번만 만들어 두고, 아래 모든 화면이 같은 것을 본다.
    // Repository도 같이 내려 두어 검색 · AI 추천처럼 한 화면에서만 쓰는 읽기는 바로 묻는다.
    return MultiProvider(
      providers: [
        Provider<ReferenceRepository>.value(value: references),
        Provider<BoardRepository>.value(value: boards),
        ChangeNotifierProvider(create: (_) => ReferenceViewModel(references)..load()),
        ChangeNotifierProvider(create: (_) => BoardViewModel(boards)..load()),
      ],
      child: MaterialApp(
        title: '스와치',
        debugShowCheckedModeBanner: false,
        // 배경은 흰색으로 통일 — 이미지 색이 배경 색에 섞이지 않고 그대로 보이게 한다.
        // 화면 · 제목 줄 · 탭 · 아래 시트 · 대화상자 · 카드가 쓰는 surface 계열을 모두 흰색으로 둔다.
        // (검색창 · 빈 커버가 쓰는 surfaceContainerHighest만 연한 회색으로 남겨 구분한다)
        theme: ThemeData(
          useMaterial3: true,
          // 한글 글꼴(Noto Sans KR)을 앱에 넣어 쓴다 — 칩 · 버튼 글씨가 잘리지 않게
          fontFamily: 'NotoSansKR',
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2F5BD3),
            surface: Colors.white,
            surfaceContainerLowest: Colors.white,
            surfaceContainerLow: Colors.white,
            surfaceContainer: Colors.white,
            surfaceContainerHigh: Colors.white,
            surfaceTint: Colors.transparent,
          ),
          scaffoldBackgroundColor: Colors.white,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            scrolledUnderElevation: 0,
          ),
        ),
        home: const AppShell(),
      ),
    );
  }
}

/// 탭 뼈대 — A-1 NavigationBar(폰) · A-2 NavigationRail(창 너비 840 이상) (적응형, P04)
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  // 화면 안 표시만 바꾸는 setState (허용) — 선택된 탭
  int _index = 0;

  static const _destinations = [
    (icon: Icons.collections_bookmark_outlined, selected: Icons.collections_bookmark, label: '보관함'),
    (icon: Icons.dashboard_outlined, selected: Icons.dashboard, label: '보드'),
  ];

  @override
  Widget build(BuildContext context) {
    const pages = [LibraryScreen(), BoardsScreen()];
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth >= 840;
      if (wide) {
        return Scaffold(
          body: Row(
            children: [
              NavigationRail(
                selectedIndex: _index,
                onDestinationSelected: (i) => setState(() => _index = i),
                labelType: NavigationRailLabelType.all,
                leading: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('스와치', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                destinations: [
                  for (final d in _destinations)
                    NavigationRailDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.selected),
                      label: Text(d.label),
                    ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: IndexedStack(index: _index, children: pages)),
            ],
          ),
        );
      }
      return Scaffold(
        body: IndexedStack(index: _index, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [
            for (final d in _destinations)
              NavigationDestination(
                icon: Icon(d.icon),
                selectedIcon: Icon(d.selected),
                label: d.label,
              ),
          ],
        ),
      );
    });
  }
}
