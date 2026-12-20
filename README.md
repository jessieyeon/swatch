# 스와치 v2

## 앱 소개

### 앱 이름
스와치 v2

### 부제
좋은 디자인을 모으고, 이유를 기록하다

### 카테고리
생산성

### 대상 사용자 / 사용 상황
- 대상 사용자: 디자이너 없이 UI를 직접 짜는 프론트엔드 개발자 — 포스터 · 앱 화면 · 타이포그래피를 참고용으로 모은다
- 사용 상황: 이동 중 폰으로 좋은 디자인을 발견하면 저장하고, 프로젝트를 시작할 때 노트북 · 태블릿에서 다시 꺼내 본다

### 스크린샷
왼쪽부터 v1(현행 Pinterest) → v2. 화면별 전체 캡처는 [docs/screenshots](docs/screenshots).

| v1 현행 | v2 화면 A | v2 화면 B | v2 화면 C | v2 넓은 화면 |
|---|---|---|---|---|
| <img src="docs/screenshots/01_v1_current.jpg" width="140" alt="v1 현행"> | <img src="docs/screenshots/02_v2_a.jpg" width="140" alt="v2 A"> | <img src="docs/screenshots/03_v2_b.jpg" width="140" alt="v2 B"> | <img src="docs/screenshots/04_v2_c.jpg" width="140" alt="v2 C"> | <img src="docs/screenshots/05_v2_wide.jpg" width="260" alt="v2 넓은 화면"> |
| Pinterest 내 보드 (현행) | S-1 보관함 | S-3 저장 시트 | S-6 검색 결과 | S-1 넓은 화면 2단 |

### 설명
1. 포스터 · 웹/앱 디자인 · 타이포그래피 레퍼런스를 모으면서, 어떤 점이 좋았는지 저장 이유를 함께 기록하는 앱이다.
2. 현행 Pinterest는 저장은 쉽지만 다시 찾기 어렵고(저니 감정 최저점 — “찾고 싶은 핀이 어디 있는지 잘 모르겠어요” 2026-08-14 ★5), 내 보드에 추천 · 광고가 끼어들며, 저장한 이유를 남길 곳이 없다.
3. v2의 핵심 가치: 모으고(저장하며 이유 · 태그를 남긴다) · 찾고(이유 · 태그로 다시 찾는다) · 묶는다(프로젝트별 보드로 한 번에 정리한다).

### 새로운 기능
v2에서 바뀐 것 3개 — 원칙 카드(`docs/원칙카드.md`)의 P번호와 연결합니다.

| P번호 | 바뀐 것 (화면 · 요소 번호) | 근거 (리뷰 · 원칙) |
|---|---|---|
| P06 | 저장 시트 S3-3 ‘저장 이유’ · 상세 S2-3 · 보관함 검색 S1-1 → 검색 결과 S6-3에 이유 문장 | “이 사진의 어떤 점이 좋았는지 사진마다 구체적으로 메모를 하고 싶습니다.” ★5 · 2026-01-16 — 기억보다 인식 |
| P08 | 보관함 S1-3 — 내가 저장한 것만 사진으로 (추천 · 광고 없음) | “내가 저장해놓은 사진들 보려고 들어갔는데 왜 more idaes가 먼저 나오는 거죠?” ★3 · 2025-12-08 — 미니멀 디자인 |
| P07 | 보관함 S1-4 선택 모드 · S1-5 정리 액션바 — 여러 개를 한 번에 옮기기 · 지우기 (결과는 화면 표시만) | “여러개 선택되서 지우기 같은 기능이 없는 건가요?” ★5 · 2026-02-15 — 유연성과 효율성 |

## 1. 실행 방법 — 터미널 2개

준비물: Flutter(Dart SDK 3.3 이상), Node.js 18 이상.

**터미널 1 — 목업 서버(json-server)**

```bash
cd mock_server
npm install && npm start                 # http://localhost:3000  (npm run mock 도 같음)
curl http://localhost:3000/references    # 확인: 레퍼런스 20개 JSON 배열이 나오면 성공
```

**터미널 2 — 앱**

```bash
flutter pub get && flutter run    # 저장소 루트(pubspec.yaml 있는 곳)에서
flutter run -d chrome             # 웹으로 볼 때
```

### 상태 화면 시연 — `DEMO_STATE`

```bash
flutter run -d chrome --dart-define=DEMO_STATE=loading   # 2초 로딩 (slow 도 같음)
flutter run -d chrome --dart-define=DEMO_STATE=error     # 오류 + 다시 시도
flutter run -d chrome --dart-define=DEMO_STATE=empty     # 빈 상태
```

## 2. 구조

```
swatch/
├── README.md                 # 실행 방법 [필수]
├── AGENTS.md                 # 기말 AI 작업 규칙 (확인 3종 · 커밋 AI 줄 · 구조) — CLAUDE.md는 이 파일을 따른다는 한 줄
├── pubspec.yaml              # 추가 패키지는 http · provider · image_picker(사진첩) 세 개 · 글꼴 Noto Sans KR · Space Mono 번들
├── lib/
│   ├── main.dart             # 앱 뼈대 · A-1 탭 막대(픽셀 타일 3개: 홈 · 보드 · 보관함)
│   ├── theme.dart            # v2 색 · 글꼴 · 테마 (종이색 paperTheme · B-2 흑백 monoTheme)
│   ├── pixel_icon.dart       # 10×10 픽셀 아이콘 · 색 타일 (CustomPainter)
│   ├── acorn_drop.dart       # 저장 도토리 애니메이션 (Reduce Motion이면 생략)
│   ├── config.dart           # 서버 주소(API_BASE) · DEMO_STATE · 이미지 주소 — 주소는 여기 한 곳
│   ├── data/                 # Repository — 서버 호출(GET · POST · PATCH)은 여기에만
│   │   ├── reference_repository.dart  # GET /references · POST(저장) · PATCH(보드 옮기기)
│   │   ├── board_repository.dart      # GET /boards · /tags · /aiTypeSuggestions · POST /boards
│   │   ├── memo_repository.dart       # GET · POST /memos (H-1 메모)
│   │   ├── photo_source.dart          # 사진첩에서 고르기(image_picker) → data URL
│   │   └── http_json.dart             # 공통 GET · POST · PATCH (타임아웃 · UTF-8 · DEMO_STATE)
│   ├── viewmodels/           # Provider(ChangeNotifier) — 화면 여러 개가 같이 보는 상태
│   │   ├── reference_view_model.dart  # 레퍼런스 목록 · 4상태 · 태그 · 저장 · 옮기기 · 보드별 개수
│   │   ├── board_view_model.dart      # 보드 · 태그 목록 · 새 보드
│   │   ├── memo_view_model.dart       # 메모 목록 · 4상태 · 메모 남기기
│   │   ├── home_view_model.dart       # H-1 입력 · 모드 · 결정 AI(찾기/저장/메모 고르기)
│   │   └── save_suggestions.dart      # M1-3 결정 AI(보드 · 키워드 제안)
│   ├── models.dart           # JSON → 객체 (Reference · Board · Memo)
│   ├── widgets.dart          # LoadingView · ErrorView · EmptyView · 레퍼런스 카드 · RefImage · AiBadge
│   └── screens/
│       ├── home_screen.dart           # H-1 홈 — 질문 하나 + 입력창, + 옵션(찾기 · 저장 · 메모)
│       ├── search_result_screen.dart  # H-2 찾은 레퍼런스 — GET /references?q=
│       ├── boards_screen.dart         # B-1 보드 목록 — 사진 3장 꽂힌 보드 카드, 새 보드
│       ├── board_detail_screen.dart   # B-2 보드 갤러리 — 흑백 UI, 티켓 카드 넘겨 보기 · 뒤집기
│       ├── library_screen.dart        # L-1 보관함 — 레퍼런스 + 메모, 종류 · 태그 칩, 4상태
│       ├── export_screen.dart         # L-2 내보내기 — 다크패턴 예시 ✕/○ 토글
│       ├── save_sheet.dart            # M-1 저장 시트 — 사진첩 · AI 제안 · POST
│       └── reference_detail.dart      # 넓은 화면 오른쪽 2단 상세 (v1 S-2)
├── test/
│   ├── fakes.dart                # 가짜 Repository · 가짜 사진첩 · 탭 누르기 도우미
│   ├── widget_test.dart          # 3상태 화면 조각(로딩 · 오류→다시 시도 · 빈)
│   ├── library_states_test.dart  # L-1 보관함 4상태
│   ├── home_test.dart            # H-1 결정 AI 규칙 · + 옵션 · 메모 POST
│   ├── gallery_test.dart         # B-2 넘기기 · 뒤집기 · Reduce Motion
│   ├── save_sheet_test.dart      # M-1 입력 확인 · POST · 사진첩 · AI 제안
│   ├── save_suggestions_test.dart# M1-3 AI 제안 규칙
│   ├── export_test.dart          # L-2 ✕ 4단계 · ○ 한 번
│   ├── pixel_icon_test.dart      # 픽셀 아이콘 격자
│   ├── view_models_test.dart     # ViewModel 단위 테스트
│   └── shared_state_test.dart    # Provider 공유 상태 (옮기기 PATCH · 새 보드 POST)
├── mock_server/
│   ├── db.json               # [필수] GET 데이터 (references · boards · tags · aiTypeSuggestions)
│   ├── public/images/        # 레퍼런스 이미지 20장
│   ├── package.json          # json-server 0.17.4 고정 · npm start
│   ├── api/index.js · vercel.json   # (가산) 읽기 전용 배포
│   └── README.md
└── docs/
    ├── 디자인가이드.md       # 화면 목록 · 원칙 P01–P10 · 요소 분석 · 가이드 글 · 상태관리 포인트
    ├── 원칙카드.md           # 5칸 양식 (원칙 · 근거 · 적용 · 시연 · 판단) — P06
    ├── prompt-log.md         # 요청 · AI 결과 · 판단 · 이유
    ├── 셀프논증.md           # 셀프 논증 기록: 쟁점 7개
    ├── 자가평가.md           # 공개 배점 그대로 · 근거 위치
    ├── 메뉴구성도.png · 데모시나리오.md
    ├── 영상/                 # 데모 영상은 YouTube 링크(4장 데모 영상 · 배포)
    └── screenshots/          # README 스크린샷 (01_v1_current.jpg …) · 화면별 캡처
```

## 3. 화면 목록 ↔ 기획 문서 요소 번호

![메뉴 구성도](docs/메뉴구성도.png)

v2(기말) 기준. 요소 표는 `docs/디자인가이드.md` 0절.

| 화면 | 이름 (비즈니스 명칭) | 파일 | 전환 | 요소 번호 |
|---|---|---|---|---|
| H-1 | 홈 | `lib/screens/home_screen.dart` | 첫 화면 · 탭 | H1-1 ~ H1-6 · A-1 |
| H-2 | 찾은 레퍼런스 | `lib/screens/search_result_screen.dart` | 쌓기(push) | (v1 S6) |
| B-1 | 보드 목록 | `lib/screens/boards_screen.dart` | 탭 | B1-1 ~ B1-3 |
| B-2 | 보드 갤러리 | `lib/screens/board_detail_screen.dart` | 쌓기(push) | B2-1 ~ B2-6 |
| L-1 | 보관함 | `lib/screens/library_screen.dart` | 탭 | L1-1 ~ L1-5 |
| L-2 | 내보내기 (다크패턴 예시) | `lib/screens/export_screen.dart` | 쌓기(push) | L2-1 ~ L2-3 |
| M-1 | 저장 시트 | `lib/screens/save_sheet.dart` | 덮기(modal) | M1-0 ~ M1-6 |

## 4. 데모 영상 · 배포

- 데모 영상 1분: https://youtu.be/gx2-YEAUiAY
- 배포 URL: 앱 https://swatch-app-kappa.vercel.app · 데이터(GET만) https://swatch-mockserver.vercel.app
