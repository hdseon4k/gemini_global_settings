---
name: workspace-governance
description: Workspace 7대 표준 폴더 거버넌스(roles, projects, lab, tools, knowledge, _meta, _archive), 영문 대문자 명명 규칙, Obsidian 지식 베이스(.agents/knowledge/) 및 Self-Evolving Tooling(TOOLS.md, Skillification) 규격을 제공합니다. 신규 폴더·프로젝트 배치, Obsidian 문서 작성, 자산 이관·승격 시 참조합니다.
---

# Workspace Governance & Obsidian Knowledge Base

## 1. Workspace 7대 표준 폴더 및 수명주기
Workspace 루트(`C:\Workspace`) 직하에 임의 파일·비표준 폴더·루트 `.git`/`.agents` 생성을 절대 금지한다(`hooks.json` 물리 차단). 산하 **역할·프로젝트 폴더명은 모두 영문 대문자**(예: `roles/CTO`, `roles/CTO/THERMOSEP`, `projects/TSQAS`, `lab/NEXUS-EDGE`)로 통일한다(`_meta/global-prompts` 등 인프라 저장소 제외).

| 표준 폴더 | 역할 및 수명주기(Lifecycle) |
| :--- | :--- |
| `roles/` | C-Level 사내 역할별 상시 직무·전략·초기 기획 및 직속 프로젝트 허브 (`roles/<ROLE>/`). 전사 공식 제품·실험 전환 시 `projects/` 또는 `lab/`으로 승격. |
| `projects/` | 전사 공식 개발·운영·상용 IP 프로젝트 (`projects/<NAME>/`, 프로젝트별 독립 Git 및 `.agents/` 운영). |
| `lab/` | 전사 기술 PoC·프로토타입·단기 실험 샌드박스 (`lab/<TOPIC>/`, 정규화 시 `projects/` 승격, 종료 시 `_archive/` 이관). |
| `tools/` | 단일 프로젝트에 종속되지 않는 범용 스크립트·CLI 유틸리티 (`Skillification` 공용 도구 배치처). |
| `knowledge/` | 역할·프로젝트 무관 범용 기술 노트·도메인 레퍼런스 허브. |
| `_meta/` | 워크스페이스 인프라 및 전역 프롬프트·스킬·훅 SSOT 관리 (예: `_meta/global-prompts`). |
| `_archive/` | 완료·중단·폐기 자산 보관소 (명시적 지시 전 탐색·인덱싱·수정 금지). |

## 2. Obsidian 지식 베이스 규격 (`.agents/knowledge/`)
- 문서 하단에 목적별 태그(`#Knowledge`, `#Session`, `#ADR`, `#Tools`, `#Status`)를 추가하고, 핵심 허브(`[[GOAL]]`, `[[STATUS]]`, `[[README]]` 중 1개 이상)를 연결한다(사용자 수동 링크 구조 임의 변경 금지).
- 지식 베이스 마크다운 내부는 확장자 없는 위키링크(`[[파일명]]`)만 사용하고, 채팅 응답은 `file:///` 링크를 유지한다.

## 3. Self-Evolving Tooling
- **`Reuse-Before-Build`**: 스크립트 작성·복합 CLI 실행 전 `<skills>` 목록을 우선 확인하고, `.agents/`가 존재하는 프로젝트는 세션 최초 1회 `.agents/knowledge/TOOLS.md`를 조회해 기존 런타임 경로(`.venv`, `pnpm`, `cargo` 등)와 도구를 재사용한다.
- **레시피 즉시 기록**: 시행착오를 해결해 확립한 실행 명령·플래그·트러블슈팅 레시피는 `.agents/knowledge/TOOLS.md`에 1~2줄로 즉시 갱신한다(`.agents/` 존재 시).
- **`Skillification`**: 2회 이상 재사용되거나 절차가 복합적인 커스텀 스크립트는 `scratch/`에 폐기하지 않고 프로젝트 도구 폴더 또는 `.agents/skills/<도구명>/SKILL.md`(하위 `scripts/` 포함)로 패키징한다.
