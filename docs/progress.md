# progress.md — 커밋마다 한 줄 진행 기록

> 형식: `날짜 · 한 일 · 확인한 것(analyze/test/build) · 다음 할 일`
> 문서만 바꾼 커밋은 앱 코드가 그대로라 확인 칸에 "문서만"으로 적는다.

| 날짜 | 한 일 | 확인 | 다음 |
|---|---|---|---|
| 12/11 | AGENTS.md를 기말 규칙으로 개정 (중간 금지 규칙 삭제, 스타터 규칙) | 문서만 | CLAUDE.md 정리 |
| 12/14 | CLAUDE.md를 `@AGENTS.md` 한 줄로 | 문서만 | goal.md 다시 쓰기 |
| 12/14 | goal.md를 스타터 양식으로 (화면 5개 · S-7 내보내기 · 단계별 상태) | 문서만 | menu.md |
| 12/14 | menu.md: 고른 확장 2개 · 뺀 것 4개 | 문서만 | progress.md |
| 12/14 | progress.md 만들고 이번 커밋들 기록 | 문서만 | evidence.md |
| 12/14 | evidence.md 만들기 (발표 근거 모음) | 문서만 | .gitignore .env 확인 |
| 12/14 | .gitignore에 .env 추가 (비밀값 커밋 막기) | 문서만 | 12/12 단계: Repository · GET · 4상태 |
| 12/15 | 서버 주소 · 데모 스위치 · 이미지 주소를 `lib/config.dart` 한 곳으로 (main.dart const 경고 1건도 고침) | analyze 0 · test 3 통과 · build web | ReferenceRepository |
| 12/15 | `lib/data/reference_repository.dart`: ReferenceRepository(fetchAll · search · fetchByBoard) + Http 구현, 공통 GET은 `http_json.dart` | analyze 0 · test 3 통과 · build web | BoardRepository |
| 12/15 | `lib/data/board_repository.dart`: BoardRepository(fetchBoards · fetchTags · fetchTypeSuggestions) + Http 구현 | analyze 0 · test 3 통과 · build web | S-1 보관함을 Repository로 + 4상태 |
| 12/15 | S-1 보관함이 Repository를 생성자로 받음, FutureBuilder를 로딩 · 오류 · 빈 · 데이터 4갈래로 나누고 S1-6 주석 | analyze 0 · test 3 통과 · build web | 나머지 화면 + api.dart 삭제 |
| 12/15 | S-3 · S-4 · S-5 · S-6도 Repository로 바꾸고 `lib/api.dart` 삭제 (화면에서 http import 0줄) | analyze 0 · test 3 통과 · build web | 가짜 Repository로 4상태 테스트 |
| 12/15 | 다시 시도 버튼 버그 고침: `setState(() => _future = …)`가 Future를 돌려줘 오류가 나던 것을 { } 블록으로 (화면 5곳) | analyze 0 · test 3 통과 · build web | 가짜 Repository로 4상태 테스트 |
| 12/15 | `test/fakes.dart`(가짜 Repository) + `test/library_states_test.dart`: S-1 로딩 · 오류(다시 시도) · 빈 · 데이터(태그 거르기) 4개 | analyze 0 · test 7 통과 · build web | 문서 정리(goal 11절 · menu · evidence) |
| 12/15 | 문서 정리: goal 11절 단계 1 · 2 완료, README 구조에 config · data · test 반영, menu · evidence 한 줄씩 | 문서만 | 13일차: provider 추가 확인 → ViewModel |
| 12/16 | 모델에 toJson, Repository에 POST(레퍼런스 저장 · 새 보드) · PATCH(보드 옮기기) 추가, 가짜 Repository도 같이 | analyze 0 · test 7 통과 · build web | S-3 저장 시트 Form 검증 + POST |
| 12/16 | S-3 저장 시트를 Form으로: 제목 필수 · 이미지 링크 형식 · 저장 이유 10자 이상 validator, 저장하면 POST 후 보관함 다시 불러오기, 실패하면 시트 안에 안내 | analyze 0 · test 7 통과 · build web | provider + ViewModel |
| 12/16 | `test/save_sheet_test.dart`: validator 3개 + 빈 저장은 막힘 · 제대로 저장하면 POST되고 보관함에 바로 보임 | analyze 0 · test 12 통과 · build web | provider + ViewModel |
| 12/16 | S1-9 보드로 옮기기를 실제 PATCH로, S4-4 새 보드를 실제 POST로 (데모 SnackBar 문구 제거, 실패 안내 추가) | analyze 0 · test 12 통과 · build web | provider + ViewModel |
| 12/16 | provider 추가(은서 확인) + `lib/viewmodels/` ReferenceViewModel · BoardViewModel, ViewModel 단위 테스트 5개 | analyze 0 · test 17 통과 · build web | 화면을 ViewModel에 연결 |
| 12/16 | 화면을 ViewModel에 연결: MultiProvider로 ViewModel 2개를 한 번만 만들고, S-1 · S-3 · S-4 · S-5가 같은 상태를 봄. 보드 카드에 레퍼런스 개수, 생성자로 Repository 넘기던 코드 제거 | analyze 0 · test 17 통과 · build web | 공유 상태 테스트 |
| 12/16 | 보드 탭에서 보드를 누를 때 나던 Hero 태그 중복 오류 고침: 탭 두 개의 FAB(저장 · 새 보드)에 서로 다른 heroTag | analyze 0 · test 17 통과 · build web | 공유 상태 테스트 |
| 12/16 | `test/shared_state_test.dart`: S-1에서 옮기면 S-4 개수 · S-5 상세가 바로 바뀜(GET 1번), S-4 새 보드 POST | analyze 0 · test 19 통과 · build web | 문서 정리 |
| 12/16 | 문서 정리: goal 4절 · 11절 단계 3 완료, README 구조(viewmodels · 테스트 · 패키지 2개), mock_server README(POST · PATCH, db.json 변경 주의), menu 체크, evidence 3줄 | 문서만 | 14일차: 디자인 업그레이드 (은서 레퍼런스) |
| 12/20 | 디자인 가이드에 v2 기준(0절) 추가: 색 · 흑백 규칙, 화면 8개(H · B · L · M), 요소 번호, 움직임 2개. v1 표는 기록으로 남김 | 문서만 | goal · menu 화면 표 맞추기 |
| 12/20 | goal 4절 화면 표 · 7~9절과 menu를 v2 화면 번호로 맞춤, 핀 · 공유 · 기록은 이번 범위에서 뺀 것으로 기록 | 문서만 | 테마 · 픽셀 아이콘 |
| 12/20 | v2 색 · 글꼴 테마(theme.dart) 추가, Space Mono 글꼴 | analyze 0 · test 19 · build web 성공 | 픽셀 아이콘 |
| 12/20 | 픽셀 아이콘 8개(PixelIcon · PixelTile) CustomPainter로 추가 + 테스트 2개 | analyze 0 · test 21 · build web 성공 | 탭 3개 골격 + 홈 |
| 12/20 | H-1 홈(입력창 · + 옵션 · 결정 AI 안내 · 메모 POST /memos) + 탭 3개 픽셀 타일(A-1), Memo 모델 · Repository · ViewModel, 테스트 3개 | analyze 0 · test 24 · build web 성공 | 보드 목록 · 보관함 새 디자인 |
| 12/20 | B-1 보드 목록(색 타일 위 사진 3장 꽂힌 카드) · L-1 보관함(종류 칩 · 메모 카드 섞기) 새 디자인 | analyze 0 · test 24 · build web 성공 · 웹 캡처 확인 | B-2 보드 갤러리 |
| 12/20 | B-2 보드 갤러리: 흑백 UI · 티켓 카드 넘겨 보기(그림 위 원본 비율, 코멘트 3줄 아래) · 뒤집기 애니메이션 · 썸네일 독, 보관함 카드 → 갤러리, 테스트 2개 | analyze 0 · test 26 · build web 성공 · 웹 캡처 확인 | 저장 시트 사진첩 첨부 + AI 제안 |
| 12/20 | M-1 저장 시트: 사진첩에서 고르기(image_picker, data URL 저장) · 왜 좋았나요? · AI 제안(보드 · 키워드 · 유형, 눌러야 반영) · 저장 도토리 애니메이션, 고른 칩 글씨 색 고침, 테스트 3개 | analyze 0 · test 29 · build web 성공 · 웹 캡처 확인 | L-2 다크패턴 내보내기 |
| 12/20 | L-2 내보내기: '다크패턴 예시' 표시 + ✕/○ 토글. ✕ 4단계(죄책감 · 필수 설문 · 7일 대기 · 끝), ○ 한 번에 내보내기(데모). 보관함 '내보내기' 버튼, 테스트 2개 | analyze 0 · test 31 · build web 성공 · 웹 캡처 확인 | PR · 실기기 확인 |
| 12/20 | README 폴더 구조 · 화면 표를 v2(H · B · L · M)로, mock_server README에 /memos 추가 | 문서만 | PR · 실기기 확인 |
| 12/20 | 결정 AI 자리(AiRepository) 추가: 지금은 준비된 답(PreparedAiRepository) + 'AI가 고르는 중…' 로딩, 화면에 '(준비된 답)' 표시. 실제 AI는 이 Repository만 바꾸면 됨. 테스트 1개 | analyze 0 · test 32 · build web 성공 | 폰 데모 · 사용자 리뷰 |
| 12/20 | 정정: 1b9f228~48e1ea4 커밋 10개는 화면 단위로 크게 묶었고, 실패→고침 과정과 은서 검사 단계가 git에 없음. AI 줄 '버림' 칸 일부(아이콘 패키지 · 글꼴 여러 개 · 화면 수 늘리기 · 카드 3D · 보관함 칩 두 줄 · 첨부 버튼 · 가짜 결제 · 서버 파일 API 안)는 실제로 나온 제안이 아니었음. 히스토리는 규칙(3절)대로 고치지 않고 이 줄로 정정. 이후 작은 단위 · 은서 검사 · fix 커밋 · 커밋 본문에 왜 | 문서만 | 폰 데모 · 사용자 리뷰 |
| 12/20 | 은서 검사(맥, swatch-demo): analyze 0 · test 32 통과 · build web 성공. 화면 검사 1: 홈 글자가 많다 → 입력창 예시를 '핑크색 레퍼런스 찾아줘.'로 | analyze 0 · test 32 · build web 성공 | 화면 검사 계속 |
| 12/20 | 화면 검사 2: H1-2 제목 아래 설명 줄 삭제(은서: 둘 다 지워줘) | analyze 0 · test 32 · build web 성공 | H1-5 안내 줄 |
| 12/20 | 화면 검사 2: H1-5 입력창 아래 기본 안내 줄 숨김. 적기 시작하면 AI 고른 모드 '(준비된 답)'은 그대로 보임 | analyze 0 · test 32 · build web 성공 | 다음 화면 검사 |
| 12/20 | 은서 검사 3: 갤러리(B-2)에 삭제 버튼 추가. 확인 창(취소 · 삭제 같은 크기) → DELETE /references/<id> → 보드 · 보관함에서 바로 빠짐. 테스트 1개 | analyze 0 · test 33 · build web 성공 | 공유 버튼 |
| 12/20 | 은서 검사 3: 갤러리(B-2)에 공유 버튼 추가. 제목 · 코멘트 · 이미지 링크를 클립보드에 복사(패키지 없이). 테스트 1개 | analyze 0 · test 34 · build web 성공 | share_plus 여부 · 다크패턴 다시 고르기 |
| 12/20 | 은서 검사 3: 다크패턴을 '특정옵션 사전선택'으로 바꿈(은서 선택). 갤러리 공유 → M-2 공유 시트: ✕는 '공개 갤러리에도 올리기' · '추천 문구' 미리 켜짐 + 설명 작고 흐림, ○는 꺼짐. 실제 업로드 없음(복사만). 테스트 1개 고침 | analyze 0 · test 34 · build web 성공 | 내보내기 다크패턴 빼기 |
| 12/20 | L-2 내보내기 화면 · 테스트 삭제, 보관함의 '내보내기' 버튼 삭제 → 다크패턴 예시는 M-2 공유 시트 1곳만 | analyze 0 · test 32 · build web 성공 | 문서(AGENTS · goal · 디자인가이드) 고치기 |
| 12/20 | 문서: 다크패턴을 특정옵션 사전선택(M-2 공유 시트)으로 — AGENTS.md 5절 · goal.md 4·5·8절 · menu.md · 디자인가이드(M-2 · B2-6~8 추가, L-2 삭제) · README 화면 표 | 문서만 | 은서 화면 확인 |
| 12/20 | 은서 검사 4: 보관함(L-1) 제목 줄에 '선택' 버튼(L1-6). 누르면 선택 모드 → 카드 여러 개 탭 → 보드로 옮기기 · 삭제. 원래는 길게 누르기로만 들어가서 안 보였음. 테스트 1개 | analyze 0 · test 33 · build web 성공 | 보관함 삭제 실제 DELETE |
| 12/20 | 보관함 여러 개 삭제를 실제로 지우게 고침: 데모 SnackBar만 띄우던 것을 DELETE /references/<id>로. 실패하면 남은 선택 유지. 테스트 1개 | analyze 0 · test 34 · build web 성공 | 보드 편집 |
| 12/20 | 은서 검사 4: 보드 목록(B-1)에 '편집' 버튼(B1-4). 편집 중 카드 위 ✎(이름 · 설명 바꾸기, PATCH /boards) · 🗑(보드 삭제, 확인 후 DELETE /boards — 레퍼런스는 남김). 새 보드 창과 입력 창을 같이 씀. 처음 analyze 1 issue(if 중괄호) → 고친 뒤 통과. 테스트 1개 | analyze 0 · test 35 · build web 성공 | 디자인 가이드 번호 추가 |
| 12/20 | 문서: 디자인 가이드에 B1-4(보드 편집) · L1-6(선택 버튼) 추가, README 화면 표 번호 범위 맞춤 | 문서만 | 은서 화면 확인 |
| 12/21 | 아키텍처 문서: 3층 구조 그림 · 4상태 그림 · 데이터 흐름 3개(저장 POST · 정리 PATCH/DELETE · 홈 결정 AI) Mermaid + 발표용 PNG 5장 | 문서만 (mermaid-cli로 5장 모두 그려지는 것 확인) | 스토어 페이지 |
| 12/21 | v2 화면 캡처 9장(홈 · 홈 AI 모드 · 보드 목록 · 갤러리 앞/뒤 · 공유 시트 ✕/○ · 보관함 · 저장 시트) — 웹 빌드 + json-server로 390×844에서 찍음 | 문서만 (build web 성공한 빌드로 찍음) | 스토어 페이지 |
| 12/21 | 스토어 페이지 초안: 이름 · 부제 · 짧은/자세한 설명 · 키워드 · 스크린샷 6장 순서와 문구 · 새 기능 · 개인정보 칸 | 문서만 | 리뷰 질문지 |
| 12/21 | 사용자 리뷰 질문지 · 기록표: 과제 4개(저장 · 갤러리 · 홈 찾기 · 여러 개 옮기기) + 공유 ✕ 알아채는지, 질문 5개, 결과 → 고친 것 표 | 문서만 | README 정리 |
| 12/21 | README 정리: 스크린샷을 v2로(다크패턴 ✕/○ 비교 포함), 기말에서 새로 넣은 것 표(결정 AI · 애니메이션 · 다크패턴 · 쓰기 · 사진첩), 아이폰 실행 줄, 구조에 DELETE · ai_repository · 새 문서 | 문서만 | 포트폴리오 초안 |
| 12/21 | 포트폴리오 초안: 한눈에 · 11~15주 표(주차는 추정, 수업 주제는 은서가 채움) · 기말 요구별 위치 · 회고(잘된 점 2 · 아쉬운 점 3, 은서 문체) · AI와 일한 방식 | 문서만 | PR · 12/21 아이폰 데모 |
