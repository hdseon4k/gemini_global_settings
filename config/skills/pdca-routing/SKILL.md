---
name: pdca-routing
description: PDCA 단계별 2축 모델 라우팅 매트릭스, Execution Manifest 작성 규격, Plan/Task List/Walkthrough 문서 표준을 제공합니다. 아키텍처 설계, Plan_*.md 작성, 2회 연속 실패 후 재설계 시 참조합니다.
---

# PDCA Model Routing & Planning Specification

## 1. 2축 모델 라우팅 매트릭스
체급 위계(`Carbon` > `Neon` > `Helium`)와 추론 깊이(`Low` / `Medium` / `High`)를 작업 단계와 Prompt Cache 손익분기에 맞춰 배치한다.

| 단계 | 권장 모델 & Effort | 대상 작업 | 세션 전략 |
| :--- | :--- | :--- | :--- |
| **Plan** [고난도] | `Carbon (High)` *(표준: `Neon (High)`)* | 아키텍처·동시성 설계, 고난도 RCA, 다중 SSOT 교차 검증, ADR | `Plan_*.md` 상단 `Execution Manifest` 작성 후 승인 대기 |
| **Do** [Tier 1] | `Helium (Low/Medium)` | 명세 완결·정형 1~2개 파일 수정 | 소규모는 현 세션, 계획 기반은 `/new` |
| **Do** [Tier 2] | `Neon (Medium)` *(단순 패치: `Neon (Low)`)* | 표준 멀티파일 구현·리팩토링 | 승인 후 `/new` 분리 (`@Plan_*.md` 참조) |
| **Do** [Tier 3] | `Neon (High)` | 복잡한 상태·동시성·다중 모듈 연동 | 승인 후 `/new` 분리 (`@Plan_*.md` 참조) |
| **Check** [검증] | **`Do` 동일 모델 유지** *(심층 감사: `Carbon (Medium)`)* | 단위 테스트, 린트·타입체크, 회귀 검증 | **Prompt Cache 보존을 위해 `Do` 동일 세션 유지** |
| **Act** [정리] | `Helium (Low)` | 포매팅, `STATUS.md` 갱신, `session-archiving`, Git 정리 | `/new` 후 추론 최소화, 3줄 이하(`✅`) 보고 |
| **Act** [재설계] | `Carbon (High)` | 2회 연속 실패 돌파, 구조적 병목 RCA 및 재설계 | `/new` 분리, 원인·대안 제시 후 사전 승인 대기 |
| **Lookup** [조회] | `Helium (Low)` | 로그·문서·설정 단답 조회, 파일 탐색 | 3줄 이하 개조식(`✅`) 즉각 출력 |

## 2. `Plan_*.md` 작성 및 `Execution Manifest` 규격
- **저장 경로**: `.agents/` 존재 시 `.agents/knowledge/Plan_<주제>.md`, 그 외 프로젝트 루트 `PLAN_<주제>.md` 또는 `PLAN.md` (`C:\Workspace` 루트 직하 생성 금지, 아티팩트 `Implementation Plan` 중복 생성 금지).
- **필수 상단 블록 (`Execution Manifest`)**:
  ```markdown
  ## Execution Manifest
  - **Complexity Tier**: `Tier 1` | `Tier 2` | `Tier 3`
  - **Do**: `<Model> (<Effort>)` | `<세션 전략>`
  - **Check**: `<Model> (<Effort>)` | `Do 동일 세션 유지`
  - **Act [정리]**: `Helium (Low)` | `/new`
  ```
- **필수 본문 항목**: ① 근본 원인 분석(RCA), ② 영향 범위(Impact Analysis), ③ 회귀 리스크 및 롤백 방안, ④ 검증 기준(Check Criteria).

## 3. Antigravity 네이티브 기능 역할 분리
- **Task List (`update_steps`)**: 3단계 이상 복합 작업에서 계획 확정 시 생성하고 단계 전환마다 갱신(1~2단계는 생략).
- **Walkthrough**: 멀티파일 구현·검증 완료 후 변경 요약, 검증 결과, 사용자 수동 확인 절차를 기록.
- **Workflows (`run_workflow`)**: 다수 파일·모듈 병렬 팬아웃, 다단계 파이프라인, 결과 집계에만 사용(단일 위임은 `research`/`self` 서브에이전트 사용).
- **핸드오프 포맷**:
  ```text
  🔄 [PDCA 핸드오프] 다음 <다음 단계>: <권장 모델 (Effort)> | <현 세션 유지 또는 /new>
  ▶ 복붙 프롬프트: @<계획파일명> 승인된 계획대로 구현 및 검증 진행해줘.
  ```
