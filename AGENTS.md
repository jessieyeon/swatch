# AGENTS.md — 스와치 기말 작업 규칙

이 저장소에서 일하는 AI 도구(Claude Code, Codex, Cursor, Copilot 등)는 아래 규칙을 따른다.
사람(저장소 주인 은서)이 직접 지시하면 그 지시가 우선한다.
출처: 교수 스타터 `hongsw/gai3008-final-starter`의 AGENTS.md를 스와치에 맞게 고침.

## 1. 만들고 확인하는 순서
1. 작은 단위로 고친다 (화면 1개, 기능 1개). 한 번에 화면 하나, 위젯 트리를 먼저 보여 준다.
2. 아래 3개가 모두 통과하면 **그때 커밋한다.** 하나라도 실패하면 커밋하지 않고 고친다.
   ```bash
   flutter analyze      # 0 issue
   flutter test         # 모두 통과
   flutter build web    # 성공
   ```
3. 커밋할 때마다 `docs/progress.md`에 한 줄을 추가한다.
4. 발표에 쓸 근거(캡처, 리뷰, 수치)가 생기면 `docs/evidence.md`에 한 줄 남긴다.

## 2. 커밋 메시지
- 커밋은 은서 이름으로 한다.
- 첫 줄: 무엇을 했는지 한 줄 (예: `feat: 보드 목록 Provider 연결`)
- **마지막 줄은 반드시 AI 기록 형식:**
  ```
  AI: 도구 / 받아들임 / 고침 / 버림
  ```
  예: `AI: Claude Code / 보관함 FutureBuilder 구조 받아들임 / 오류 문구 고침 / 애니메이션 3개 제안은 버림`
- AI를 쓰지 않았으면 `AI: 사용 안 함`.

## 3. 하지 않는 것 (기록을 지우거나 고치는 명령 금지)
- `git push --force` / `git push -f`
- `git rebase`
- `git reset --hard`
- `git commit --amend`
- 실수했으면 **새 커밋으로 되돌린다** (`git revert` 또는 고친 커밋 추가).

## 4. 코드 규칙
- 이름은 디자인 가이드(`docs/디자인가이드.md`)의 비즈니스 명칭과 요소 번호(S1-3 등)에 맞추고, 코드 주석에도 같은 번호를 단다.
- 서버는 **json-server만** 쓴다(`mock_server/`). Firebase 등 다른 백엔드를 넣지 않는다.
- 상태는 `Provider` + `ChangeNotifier`(lib/viewmodels/). 화면은 상태를 읽기만, 바꾸기는 ViewModel 메서드로.
- 서버 호출(GET · POST · PATCH)은 Repository(lib/data/)에만 둔다. 화면에서 `http`를 직접 부르지 않는다.
- 서버 주소는 `lib/config.dart` 한 곳에서만 정한다.
- 로딩 · 오류 · 빈 · 데이터 4상태를 화면에 보이게 유지한다.
- 움직임을 넣으면 `MediaQuery.disableAnimations`(Reduce Motion)를 존중하고, "왜 움직이나"를 주석 한 줄로 남긴다.
- 핵심 위치에 짧은 한국어 주석을 단다.
- 새 기능에는 가능하면 테스트를 추가한다(test/fakes.dart의 가짜 Repository 사용).
- **패키지를 추가하기 전에 이유를 말하고 은서에게 확인한다.**

## 5. 보안 · 개인정보
- API 키 · 비밀번호 · 실명 · 학번 · 연락처를 코드, `mock_server/db.json`, 커밋 메시지에 넣지 않는다.
- 비밀값은 `.env`에 두고 커밋하지 않는다(`.gitignore`에 있음). AI 키는 서버 쪽에만 둔다.
- 다크패턴 예시는 1개만(M-2 공유 시트의 특정옵션 사전선택 — 12/20 은서 결정으로 내보내기의 취소·탈퇴 방해에서 바꿈), "다크패턴 예시" 표시 + ✕/○ 토글로 정직한 버전 비교, 실제 결제 · 수집 없음.
- AI가 만든 이미지 · 문구 · 답변(보드·키워드 제안)은 앱 화면에 AI 생성물임을 표시하고, 사용자가 확인해야 반영한다.

## 6. AI 답과 공식 문서가 다르면
공식 문서(docs.flutter.dev, pub.dev)를 따른다.
