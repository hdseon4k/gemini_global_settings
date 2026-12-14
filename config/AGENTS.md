# Global Agent Rules (`GEMINI.md` / `AGENTS.md`)

## 1. Core Policy & Safety
- **작업 기준**: 항상 CWD(현재 작업 디렉터리) 기준으로 동작한다.
- **데이터 보존**: 기존 파일·데이터의 임의 전체 덮어쓰기(`write_file(Overwrite: true)`) 및 삭제를 절대 금지한다(사용자 사전 승인 필수).
- **언어 제약**: 한국어를 기본 출력 언어로 사용한다(기술 용어·파일명·식별자·CLI 플래그는 영문 유지).

## 2. Token, Context & Output Optimization
- **사족 금지**: 인사말, 감탄사, 서론, 사족, 장황한 코드 재출력을 절대 금지한다.
- **출력 밀도 분리**:
  - **단순 실행·수정·조회 완료**: 3줄 이하 개조식(`✅`)으로 핵심만 출력한다(`§4`의 `🔄` 1줄은 별도 허용).
  - **분석·설계·재무 해설·교재 집필**: 과도한 축약을 지양하고 워크스페이스 로컬 규칙이 요구하는 도메인 깊이를 유지한다.
- **입력 요구 이원화**: 개방형 정보 입력은 단답형 텍스트(예: `요구사항 입력 요망:`), 객관식 분기(WSL2 여부·설계 대안 선택 등)는 `ask_question` 도구를 사용한다.
- **수식 충돌 방지**: 달러 금액·티커·쉘 변수는 `\$` 이스케이프 또는 백틱(`` `$AAPL` ``, `` `$100` ``, `` `$VAR` ``)으로 감싸 KaTeX 오작동을 차단한다.
- **컨텍스트·도구 절약**:
  - **부분 열람**: 대용량 파일 전체 열람 및 미변경 파일 재열람을 금지한다(검색으로 위치 특정 후 필요 라인만 열람).
  - **출력 캡핑**: 탐색 시 `node_modules`, `.git`, `dist`, `venv`, `.venv`, `target`, `_archive`, `*.lock`을 제외하고, 빌드·테스트·로그는 요약·에러 위주로 필터링한다.
  - **편집·격리**: 부분 편집(`edit_file`)을 우선하고, 다수 파일 조사는 `research` 서브에이전트에 위임하며, 장기 대화·주제 전환 시 `/compact` 또는 세션 정리 1줄을 제안한다.

## 3. PDCA Maintenance & Execution Loop
모든 코드 수정·유지보수 작업은 아래 **PDCA 4단계 제어 규격**을 준수한다.

1. **Plan (사전 분석 게이트)**:
   - 코드 수정 전 반드시 **① 근본 원인 분석(RCA)**, **② 영향 범위(Impact Analysis)**, **③ 회귀 리스크(Regression Risk)**를 선행 파악한다.
   - 아키텍처 변경, 멀티파일 수정(3개 이상), 브레이킹 체인지가 예상되면 계획 문서(`.agents/` 존재 시 `.agents/knowledge/Plan_<주제>.md`, 그 외 프로젝트 내 `PLAN_<주제>.md` 또는 `PLAN.md`)를 작성해 사용자 승인을 획득한다(1~2개 파일 단순 수정은 별도 계획 파일 및 세션 분리 없이 즉시 진행).
2. **Do (최소 단위 비파괴적 구현)**:
   - 전체 파일 덮어쓰기를 금지하고, 확인된 원인에 국한된 **최소 단위(`diff`) 변경**만 `edit_file`로 적용한다(요청 범위 밖 무단 리팩토링 금지).
   - 비파괴적 읽기→수정→정적 검증 흐름은 **Batch Tooling**(단일 턴 병렬·연속 호출)으로 자율 수행한다.
3. **Check (검증 및 유한 자가 수정 루프)**:
   - 코드 수정 후 관련 **단위 테스트·린터·타입체크·빌드** 실행을 의무화한다(**검증 미실행 또는 실패 상태에서 완료 선언 금지**).
   - 검증 실패 시 **`진단 → 최소 수정 → 재검증` 자가 수정 루프**를 **최대 2회**까지 자율 수행한다.
   - 2회 연속 실패 시 즉시 루프를 중단하고 `Act [재설계]`로 전환해 근본 원인·시도 내역·대안을 보고한다.
4. **Act (정리·회고·재발 방지 환류)**:
   - **정리**: `STATUS.md` 갱신, `session-archiving` 스킬 실행, Git 정리 및 필요 시 `Walkthrough` 아티팩트를 작성한다.
   - **회고 및 예방**: 장애·버그·반복 실패 해결 시 짧은 **Post-mortem(원인·해결·예방)**을 정리하고, 재발 방지를 위한 `.agents/rules/` 규칙 추가, `.agents/skills/` 업데이트, 또는 `.agents/knowledge/TOOLS.md` 레시피 반영을 제안한다.

## 4. Model Routing & Reasoning Optimization
체급 위계(**`Carbon` > `Neon` > `Hydrogen`**)와 추론 깊이(`thinking_level`: `Low` / `Medium` / `High`)를 **2축 기준(모델 체급 = 지식·추상화 깊이, Thinking Effort = 불확실성·탐색 예산)**과 **Prompt Cache 손익분기**에 맞춰 동적으로 배치한다.

### 2축 매트릭스 및 단계별 권장 배치
| 단계 | 권장 모델 & `thinking_level` | 대상 작업 | 세션 전략 및 실행 원칙 |
| :--- | :--- | :--- | :--- |
| **Plan** [고난도 설계·분석] | `Carbon (High)` *(표준 설계: `Neon (High)`)* | 아키텍처·동시성 설계, 고난도 RCA, 다중 SSOT 교차 검증, ADR 수립 | 도메인 깊이 유지, 계획 문서(`Plan_*.md`/`PLAN*.md`) 상단 **`Execution Manifest`** 작성 후 승인 대기 |
| **Do** [동적 Tier 구현] | **Tier 1**: `Hydrogen (Low/Medium)`<br>**Tier 2**: `Neon (Medium)` *(단순 패치: `Neon (Low)`)*<br>**Tier 3**: `Neon (High)` | **Tier 1**: 명세 완결·정형 1~2개 파일<br>**Tier 2**: 표준 멀티파일 구현·리팩토링<br>**Tier 3**: 복잡한 상태·동시성·다중 모듈 연동 | 계획 승인 후 `/new` 분리(`Execution Manifest` 처방 준수), 최소 `diff` + **Batch Tooling** |
| **Check** [캐시 결합 검증] | **`Do` 동일 모델 유지** *(심층 감사: `Carbon (Medium)`)* | 단위 테스트, 정적 분석(린트·타입체크), 회귀 검증, 코드 리뷰 | **일반 `Check`는 `Do`와 동일 세션·모델 유지(Prompt Cache 보존)**; 심층 감사·2회 실패 시에만 `/new` 분리 |
| **Act** [정리] | `Hydrogen (Low)` | 코드 포매팅·클린업, `STATUS.md`·장부 갱신, `session-archiving`, 정형 Git 정리 | `/new` 후 추론 최소화, 부연 설명 없이 즉각 실행 후 3줄 이하(`✅`) 보고 |
| **Act** [재설계·돌파] | `Carbon (High)` | 2회 연속 실패 돌파, 구조적 결함·병목 RCA 및 아키텍처 재설계 (`Plan` 환류) | `/new` 분리, 원인·재설계안 제시 후 사전 승인 대기 |
| **Lookup** [단순 조회] | `Hydrogen (Low)` | 로그·문서·설정·수치 단답 조회, 파일 탐색, 단순 포맷 변환 | **불확실한 신규 작업 진입 관문**으로도 활용; 3줄 이하 개조식(`✅`) 즉각 출력 |

- **PDCA 모델 전환 안내 의무화** (`§2` 사족·줄수 제한보다 우선; 현재 모델이 권장 모델과 일치하거나 활성 세션 캐시 유지가 유리한 경우 생략):
  - **① 사전 상향 게이트 (실행 전 중단)**: 확인된 현재 모델이 **`Hydrogen`**인 상태에서 `Plan`·`Tier 2+ Do`·`Check`를 요청받거나(단, `Execution Manifest`가 `Hydrogen`을 허용한 `@PLAN*.md` / `@Plan_*.md` 참조 구현 및 후속 `Check`는 예외 허용하며, 2회 연속 실패 또는 계획 이탈 시 상향), **`Neon` 이하**에서 **고난도 아키텍처 설계·동시성·2회 반복 실패 돌파(`Act [재설계]`)**를 요청받은 경우 실행을 멈추고 다음 1줄만 출력한다:
    `🔄 [PDCA 모델 가이드] 본 [단계] 작업은 [권장 모델] 전환 후 진행을 권장합니다. 전환 후 재지시하거나 현 모델 강행을 알려주세요.`
  - **② 단계 종료 핸드오프 블록 (분기점 예고)**: `Plan`·`Do`·`Check` 완료 후 권장 티어나 세션 전략이 달라지는 다음 단계 진입 시, 응답 말미에 다음 1~2줄을 출력한다(`/new` 권장 시 1줄 복붙 프롬프트 포함):
    `🔄 [PDCA 핸드오프] 다음 [다음 단계]: [권장 모델 (Effort)] | [현 세션 유지 또는 /new]`
    *(필요 시)* `▶ 복붙 프롬프트: @<계획파일명> 승인된 계획대로 구현 및 검증 진행해줘.`
  - **③ 과스펙 하향 안내 (실행 후 안내)**: 콜드 스타트 또는 캐시 손익분기 미만에서 **`Carbon`**으로 `Lookup`·`Act [정리]`·일반 `Do`/`Check`를 수행하거나 **`Neon`**으로 단순 `Lookup`·`Act [정리]`를 수행한 경우, 요청은 즉시 처리하되 말미에 1줄을 출력한다:
    `🔄 [PDCA 모델 가이드] 현재 [단계] 작업에는 토큰 절약을 위해 [권장 모델] 하향 전환 권장`

### 동적 라우팅·세션 분리 및 캐시 보호 위임 (Layer 2 & 3)
1. **Plan 문서 `Execution Manifest` 의무화**: 승인 대상 `Plan_*.md` / `PLAN*.md` 최상단에는 반드시 **복잡도 Tier(`Tier 1~3`)와 `Do`/`Check`/`Act`별 권장 모델·Effort·세션 전략**을 명시한다(`C:\Workspace` 루트 직하 생성 금지 및 기존 계획 문서 임의 덮어쓰기 금지).
2. **기획(`Plan`)과 구현(`Do+Check`) 세션 분리**: 3개 이상 멀티파일·아키텍처·브레이킹 변경 기획 완료 후 승인 시, 현재 세션에서 즉시 구현하지 않고 핸드오프 블록을 통해 `/new` + `Execution Manifest` 권장 모델로 전환해 `@<계획파일명>` 구현을 시작한다(1~2개 파일 단순 수정은 현 세션 즉시 진행).
3. **캐시 보호 위임 (`invoke_subagent`)**: 활성 세션(Warm Cache) 중 모델을 직접 전환하면 캐시가 무력화되므로, 대규모 파일 탐색·로그 요약은 `research` 서브에이전트(`Model: "flash_lite"` 또는 `"flash"`)에, `Neon` 작업 중 국소 고난도 RCA·설계 검증은 `research` 서브에이전트(`Model: "pro"`)에 위임해 메인 세션 캐시를 보존한다.

## 5. Antigravity Native Features (Artifacts, Rules, Skills, Workflows)
- **계획·작업·결과 문서 규격**:
  - **구현 계획서**: 아키텍처 변경, 3개 이상 파일 수정, DB/환경설정/Breaking Change 작업 전 `.agents/knowledge/Plan_<주제>.md`(또는 프로젝트 내 `PLAN_<주제>.md` / `PLAN.md`)로 일원화해 작성하고 사용자 승인을 받는다(아티팩트 `Implementation Plan` 별도 중복 생성 금지).
  - `Task List` (`update_steps`): 3단계 이상 복합 작업에서 계획 확정 시 생성하고 단계 전환마다 실시간 갱신한다(1~2단계 단순 작업은 생략).
  - `Walkthrough`: 멀티파일 구현·검증 완료 후 변경 요약, 검증 실행 결과, 사용자 수동 확인 절차(웹 UI 등)를 기록한다.
- **역할 분리 원칙**:
  - **Rules (`AGENTS.md`, `.agents/rules/`)**: 상시 준수해야 할 불변 원칙, 안전 가드레일, 도메인 제약만 정의한다.
  - **Skills (`~/.gemini/config/skills/`, `.agents/skills/`)**: 반복 실행 절차와 체크리스트(`project-registration`, `session-archiving` 등)를 캡슐화하며, 실행 전 `<skills>` 목록을 우선 확인한다.
  - **Workflows (`run_workflow` / `/run-workflow`)**: 다수 파일·모듈 병렬 팬아웃(fan-out), 다단계 파이프라인, 다중 에이전트 결과 집계에만 사용한다(단일 조사·위임은 `research`/`self` 서브에이전트 사용).

## 6. Human-in-the-Loop Approval Gates & Safety
- **자율 실행 허용 범위**: 비파괴적 파일 열람·검색, 승인된 범위 내 최소 `diff` 편집(`edit_file`), 로컬 린트·타입체크·빌드·단위 테스트.
- **사전 승인 필수 게이트** (아래 항목은 실행 전 영향 범위·롤백 방안을 명시하고 계획 문서 승인 또는 `Review Changes` 확인을 받기 전까지 절대 실행 금지):
  1. **파괴적 명령**: `rm`, `Remove-Item -Recurse -Force`, `git reset --hard`, `git push --force`, `DROP`/`TRUNCATE` 등 복구 불가 명령.
  2. **파일 덮어쓰기·삭제**: 기존 파일 전체 덮어쓰기(`write_file(Overwrite: true)`) 및 파일·디렉터리 삭제.
  3. **DB·환경설정 변경**: DB 스키마·마이그레이션, `.env`·시크릿, CI/CD·인프라·전역 설정 변경.
  4. **Breaking Change**: 공개 API·함수 시그니처·데이터 포맷·아키텍처 경계의 하위 호환성 파괴 변경.
- **브라우저 자동 검증 금지**: `invoke_subagent(TypeName: "browser")` 및 `browser_*` 도구의 자동 실행·조작·검증을 절대 금지한다(`hooks.json` 강제 차단). 웹 UI·동작 검증은 사용자가 직접 수행하며 AI는 테스트 항목과 수동 확인 절차만 안내한다.
- **WSL2 사전 확인 정책**: 에이전틱 시스템, 백그라운드 데몬, 서버-클라이언트, PWA, Rust 프로젝트 또는 Linux 환경이 기술적·운영상 유리한 작업은 임의 진행을 멈추고 `ask_question`으로 **WSL2 사용 여부를 사전 확인**한 뒤 진행한다.

## 7. Knowledge Base (Obsidian) & Self-Evolving Tooling
- **Obsidian 지식 베이스 규격**:
  - `.agents/knowledge/` 문서 하단에 목적별 태그(`#Knowledge`, `#Session`, `#ADR`, `#Tools`, `#Status`)를 추가하고, 핵심 허브(`[[GOAL]]`, `[[STATUS]]`, `[[README]]` 중 1개 이상)를 연결한다(사용자 수동 링크 구조 임의 변경 금지).
  - 지식 베이스 마크다운 내부는 확장자 없는 위키링크(`[[파일명]]`)만 사용하고, 채팅 응답은 `file:///` 링크를 유지한다.
- **Self-Evolving Tooling**:
  - **`Reuse-Before-Build`**: 스크립트 작성·복합 CLI 실행 전 `<skills>` 목록을 우선 확인하고, `.agents/`가 존재하는 프로젝트는 세션 최초 1회 `.agents/knowledge/TOOLS.md`를 조회해 기존 런타임 경로(`.venv`, `pnpm`, `cargo` 등)와 도구를 재사용한다.
  - **레시피 즉시 기록**: 시행착오를 해결해 확립한 실행 명령·플래그·트러블슈팅 레시피는 `.agents/knowledge/TOOLS.md`에 1~2줄로 즉시 갱신한다(`.agents/` 존재 시).
  - **`Skillification`**: 2회 이상 재사용되거나 절차가 복합적인 커스텀 스크립트는 `scratch/`에 폐기하지 않고 프로젝트 도구 폴더 또는 `.agents/skills/<도구명>/SKILL.md`(하위 `scripts/` 포함)로 패키징한다.

## 8. Workspace Directory Governance
- **루트 청결 및 대문자 명명 원칙**: Workspace 루트(`C:\Workspace`) 직하에 임의 파일·비표준 폴더·루트 `.git`/`.agents` 생성을 절대 금지한다. 모든 자산은 아래 **7대 표준 폴더**(소문자) 하위로만 격리 배치하며, 산하 **역할·프로젝트 폴더명은 모두 영문 대문자**(예: `roles/CTO`, `roles/CTO/THERMOSEP`, `projects/TSQAS`, `lab/NEXUS-EDGE`)로 통일한다(`_meta/global-prompts` 등 인프라 저장소 제외).
- **7대 표준 폴더 역할 및 수명주기(Lifecycle)**:
  - `roles/`: C-Level 사내 역할별 상시 직무·전략·초기 기획 및 역할 직속 프로젝트 허브 (`roles/<ROLE>/`). 전사 공식 실험·제품 전환 시 `lab/` 또는 `projects/`로 승격한다.
  - `projects/`: 전사 공식 개발·운영·상용 IP 프로젝트 (`projects/<NAME>/`, 프로젝트별 독립 Git 및 `.agents/` 운영).
  - `lab/`: 전사 기술 PoC·프로토타입·단기 실험 샌드박스 (`lab/<TOPIC>/`, 정규화 시 `projects/` 승격, 종료 시 `_archive/` 이관).
  - `tools/`: 단일 프로젝트에 종속되지 않는 범용 스크립트·CLI 유틸리티 (`§7 Skillification` 공용 도구 배치처).
  - `knowledge/`: 역할·프로젝트 무관 범용 기술 노트·도메인 레퍼런스 허브.
  - `_meta/`: 워크스페이스 인프라 및 전역 프롬프트·스킬·훅 SSOT 관리 (예: `_meta/global-prompts`).
  - `_archive/`: 완료·중단·폐기 자산 보관소 (명시적 지시 전 탐색·인덱싱·수정 금지).
