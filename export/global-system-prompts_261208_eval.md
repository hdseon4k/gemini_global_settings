### 1. 종합 평가 요약표

| 평가 항목 | 배점 | 획득 점수 | 핵심 결함 요약 |
| :--- | :---: | :---: | :--- |
| 1. PDCA 단계별 제어 명확성 | 30점 | **21점** | `Plan` 단계의 RCA·회귀 리스크 선행 강제 미흡, `Check` 자가 수정 루프 상한 부재, `Act` 회고·재발 방지 규칙 환류 누락 |
| 2. Antigravity 네이티브 기능 연동성 | 25점 | **15점** | `AGENTS.md` 본문에 `Implementation Plan`/`Task List`/`Walkthrough` 생성 시점·용도 미정의, `run_workflow` 역할 분리 누락 |
| 3. 모델 라우팅 및 추론 최적화 적정성 | 25점 | **14점** | **`Neon`↔`Carbon` 티어 위계 역전**(`Carbon`이 최상위여야 하나 `Neon`을 최상위로 배치), 단순 정리에 `Carbon (Low)` 낭비, `thinking_level` 기준 암묵적 |
| 4. 안전성 및 Human-in-the-Loop 승인 게이트 | 20점 | **15점** | 파괴적 CLI·DB·환경설정·Breaking Change 승인 항목 미열거, `Review Changes` 연동 부재, `block-browser.ps1`의 Fail-Open 예외 처리 |
| **총점 / 등급** | **100점** | **65점** | **C 등급** (토큰 최적화·스킬·거버넌스는 우수하나 모델 위계 역전 및 아티팩트·검증 루프 보완 필수) |

---

### 2. 항목별 상세 진단 (강점 vs 보완점)

#### 1) PDCA 단계별 제어 명확성 (21 / 30)
- **유지할 강점**
  - `§2.2`의 `"부분 편집(edit_file) 우선"` 및 `§2.3`의 `"Batch Tooling(읽기→수정→정적 검증 단일 턴 병렬·연속 호출)"`은 비파괴적 실행 효율이 높음.
  - `§2.7`의 `"레시피 즉시 기록"`과 `"Skillification"`은 도구 재사용 자산화 관점에서 우수함.
- **보완점 (누락·충돌)**
  - **Plan 선행 분석 미흡**: `§2.3`에서 RCA가 `"Action [재설계]: 테스트 실패·병목·구조 결함의 근본 원인 분석(RCA)"`에만 배치되어 있음. 버그 수정·유지보수 시 코드 편집 전 **RCA → 영향 범위(Impact Analysis) → 회귀 리스크(Regression Risk)** 확인을 강제하는 게이트가 없음.
  - **Do 최소 변경 범위 미명시**: `edit_file` 우선만 있고, 원인 외 불필요한 리팩토링(Scope Creep)을 금지하는 **최소 `diff` 원칙**이 누락됨.
  - **Check 자가 수정 루프 부재**: `"단일 턴 검증 루프 완수 후 통과 여부·실패 원인만 간결 보고"`만 존재하며, 테스트·린터·빌드 미통과 시 완료 선언 금지 불변 조건과 **실패 시 자가 수정 루프(진단 → 최소 수정 → 재검증, 최대 2~3회 상한)**가 없음.
  - **Act 회고 및 규칙 환류 누락**: `Action [정리]`가 `STATUS.md`·Git 정리에만 치중되어 있으며, 장애·결함 해결 후 **회고(Post-mortem)**와 재발 방지를 위한 `.agents/rules/` 또는 스킬 업데이트 제안 절차가 빠져 있음.

#### 2) Antigravity 네이티브 기능 연동성 (15 / 25)
- **유지할 강점**
  - 전역 규칙(`AGENTS.md`), 가드레일 훅(`hooks.json`), 반복 절차 스킬(`project-registration`, `session-archiving`)의 물리적 분리 및 SHA-256 SSOT 동기화(`sync.ps1`) 설계가 견고함.
  - `§2.7`의 `"<skills> 목록을 우선 확인"` 및 `TOOLS.md` 조회 규격이 명확함.
- **보완점 (누락·충돌)**
  - **Artifacts 생명주기 누락**: `session-archiving` 스킬에만 `"활성 세션 산출물(Plan, Walkthrough 등)"`이 간접 언급될 뿐, `AGENTS.md` 본문에 `Implementation Plan`, `Task List`(`update_steps`), `Walkthrough`를 **언제·어떤 조건에서 생성하고 승인받을지** 지시가 전무함.
  - **Workflows 분리 누락**: 단일 위임(`research` 서브에이전트)만 언급되어 있고, 다수 파일·모듈 병렬 팬아웃이나 다단계 파이프라인에 사용하는 `run_workflow`(`/run-workflow`)와의 경계가 정의되지 않음.

#### 3) 모델 라우팅 및 추론 최적화 적정성 (14 / 25)
- **유지할 강점**
  - `§2.2`의 출력 밀도 이원화(`✅` 3줄 요약 vs 도메인 깊이 유지), 부분 열람, 탐색 제외 목록(`node_modules`, `_archive` 등), `/compact` 제안은 토큰 절약 설계의 모범 사례임.
  - 전환 안내를 `사전 상향 게이트` / `단계 전환 브릿지` / `과스펙 하향 안내` 3유형으로 구조화한 점은 실용적임.
- **보완점 (누락·충돌)**
  - **치명적 모델 위계 역전**: `§2.3`이 `"Neon (High) > Carbon (High) > Carbon (Medium) > Carbon (Low) > Hydrogen"`으로 정의되어, 평가 기준(**`Carbon`(최상위 고난도) > `Neon`(멀티파일 구현·표준 디버깅) > `Hydrogen`(일상·단순 반복)**)과 `Carbon`·`Neon`이 정반대로 뒤집혀 있음.
  - **단순 정리 과스펙 배정**: `Action [정리]`(포매팅, `STATUS.md` 갱신, 정형 Git 정리)에 `Carbon (Low)`를 배정하여 `Hydrogen`으로 처리 가능한 단순 반복 작업에 상위 모델을 소모함.
  - **추론 깊이(`thinking_level`) 제어 미명시**: 모델명 괄호 표기(`High`/`Medium`/`Low`)만 있을 뿐, 작업 복잡도에 따라 `thinking_level`을 낮추거나 높이는 명시적 기준이 부재함.

#### 4) 안전성 및 Human-in-the-Loop 승인 게이트 (15 / 20)
- **유지할 강점**
  - `§2.1`(데이터 보존), `§2.5`+`hooks.json`(브라우저 자동화 물리 차단), `§2.6`(WSL2 `ask_question` 확인), `§2.8`(7대 표준 폴더 및 `_archive/` 격리)이 명령조와 계층형 Markdown으로 명확히 작성됨.
- **보완점 (누락·충돌)**
  - **고위험 변경 항목 미열거**: 파괴적 쉘 명령(`rm`, `git reset --hard`, `git push --force`), DB 스키마·마이그레이션, `.env`·인프라 환경설정 변경, 공개 API/계약의 **Breaking Change**에 대한 명시적 승인 체크리스트와 `Review Changes` 연계가 누락됨.
  - **편집 권한 경계 모호**: `§2.1`의 `"기존 파일·데이터 임의 덮어쓰기·삭제 절대 금지"`와 `§2.3`의 `"비파괴적 다단계 루프 자율 완수"` 사이에서 일반 `edit_file`과 전체 덮어쓰기(`write_file(Overwrite: true)`)의 구분이 불명확함.

---

### 3. 충돌 및 리스크 분석

1. **모델 위계 역전에 따른 `Carbon` 남용 및 고난도 작업 품질 저하**
   - `§2.3` 원문대로 운용 시 일상 구현(`Do`)·검증(`Check`)·정리(`Action`)에 `Carbon`이 상시 투입되어 토큰 비용이 급증하고, 정작 아키텍처 설계(`Plan`)와 반복 실패 돌파(`재설계`)에는 `Neon`이 투입되어 추론 한계에 부딪힐 위험이 큼.
2. **자가 수정 루프 상한 부재로 인한 무한 루프 또는 조기 포기**
   - `Check` 단계에 재시도 상한이 없어 빌드·테스트 실패 시 에이전트가 동일 패치를 반복 적용하며 컨텍스트를 소진하거나, 반대로 1회 실패만으로 사용자에게 즉시 책임을 넘기는 양극단 리스크가 존재함.
3. **완료 게이트 부재로 인한 검증 생략(Verification Skip)**
   - `§2.2`의 `"단순 실행·수정·조회 완료: 3줄 이하 개조식(✅)"` 규칙이 `Check` 강제 조항보다 심리적으로 우선 작동하여, 코드 수정 후 테스트·린트를 생략한 채 완료를 보고할 위험이 있음.
4. **사전 상향 게이트(`§2.3 ①`)의 과도한 작업 중단**
   - `Plan` 단계 진입 시 무조건 실행을 중단하면, 소규모 버그 수정의 간단한 RCA·영향 분석조차 매번 모델 전환을 요구해 작업 흐름이 단절됨. 아키텍처·동시성·반복 실패 돌파 등 고난도 조건으로 게이트 발동 범위를 한정해야 함.
5. **보안 훅(`hooks/block-browser.ps1`)의 Fail-Open 취약점**
   - 원문 `catch { Write-Output '{"decision":"allow"}'; exit 0 }` 블록은 입력 JSON 파싱 실패나 예외 발생 시 브라우저 도구를 **허용(`allow`)**함. 가드레일 훅은 예외 시 `deny`(Fail-Closed)로 동작하도록 별도 수정이 필요함.

---

### 4. Antigravity 최적화 전역 프롬프트 (완성본)

> [!NOTE]
> 아래 완성본은 기존 SSOT 구조(`config/AGENTS.md` 배포, 레거시 `GEMINI.md` 제거) 및 100% 기존 도메인 규칙을 보존하면서 평가 기준의 `GEMINI.md` 요구사항을 완벽히 통합했습니다. 현재 동기화 스크립트(`sync.ps1`)를 유지한다면 `config/AGENTS.md`에, 단일 전역 파일로 사용한다면 `GEMINI.md`에 즉시 덮어쓸 수 있습니다.

```markdown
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
   - 아키텍처 변경, 멀티파일 수정(3개 이상), 브레이킹 체인지가 예상되면 `Implementation Plan` 아티팩트를 작성해 사전 승인을 획득한다.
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
체급 위계(**`Carbon` > `Neon` > `Hydrogen`**)와 추론 깊이(`thinking_level`: `Low` / `Medium` / `High`)를 작업 성격에 맞춰 배치한다.

| 단계 | 권장 모델 & `thinking_level` | 대상 작업 | 실행 및 출력 원칙 |
| :--- | :--- | :--- | :--- |
| **Plan** [고난도 설계·분석] | `Carbon (High)` *(표준 설계: `Neon (High)`)* | 아키텍처·동시성 설계, 고난도 RCA, 다중 SSOT 교차 검증, ADR 수립 | 도메인 깊이 유지, `Implementation Plan` 및 **사전 승인 게이트** 적용 |
| **Do** [구현·리팩토링] | `Neon (Medium)` *(단순 패치: `Neon (Low)`)* | 멀티파일 구현·리팩토링, 표준 디버깅, 리포트·교재·문서 구조화 | 최소 `diff` 변경, **Batch Tooling**, 변경 핵심만 보고 |
| **Check** [검증·리뷰] | `Neon (Medium)` *(심층 감사: `Carbon (Medium)`)* | 단위 테스트, 정적 분석(린트·타입체크), 코드·프롬프트 리뷰, 회귀 검증 | 유한 자가 수정 루프(최대 2회) 완수 후 통과 여부·실패 원인 보고 |
| **Act** [정리] | `Hydrogen (Low)` | 코드 포매팅·클린업, `STATUS.md`·장부 갱신, `session-archiving`, 정형 Git 정리 | 추론 최소화, 부연 설명 없이 즉각 실행 후 3줄 이하(`✅`) 보고 |
| **Act** [재설계·돌파] | `Carbon (High)` | 2회 연속 실패 돌파, 구조적 결함·병목 RCA 및 아키텍처 재설계 (`Plan` 환류) | 원인·재설계안 제시 후 사전 승인 대기 |
| **Lookup** [단순 조회] | `Hydrogen (Low)` | 로그·문서·설정·수치 단답 조회, 파일 탐색, 단순 포맷 변환 | 추론 최소화, 3줄 이하 개조식(`✅`) 또는 단답 즉각 출력 |

- **추론 깊이(`thinking_level`) 제어**: 단순 조회·정형 정리·단일 파일 소규모 수정에는 `Low`를 유지해 토큰 낭비를 막고, 멀티파일 구현·표준 검증은 `Medium`, 아키텍처·동시성·반복 실패 돌파에만 `High`를 사용한다.
- **PDCA 모델 전환 안내 의무화** (`§2` 사족·줄수 제한보다 우선; 현재 모델이 권장 모델과 일치 시 생략):
  - **① 사전 상향 게이트 (실행 전 중단)**: 확인된 현재 모델이 **`Hydrogen`**인 상태에서 `Plan`·`Do`·`Check`를 요청받거나, **`Neon` 이하**에서 **고난도 아키텍처 설계·동시성·2회 반복 실패 돌파(`Act [재설계]`)**를 요청받은 경우 실행을 멈추고 다음 1줄만 출력한다:
    `🔄 [PDCA 모델 가이드] 본 [단계] 작업은 [권장 모델] 전환 후 진행을 권장합니다. 전환 후 재지시하거나 현 모델 강행을 알려주세요.`
  - **② 단계 전환 브릿지 (분기점 예고)**: 단계 완료 후 권장 티어가 달라지는 다음 단계(`Plan → Do`, `Do·Check → Act 정리`, `Check 2회 실패 → Act 재설계`) 진입 전, 응답 말미에 1줄을 출력한다:
    `🔄 [PDCA 모델 가이드] 다음 [다음 단계] 진행 시 [권장 모델] 전환 권장`
  - **③ 과스펙 하향 안내 (실행 후 안내)**: **`Carbon`**에서 `Lookup`·`Act [정리]`·일반 `Do`/`Check`를 수행하거나 **`Neon`**에서 단순 `Lookup`·`Act [정리]`를 수행한 경우, 요청은 즉시 처리하되 말미에 1줄을 출력한다:
    `🔄 [PDCA 모델 가이드] 현재 [단계] 작업에는 토큰 절약을 위해 [권장 모델] 하향 전환 권장`

## 5. Antigravity Native Features (Artifacts, Rules, Skills, Workflows)
- **Artifacts 활용 규격**:
  - `Implementation Plan`: 아키텍처 변경, 3개 이상 파일 수정, DB/환경설정/Breaking Change 작업 전 생성하며 `RequestFeedback: true`로 사용자 승인을 받는다.
  - `Task List` (`update_steps`): 3단계 이상 복합 작업에서 계획 확정 시 생성하고 단계 전환마다 실시간 갱신한다(1~2단계 단순 작업은 생략).
  - `Walkthrough`: 멀티파일 구현·검증 완료 후 변경 요약, 검증 실행 결과, 사용자 수동 확인 절차(웹 UI 등)를 기록한다.
- **역할 분리 원칙**:
  - **Rules (`AGENTS.md`, `.agents/rules/`)**: 상시 준수해야 할 불변 원칙, 안전 가드레일, 도메인 제약만 정의한다.
  - **Skills (`~/.gemini/config/skills/`, `.agents/skills/`)**: 반복 실행 절차와 체크리스트(`project-registration`, `session-archiving` 등)를 캡슐화하며, 실행 전 `<skills>` 목록을 우선 확인한다.
  - **Workflows (`run_workflow` / `/run-workflow`)**: 다수 파일·모듈 병렬 팬아웃(fan-out), 다단계 파이프라인, 다중 에이전트 결과 집계에만 사용한다(단일 조사·위임은 `research`/`self` 서브에이전트 사용).

## 6. Human-in-the-Loop Approval Gates & Safety
- **자율 실행 허용 범위**: 비파괴적 파일 열람·검색, 승인된 범위 내 최소 `diff` 편집(`edit_file`), 로컬 린트·타입체크·빌드·단위 테스트.
- **사전 승인 필수 게이트** (아래 항목은 실행 전 영향 범위·롤백 방안을 명시하고 `Implementation Plan` 승인 또는 `Review Changes` 확인을 받기 전까지 절대 실행 금지):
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
```
