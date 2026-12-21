# evidence.md — 발표 근거 모음

> 발표(6분 영상)와 README 5절에서 쓸 근거를 생길 때마다 한 줄씩 쌓는다.
> 실명 · 학번 · 연락처는 적지 않는다. 사용자는 "사용자 A"처럼 적는다.

| 날짜 | 근거 (캡처 · 리뷰 · 수치 · 비교) | 어디에 쓰나 (발표 구간 · goal.md 절) | 파일 · 링크 |
|---|---|---|---|
| 12/14 | 문제 근거 리뷰: "사진마다 구체적으로 메모를 하고 싶습니다" (26.1.16) · "찾고 싶은 핀이 어디 있는지 잘 모르겠어요" (26.8.14) | ① 문제 · goal 2절 | `docs/goal.md` |
| 12/14 | 중간(v2) 화면 캡처: 보관함 · 로딩 · 오류 · 빈 보드 · 검색 결과 없음 | ③ 데모 전후 비교 · 4상태 | `docs/screenshots/` |
| 12/15 | 4상태 테스트가 실제 버그를 찾음: 다시 시도 버튼이 `setState() callback argument returned a Future` 오류를 냄 → 화면 5곳 고침. 가짜 Repository 테스트의 효과 | ④ AI 협업 · 테스트 · menu "더 단단하게" | `test/library_states_test.dart` · fix 커밋 |
| 12/15 | 화면에서 http 호출 0곳 (`grep -rn "package:http" lib/screens` 0줄), 서버 호출은 `lib/data/` 두 Repository에만 | ⑤ 아키텍처 그림 · 데이터 흐름 | `lib/data/` |
| 12/16 | 공유 상태 근거: S-1에서 보드를 옮기면 GET을 다시 하지 않고(테스트에서 GET 1번 확인) S-4 개수 · S-5 상세가 바뀜 | ⑤ 아키텍처 · 데이터 흐름(Provider) | `test/shared_state_test.dart` |
| 12/16 | 테스트가 찾은 두 번째 버그: 탭 두 화면의 FAB Hero 태그가 겹쳐 보드 상세로 갈 때 오류 → heroTag로 고침 | ④ AI 협업 · 테스트 | fix 커밋 · `test/shared_state_test.dart` |
| 12/16 | 저장 이유 입력 확인: 비우거나 10자 미만이면 저장 안 됨 (goal 3절 "이유가 서버에 남는다"의 품질 장치) | ③ 데모 · menu "더 단단하게" | `test/save_sheet_test.dart` |
| 12/21 | v2 화면 캡처 9장 — 다크패턴 ✕/○ 비교 2장(06 · 07) 포함 | ③ 데모 · 스토어 페이지 · README | `docs/screenshots/v2/` |
| 12/21 | 사용자 리뷰 3명 9개: 좋음 6(아이콘 · 보드 썸네일 · 뒤집기 회고 · 공유 · 갤러리 · 미니멀) / 고칠 것 3(키보드 · 홈 문구 · 첫 안내) | ⑥ 사용자 리뷰 · 회고 | `docs/사용자리뷰.md` |
