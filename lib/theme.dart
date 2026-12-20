// 스와치 v2 색 · 글꼴 · 테마 (디자인 가이드 0-1)
// 모으고 고르는 화면 = 컬러(종이색 바탕 + 픽셀 타일 5색)
// 레퍼런스를 들여다보는 화면(B-2) = 흑백 UI — 레퍼런스 이미지의 색만 남게 한다 (P08)
import 'package:flutter/material.dart';

/// 앱에서 쓰는 색은 여기 한 곳에서만 정한다.
abstract final class SwatchColors {
  // 바탕 · 글씨
  static const paper = Color(0xFFF5F4EF); // 종이색 바탕
  static const paperDot = Color(0xFFD8D4C8); // 바탕 점 격자
  static const ink = Color(0xFF1D1C1A); // 본문 글씨
  static const inkMuted = Color(0xFF5F5B53); // 보조 글씨 (종이색 위 대비 6:1)
  static const line = Color(0xFFE3E0D6); // 테두리
  static const lineStrong = Color(0xFFD9D5CA);

  // 픽셀 아이콘 타일 5색 (피그마 1번 아이콘)
  static const lime = Color(0xFFE1F04E); // 찾기
  static const orange = Color(0xFFEA5A2B); // 저장 · 도토리
  static const pink = Color(0xFFF0A9DF); // 메모
  static const sky = Color(0xFFCDEFF1); // 보드
  static const violet = Color(0xFF6C47E8); // 보드 아이콘 · AI 표시
  static const green = Color(0xFF45B649); // 핀
  static const red = Color(0xFFE23B2E);
  static const berry = Color(0xFFC8203A); // 메모 아이콘

  // AI 생성물 표시 (AGENTS.md 5절)
  static const aiBg = Color(0xFFEEE8FF);
  static const aiInk = Color(0xFF4B2BC2);

  // B-2 흑백 보기
  static const monoBg = Color(0xFFEDEDED);
  static const monoLine = Color(0xFFDEDEDE);
  static const monoMuted = Color(0xFF5C5C5C);
}

const _font = 'NotoSansKR';

/// 날짜 · 작은 라벨용 고정폭 글씨 (티켓 카드)
const monoLabel = TextStyle(
    fontFamily: 'SpaceMono', fontSize: 10, color: SwatchColors.monoMuted, letterSpacing: 0.4);

ThemeData _base({required Color bg, required Color line, required Color muted}) {
  final scheme = ColorScheme.fromSeed(
    seedColor: SwatchColors.ink,
    brightness: Brightness.light,
  ).copyWith(
    primary: SwatchColors.ink,
    onPrimary: Colors.white,
    surface: Colors.white,
    onSurface: SwatchColors.ink,
    onSurfaceVariant: muted,
    outline: muted,
    outlineVariant: line,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Colors.white,
    surfaceContainer: Colors.white,
    surfaceContainerHigh: Colors.white,
    surfaceContainerHighest: bg,
    surfaceTint: Colors.transparent,
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: _font,
    colorScheme: scheme,
    scaffoldBackgroundColor: bg,
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      foregroundColor: SwatchColors.ink,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: line),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: SwatchColors.ink,
      secondarySelectedColor: SwatchColors.ink,
      checkmarkColor: Colors.white,
      side: BorderSide(color: line),
      shape: const StadiumBorder(),
      // 고른 칩은 먹색 바탕이라 글씨를 흰색으로 (WidgetStateColor는 칩이 상태마다 풀어 쓴다)
      labelStyle: TextStyle(
        fontFamily: _font,
        fontSize: 13,
        color: WidgetStateColor.resolveWith(
            (s) => s.contains(WidgetState.selected) ? Colors.white : SwatchColors.ink),
      ),
      secondaryLabelStyle: const TextStyle(fontFamily: _font, fontSize: 13, color: Colors.white),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: SwatchColors.ink,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: SwatchColors.ink,
        backgroundColor: Colors.white,
        minimumSize: const Size(44, 44),
        side: BorderSide(color: line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: line),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
    ),
    dialogTheme: const DialogThemeData(backgroundColor: Colors.white),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: SwatchColors.ink,
      foregroundColor: Colors.white,
      elevation: 1,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

/// 컬러 화면(H · B-1 · L · M) — 종이색 바탕
final ThemeData paperTheme =
    _base(bg: SwatchColors.paper, line: SwatchColors.line, muted: SwatchColors.inkMuted);

/// 흑백 화면(B-2 보드 갤러리) — 회색 바탕 · 흰 카드 · 검정 글씨
final ThemeData monoTheme =
    _base(bg: SwatchColors.monoBg, line: SwatchColors.monoLine, muted: SwatchColors.monoMuted);
