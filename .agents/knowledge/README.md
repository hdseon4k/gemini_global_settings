# Knowledge Base Index

본 저장소는 로컬 시스템의 Gemini 전역 프롬프트 및 에이전트 설정 최적화를 위한 프로젝트 지식 베이스입니다.

## 1. 핵심 허브 문서
- [[GOAL]]: 프로젝트 헌장, 핵심 목표(Gemini 가성비 극대화 및 모델·사용법 변경 대응) 및 SSOT 관리 범위
- [[STATUS]]: 현재 진행 현황, 핵심 설계 결정 요약 및 다음 작업 목록
- [[TOOLS]]: 런타임 환경, 검증된 동기화·검증 CLI 레시피 및 재사용 스크립트 레지스트리

## 2. 문서 작성 및 ADR 가이드
- **링크 규격**: 본 지식 베이스(`.agents/knowledge/`) 내부 문서 간 연결은 확장자 없는 Obsidian 위키링크(`[[파일명]]`)만 사용한다.
- **태그 및 허브 연결**: 모든 지식 문서는 하단에 목적별 태그(`#Knowledge`, `#ADR`, `#Session`, `#Tools`, `#Status` 등)를 부여하고 핵심 허브(`[[GOAL]]`, `[[STATUS]]`, `[[README]]` 중 1개 이상)를 연결한다.
- **ADR (Architecture Decision Record)**:
  - 모델 체급 정책 변경, 프롬프트 구조 개편, 훅·스킬 추가 등 주요 의사결정 시 `ADR_[번호]_[주제].md` 형식으로 기록한다.
  - 필수 구성: 배경(Context) → 결정(Decision) → 근거 및 가성비 영향(Consequences) → 하단 허브 링크(`[[README]]`, `[[GOAL]]`) 및 태그(`#Knowledge #ADR`).
- **세션 아카이브**: 세션 종료 시 `session-archiving` 스킬을 통해 작업 내역을 아카이빙하고 `#Knowledge #Session` 태그로 관리한다.

---
관련 문서: [[GOAL]] | [[STATUS]] | [[TOOLS]]

#Knowledge #README
