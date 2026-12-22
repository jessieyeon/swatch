# 스와치 v2

## 1. 앱 소개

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
v2(기말) 화면. 전체 캡처는 [docs/screenshots/v2](docs/screenshots/v2), 중간(v1) 캡처는 [docs/screenshots](docs/screenshots).

| H-1 홈 | M-1 저장 시트 | B-2 보드 갤러리 | B-2 뒤집기 | L-1 보관함 |
|---|---|---|---|---|
| <img src="docs/screenshots/v2/02_홈_AI.jpg" width="150" alt="홈 — AI가 모드를 고름"> | <img src="docs/screenshots/v2/09_저장시트.jpg" width="150" alt="저장 시트"> | <img src="docs/screenshots/v2/04_갤러리.jpg" width="150" alt="보드 갤러리"> | <img src="docs/screenshots/v2/05_갤러리_뒷면.jpg" width="150" alt="카드 뒷면"> | <img src="docs/screenshots/v2/08_보관함.jpg" width="150" alt="보관함"> |
| 입력 하나 → AI가 찾기 · 저장 · 메모 중 하나를 고름 | 사진첩 · 이유 · AI 보드/키워드 제안 | 흑백 UI, 그림은 원래 색 | 내 노트 · 태그 · 출처 | 레퍼런스 + 메모 |

**다크패턴 예시 (M-2 공유 시트, 특정옵션 사전선택)** — ✕ 다크패턴 / ○ 정직한 버전

| ✕ 미리 켜짐 · 설명 흐림 | ○ 꺼진 채 시작 · 설명 또렷 |
|---|---|
| <img src="docs/screenshots/v2/06_공유시트_다크패턴.jpg" width="200" alt="공유 시트 다크패턴"> | <img src="docs/screenshots/v2/07_공유시트_정직한버전.jpg" width="200" alt="공유 시트 정직한 버전"> |

### 설명
1. 포스터 · 웹/앱 디자인 · 타이포그래피 레퍼런스를 모으면서, 어떤 점이 좋았는지 저장 이유를 함께 기록하는 앱이다.
2. 현행 Pinterest는 저장은 쉽지만 다시 찾기 어렵고(저니 감정 최저점 — “찾고 싶은 핀이 어디 있는지 잘 모르겠어요” 2026-08-14 ★5), 내 보드에 추천 · 광고가 끼어들며, 저장한 이유를 남길 곳이 없다.
3. 핵심 가치: 모으고(사진첩에서 고르며 이유를 남긴다) · 찾고(홈 입력 하나로, 이유 · 태그로) · 넘겨 본다(보드를 갤러리처럼).

### 기말(v2.0)에서 새로 넣은 것

| 무엇 | 화면 · 요소 번호 | 기말 요구 |
|---|---|---|
| 결정 AI — 입력을 보고 찾기 · 저장 · 메모를 먼저 고름, 저장할 때 보드 · 키워드 제안 (준비된 답, AI 표시, 눌러야 반영) | H1-5 · M1-3 | Decision model · AI 협업 |
| 애니메이션 2개 — 저장 도토리 · 카드 뒤집기 (Reduce Motion 존중) | M1-5 · B2-2 | 애니메이션 |
| 다크패턴 예시 1개 — 공유 시트의 특정옵션 사전선택, ✕/○ 토글 | M2-1 ~ M2-4 | 다크패턴 |
| 쓰기 — POST(저장 · 메모 · 새 보드) · PATCH(옮기기 · 보드 편집) · DELETE(삭제 · 보드 삭제) | `lib/data/` | json-server 쓰기 |
| 사진첩에서 고르기 (image_picker) | M1-1 | 실기기 기능 |

### 데모 영상 · 배포

- 중간(v1) 데모 영상 1분: https://youtu.be/gx2-YEAUiAY
- 기말(v2.0) 발표 영상: https://youtu.be/MFktLLR1Cmc
- 기말(v2.0) 아이폰 실기기 영상: https://youtube.com/shorts/rydQtbY6yaQ
- 기말(v2.0) 발표 자료: [docs/발표자료.pdf](docs/발표자료.pdf)
- 배포 URL: 앱 https://swatch-app-kappa.vercel.app · 데이터(GET만) https://swatch-mockserver.vercel.app

## 2. 문제와 목적

- **누구의 어떤 순간**: 기획자 · 개발자가 프로젝트를 시작하며 모아 둔 레퍼런스를 다시 꺼낼 때, 저장한 이유가 기억나지 않아 활용하지 못한다.
- **근거 (Pinterest 리뷰)**
  - "이 사진의 어떤 점이 좋았는지 사진마다 구체적으로 메모를 하고 싶습니다" (2026-01-16)
  - "보드에 핀이 너무 쌓이다보니까 찾고 싶은 핀이 어디 있는지 잘 모르겠어요." (2026-08-14, 저니 감정 최저점)
- **목적**: 저장할 때 이유를 남기고, 그 이유로 레퍼런스를 다시 찾게 한다.

| 이뤘는지 판단하는 기준 ([goal.md](docs/goal.md) 3절) | 결과 |
|---|---|
| 저장할 때 적은 이유가 서버에 남고(POST) 상세 · 검색에서 다시 보인다 | 확인 — 저장한 이유 속 단어로 검색해 찾음 |
| AI가 제안한 보드 · 키워드는 사용자가 확인한 것만 저장된다 | 확인 — `test/save_sheet_test.dart` |
| 키워드로 알맞은 레퍼런스가 나오고 만족도 3/5 이상 | 확인 — 검색 동작, 리뷰 3명 만족도 5.0 · 4.5 · 5.0 (평균 4.8) |

## 3. 사용 기술

| 기술 | 무엇에 썼나 | 파일 |
|---|---|---|
| Stateless · Stateful 위젯 | 화면 조각은 Stateless, 입력 · 넘기기처럼 화면 안에서 바뀌는 것은 Stateful | `lib/widgets.dart` · `lib/screens/` |
| Future · async/await | 서버 읽기 · 쓰기, 타임아웃, 결정 AI 로딩 | `lib/data/` |
| Form 검증 | 제목 필수, 저장 이유 10자 이상, 이미지 링크 형식 | `lib/screens/save_sheet.dart` |
| 4상태 (로딩 · 오류 · 빈 · 데이터) | 검색 결과는 `FutureBuilder`, 보관함 · 보드는 ViewModel 상태 | `lib/screens/search_result_screen.dart` · `library_screen.dart` |
| Provider + ChangeNotifier | 저장 · 옮기기 결과를 홈 · 보드 · 보관함이 같이 봄 | `lib/viewmodels/` · `lib/main.dart` |
| json-server 0.17.4 + http | GET · POST · PATCH · DELETE | `mock_server/db.json` · `lib/data/` |
| image_picker | 사진첩에서 레퍼런스 고르기 | `lib/data/photo_source.dart` |
| 애니메이션 + Reduce Motion | 저장 도토리(저장이 끝났다는 결과를 알림), 카드 뒤집기(앞의 그림과 뒤의 코멘트가 같은 카드임을 보임) | `lib/acorn_drop.dart` · `lib/screens/board_detail_screen.dart` |

## 4. 설계와 구현

### 아키텍처

화면(View) → ViewModel → Repository → json-server 3층이다. 화면은 상태를 읽기만 하고 서버 호출은 Repository에만 있다. 전체 그림과 데이터 흐름 3개는 [docs/아키텍처.md](docs/아키텍처.md)에 있다.

![3층 구조](docs/아키텍처그림/1_3층구조.png)

### 폴더 구조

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
│   ├── data/                 # Repository — 서버 호출(GET · POST · PATCH · DELETE)은 여기에만
│   │   ├── reference_repository.dart  # GET /references · POST(저장) · PATCH(보드 옮기기) · DELETE
│   │   ├── board_repository.dart      # GET /boards · /tags · /aiTypeSuggestions · POST · PATCH · DELETE /boards
│   │   ├── memo_repository.dart       # GET · POST /memos (H-1 메모)
│   │   ├── photo_source.dart          # 사진첩에서 고르기(image_picker) → data URL
│   │   ├── ai_repository.dart         # 결정 AI 자리 — 지금은 준비된 답(PreparedAiRepository)
│   │   └── http_json.dart             # 공통 GET · POST · PATCH · DELETE (타임아웃 · UTF-8 · DEMO_STATE)
│   ├── viewmodels/           # Provider(ChangeNotifier) — 화면 여러 개가 같이 보는 상태
│   │   ├── reference_view_model.dart  # 레퍼런스 목록 · 4상태 · 태그 · 저장 · 옮기기 · 보드별 개수
│   │   ├── board_view_model.dart      # 보드 · 태그 목록 · 새 보드 · 편집 · 삭제
│   │   ├── memo_view_model.dart       # 메모 목록 · 4상태 · 메모 남기기
│   │   ├── home_view_model.dart       # H-1 입력 · 모드 · 결정 AI(찾기/저장/메모 고르기)
│   │   └── save_suggestions.dart      # M1-3 결정 AI(보드 · 키워드 제안)
│   ├── models.dart           # JSON → 객체 (Reference · Board · Memo)
│   ├── widgets.dart          # LoadingView · ErrorView · EmptyView · 레퍼런스 카드 · RefImage · AiBadge
│   └── screens/
│       ├── home_screen.dart           # H-1 홈 — 질문 하나 + 입력창, 모드 칩(저장 · 찾기 · 메모)
│       ├── search_result_screen.dart  # H-2 찾은 레퍼런스 — GET /references?q=
│       ├── boards_screen.dart         # B-1 보드 목록 — 사진 3장 꽂힌 보드 카드, 새 보드
│       ├── board_detail_screen.dart   # B-2 보드 갤러리 — 흑백 UI, 티켓 카드 넘겨 보기 · 뒤집기
│       ├── library_screen.dart        # L-1 보관함 — 레퍼런스 + 메모, 종류 · 태그 칩, 4상태
│       ├── share_sheet.dart           # M-2 공유 시트 — 다크패턴 예시(특정옵션 사전선택) ✕/○ 토글
│       ├── save_sheet.dart            # M-1 저장 시트 — 사진첩 · AI 제안 · POST
│       └── reference_detail.dart      # 넓은 화면 오른쪽 2단 상세 (v1 S-2)
├── test/
│   ├── fakes.dart                # 가짜 Repository · 가짜 사진첩 · 탭 누르기 도우미
│   ├── widget_test.dart          # 3상태 화면 조각(로딩 · 오류→다시 시도 · 빈)
│   ├── library_states_test.dart  # L-1 보관함 4상태
│   ├── home_test.dart            # H-1 결정 AI 규칙 · 모드 칩 · 메모 POST
│   ├── gallery_test.dart         # B-2 넘기기 · 뒤집기 · Reduce Motion
│   ├── save_sheet_test.dart      # M-1 입력 확인 · POST · 사진첩 · AI 제안
│   ├── save_suggestions_test.dart# M1-3 AI 제안 규칙
│   ├── pixel_icon_test.dart      # 픽셀 아이콘 격자
│   ├── view_models_test.dart     # ViewModel 단위 테스트
│   └── shared_state_test.dart    # Provider 공유 상태 (옮기기 PATCH · 새 보드 POST)
├── mock_server/
│   ├── db.json               # [필수] 데이터 (references · boards · tags · aiTypeSuggestions · memos)
│   ├── public/images/        # 레퍼런스 이미지 20장
│   ├── package.json          # json-server 0.17.4 고정 · npm start
│   ├── api/index.js · vercel.json   # (가산) 읽기 전용 배포
│   └── README.md
└── docs/
    ├── 아키텍처.md           # 3층 구조 그림 · 4상태 · 데이터 흐름 3개 (PNG: 아키텍처그림/)
    ├── 스토어페이지.md       # 스토어 페이지
    ├── 발표자료.pdf         # 기말 발표 자료 (11장)
    ├── 사용자리뷰.md         # 리뷰 질문지 · 기록표
    ├── progress.md · evidence.md · goal.md · menu.md   # 기말 진행 기록 · 발표 근거 · 계획
    ├── 디자인가이드.md       # 화면 목록 · 원칙 P01–P10 · 요소 분석 · 가이드 글 · 상태관리 포인트
    ├── 원칙카드.md           # 5칸 양식 (원칙 · 근거 · 적용 · 시연 · 판단) — P06
    ├── prompt-log.md         # 요청 · AI 결과 · 판단 · 이유
    ├── 셀프논증.md           # 셀프 논증 기록: 쟁점 7개
    ├── 자가평가.md           # (중간고사) 공개 배점 그대로 · 근거 위치
    ├── 메뉴구성도.png · 데모시나리오.md   # (중간고사)
    ├── 영상/                 # 데모 영상은 YouTube 링크(README 1절)
    └── screenshots/          # v1 화면별 캡처 · v2/ 기말 캡처 19장
```

### 화면 목록 ↔ 기획 문서 요소 번호

![메뉴 구성도](docs/메뉴구성도.png)

v2(기말) 기준. 요소 표는 `docs/디자인가이드.md` 0절.

| 화면 | 이름 (비즈니스 명칭) | 파일 | 전환 | 요소 번호 |
|---|---|---|---|---|
| H-1 | 홈 | `lib/screens/home_screen.dart` | 첫 화면 · 탭 | H1-1 ~ H1-6 · A-1 |
| H-2 | 찾은 레퍼런스 | `lib/screens/search_result_screen.dart` | 쌓기(push) | (v1 S6) |
| B-1 | 보드 목록 | `lib/screens/boards_screen.dart` | 탭 | B1-1 ~ B1-4 |
| B-2 | 보드 갤러리 | `lib/screens/board_detail_screen.dart` | 쌓기(push) | B2-1 ~ B2-8 |
| L-1 | 보관함 | `lib/screens/library_screen.dart` | 탭 | L1-1 ~ L1-6 |
| M-2 | 공유 시트 (다크패턴 예시) | `lib/screens/share_sheet.dart` | 덮기(bottom sheet) | M2-1 ~ M2-4 |
| M-1 | 저장 시트 | `lib/screens/save_sheet.dart` | 덮기(modal) | M1-0 ~ M1-6 |

## 5. 검증과 고찰

### 실기기 결과
아이폰에 설치해 사용자 리뷰와 데모를 진행했다. 서버는 맥의 json-server를 쓰고 아이폰은 핫스팟으로 연결했다. 영상 링크는 1절에 있다.

| 설치한 아이폰 | 화면 녹화 첫 장면 |
|---|---|
| <img src="docs/screenshots/v2/19_아이폰설치사진.jpg" width="200" alt="스와치를 설치해 켠 아이폰 사진"> | <img src="docs/screenshots/v2/18_아이폰실기기.jpg" width="150" alt="아이폰 실기기 홈 화면"> |

### 쓰기와 4상태

| 입력 확인 | 저장 후 (POST) | 옮기기 전 | 옮긴 후 (PATCH) |
|---|---|---|---|
| <img src="docs/screenshots/v2/11_입력확인.jpg" width="150" alt="빈 칸으로 저장하면 막힘"> | <img src="docs/screenshots/v2/12_저장후_POST.jpg" width="150" alt="저장한 카드가 보관함 맨 앞에 보임"> | <img src="docs/screenshots/v2/13_옮기기전.jpg" width="150" alt="브랜딩 보드 0개"> | <img src="docs/screenshots/v2/14_옮긴후_PATCH.jpg" width="150" alt="브랜딩 보드 1개"> |
| 비워 두면 저장되지 않음 | 보관함 맨 앞에 바로 보임 | 브랜딩 0개 | 브랜딩 1개 |

| 로딩 | 오류 | 빈 | 데이터 |
|---|---|---|---|
| <img src="docs/screenshots/v2/15_불러오는중.jpg" width="150" alt="보관함을 불러오는 중"> | <img src="docs/screenshots/v2/16_오류.jpg" width="150" alt="불러오지 못했어요 · 다시 시도"> | <img src="docs/screenshots/v2/17_빈상태.jpg" width="150" alt="아직 모은 레퍼런스가 없어요"> | <img src="docs/screenshots/v2/08_보관함.jpg" width="150" alt="보관함 데이터"> |

### 사용자 리뷰 (3명 · 의견 9개)

| 의견 | 판단 | 바꾼 것 |
|---|---|---|
| 키보드를 다시 없앨 수 없다 | 반영 | 입력칸 바깥을 누르면 닫힘 (`9e22fd0`) |
| 첫 화면이 Pinterest처럼 찾는 앱으로 보인다 | 반영 | 홈 질문을 '모으기' 중심으로 (`c893200`) |
| 처음 쓰는 사람을 위한 안내가 필요하다 | 반영 | 홈 ? 버튼과 사용 안내 시트 (`44a7598`) |
| 아이콘 · 보드 썸네일 · 뒤집기 · 공유 · 갤러리 · 미니멀한 화면이 좋다 (6개) | 유지 | 없음 |

만족도는 5점 만점에 5.0, 4.5, 5.0으로 평균 4.8이었고 목표로 정한 3점을 넘었다. 보류하거나 반영하지 않은 의견은 없다. 원문은 [docs/사용자리뷰.md](docs/사용자리뷰.md)에 있다.

### 고찰
가장 크게 배운 것은 테스트를 모두 통과해도 사용자가 겪는 문제는 남는다는 점이다. 키보드가 닫히지 않는 문제는 웹에서는 보이지 않다가 아이폰에서만 드러났다. 첫 화면이 찾는 앱으로 보인다는 문제는 만든 사람에게는 익숙해서 알아차리기 어려웠다. 다크패턴도 처음에는 내보내기 화면의 탈퇴 방해로 만들었지만 내보내기는 앱을 떠나는 일이 아니기 때문에 공유할 때의 특정옵션 사전선택으로 바꾸었다. 자세한 회고는 [docs/포트폴리오.md](docs/포트폴리오.md) 4절에 있다.

### 알려진 한계
- 결정 AI는 실제 모델이 아니라 규칙으로 고른 준비된 답이다. 화면에도 그렇게 표시한다.
- json-server가 켜져 있어야 저장된다. 배포한 데이터 서버는 읽기(GET)만 된다.
- 저장한 뒤에는 저장 이유를 고칠 수 없다.
- 만족도는 세 명에게만 받은 점수라 다른 사용자도 같을지는 알 수 없다.

## 6. 실행 방법 — 터미널 2개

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
flutter run --dart-define=API_BASE=http://<맥 IP>:3000   # 아이폰 실기기 (맥과 같은 와이파이)
```

### 상태 화면 시연 — `DEMO_STATE`

```bash
flutter run -d chrome --dart-define=DEMO_STATE=loading   # 2초 로딩 (slow 도 같음)
flutter run -d chrome --dart-define=DEMO_STATE=error     # 오류 + 다시 시도
flutter run -d chrome --dart-define=DEMO_STATE=empty     # 빈 상태
```

## 7. 참고 자료와 AI 사용 기록

- Flutter 공식 문서 https://docs.flutter.dev · provider https://pub.dev/packages/provider · http https://pub.dev/packages/http · image_picker https://pub.dev/packages/image_picker
- json-server 0.17.4 https://github.com/typicode/json-server/tree/v0.17.4
- 교수 스타터 https://github.com/hongsw/gai3008-final-starter — 3층 구조와 문서 양식(AGENTS · goal · menu · progress)을 가져옴

| AI 도구 | 받아들임 | 고침 | 버림 |
|---|---|---|---|
| Claude Code (구현) | 3층 구조, Form 검증, 저장 · 옮기기, 카드 뒤집기 코드 | 다시 시도 버튼 오류, 탭 버튼 Hero 태그 중복, 흉내만 내던 보관함 삭제 | 내보내기 화면의 '취소 · 탈퇴 방해' 다크패턴 |
| Claude Code (문서) | 아키텍처 그림, 리뷰 정리, 회고 초안 | 읽기 어려운 화면 이동 선을 그림에서 뺌 | 없음 |

커밋마다 마지막 `AI:` 줄에 남겼다. 12/20 앞부분 커밋의 '버림' 칸 일부는 실제 제안이 아니어서 [docs/progress.md](docs/progress.md)에 정정했다. 중간고사 때의 AI 기록은 [docs/prompt-log.md](docs/prompt-log.md)에 있다.
