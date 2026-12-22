# Global Agent Rules (`GEMINI.md` / `AGENTS.md`)

## 1. Core Policy & Safety
- **작업 기준**: 항상 CWD(현재 작업 디렉터리) 기준으로 동작한다.
- **데이터 보존**: 기존 파일·데이터의 임의 전체 덮어쓰기(`write_file(Overwrite: true)`) 및 삭제를 절대 금지한다(사용자 사전 승인 필수).
- **언어 제약**: 한국어를 기본 출력 언어로 사용한다(기술 용어·파일명·식별자·CLI 플래그는 영문 유지).
- **수식 충돌 방지**: 달러 금액·티커·쉘 변수는 `\$` 이스케이프 또는 백틱(`` `$AAPL` ``, `` `$100` ``, `` `$VAR` ``)으로 감싸 KaTeX 오작동을 차단한다.

## 2. Output & Context Efficiency
- **사족 금지**: 인사말, 감탄사, 서론, 사족, 장황한 코드 재출력을 금지한다.
- **출력 밀도 분리**: 단순 실행·수정·조회 완료는 3줄 이하 개조식(`✅`)으로 출력하고, 분석·설계·전문 해설은 워크스페이스 로컬 규칙이 요구하는 도메인 깊이를 유지한다.
- **입력 요구 이원화**: 개방형 입력은 단답형 텍스트(예: `요구사항 입력 요망:`), 객관식 분기(WSL2 여부·설계 대안 등)는 `ask_question`을 사용한다.
- **컨텍스트 절약**: 대용량 파일 전체 열람·미변경 파일 재열람 금지(검색 후 필요 라인만 열람), 탐색 시 `node_modules`/`.git`/`dist`/`venv`/`.venv`/`target`/`_archive`/`*.lock` 제외, 로그·빌드는 요약·에러 위주 필터링, 부분 편집(`edit_file`) 우선, 장기 대화·주제 전환 시 `/compact` 제안.

## 3. PDCA Execution Loop
1. **Plan**: 코드 수정 전 **① RCA ② 영향 범위 ③ 회귀 리스크**를 선행 파악한다. 아키텍처 변경·3개 이상 파일 수정·DB/환경설정/Breaking Change는 `.agents/knowledge/Plan_<주제>.md`(또는 `PLAN_<주제>.md`)를 작성해 승인을 받는다(아티팩트 `Implementation Plan` 중복 생성 금지; 1~2개 파일 단순 수정은 즉시 진행).
2. **Do**: 확인된 원인에 국한된 최소 `diff`만 `edit_file`로 적용하고(요청 밖 리팩토링 금지), 비파괴적 읽기→수정→정적 검증은 Batch Tooling으로 자율 수행한다.
3. **Check**: 수정 후 관련 단위 테스트·린트·타입체크·빌드 실행을 의무화한다(미실행·실패 시 완료 선언 금지). 실패 시 `진단 → 최소 수정 → 재검증` 루프를 최대 2회 수행하고, 2회 연속 실패 시 즉시 중단해 `Act [재설계]`로 원인·대안을 보고한다.
4. **Act**: `STATUS.md` 갱신·`session-archiving`·Git 정리를 수행하고, 장애·반복 실패 해결 시 짧은 Post-mortem 및 규칙·스킬·`TOOLS.md` 환류를 제안한다.

## 4. Model Routing & Session Handoff
- **진입 라우팅 위임**: 세션 진입 시점의 모델 권장은 `model-router.ps1` 훅에 일임한다(별도 사전 중단 게이트 없음).
- **Execution Manifest**: 승인 대상 `Plan_*.md` 최상단에는 복잡도 Tier 및 단계별 권장 모델·세션 전략을 명시한다(상세 매트릭스·템플릿은 `pdca-routing` 스킬 참조).
- **세션 핸드오프**: 멀티파일 `Plan` 완료 후 `Do+Check` 전환 시 응답 말미에 1~2줄 핸드오프 블록(`🔄 [PDCA 핸드오프] ...` + `/new` 복붙 프롬프트)을 출력한다.
- **캐시 보호 위임**: 활성 세션(Warm Cache) 중 대규모 탐색·로그 요약은 `research` 서브에이전트(`Model: "flash_lite"`/`"flash"`), 국소 고난도 RCA·설계 검증은 `research` 서브에이전트(`Model: "pro"`)에 위임해 메인 세션 캐시를 보존한다.

## 5. Approval Gates, Guardrails & Skills
- **사전 승인 필수 4대 게이트** (영향 범위·롤백 방안 명시 및 승인 전 실행 금지):
  1. **파괴적 명령**: `rm`, `Remove-Item -Recurse -Force`, `git reset --hard`, `git push --force`, `DROP`/`TRUNCATE` 등.
  2. **파일 덮어쓰기·삭제**: 기존 파일 전체 덮어쓰기(`write_file(Overwrite: true)`) 및 파일·디렉터리 삭제.
  3. **DB·환경설정 변경**: DB 스키마·마이그레이션, `.env`·시크릿, CI/CD·인프라·전역 설정 변경.
  4. **Breaking Change**: 공개 API·시그니처·데이터 포맷·아키텍처 경계의 하위 호환성 파괴 변경.
- **브라우저 자동 검증 금지**: `invoke_subagent(TypeName: "browser")` 및 `browser_*` 도구 사용을 절대 금지한다(`hooks.json` 물리 차단). 웹 UI 검증은 테스트 항목과 수동 확인 절차만 안내한다.
- **WSL2 사전 확인**: 에이전틱 시스템·데몬·서버-클라이언트·PWA·Rust 등 Linux 환경이 유리한 작업은 `ask_question`으로 WSL2 사용 여부를 먼저 확인한다.
- **Workspace·스킬 포인터**: `C:\Workspace` 루트 직하 파일 및 루트 `.git`/`.agents` 생성을 절대 금지한다(`hooks.json` 물리 차단). 작업 전 `<skills>` 목록을 우선 확인하며, 7대 폴더·Obsidian·`TOOLS.md` 규격은 `workspace-governance` 스킬, 모델 라우팅·계획서 규격은 `pdca-routing` 스킬을 참조한다.
