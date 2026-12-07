# Project Charter: 전역 프롬프트 관리 (Global Prompt Management)

## 1. 핵심 목표 (Mission)
- **Gemini 가성비 극대화**: 토큰·컨텍스트 소비 대비 추론 및 작업 품질을 최대한 끌어올릴 수 있도록 로컬 컴퓨터의 시스템 전역 프롬프트와 에이전트 구성을 설계·유지보수한다.
- **변화 대응 최적화**: Gemini 모델 라인업·체급이 업데이트되거나 Antigravity / CLI 도구 사용 방식·기능(스킬, 훅, 서브에이전트 등)이 변경될 때 전역 설정을 즉각 개정하여 항상 최적의 운영 상태를 유지한다.

## 2. 관리 범위 (Scope & SSOT)
- **전역 에이전트 규칙**: `config/AGENTS.md` (토큰·출력 밀도 최적화, PDCA 적응형 모델 전략, 안전·보안 및 지식 베이스 규격)
- **전역 가드레일 훅**: `config/hooks.json`, `config/hooks/block-browser.ps1`
- **전역 정형 스킬**: `config/skills/project-registration/`, `config/skills/session-archiving/` 등 반복 워크플로우 자동화 스킬
- **동기화 파이프라인**: `sync.ps1` 기반 기존 설정 백업(`~/.gemini/backups/`), 배포(`~/.gemini/config/`), SHA-256 해시 무결성 검증

## 3. 운영 원칙 (Principles)
- **SSOT 일원화**: 전역 설정은 직접 수정하지 않고 본 워크스페이스(`config/`)에서 개정·검증한 뒤 `sync.ps1`로 반영한다.
- **실측 기반 튜닝**: 불필요한 사족·전체 파일 열람·과스펙 모델 사용 등 토큰 누수 요인을 지속 식별하여 규칙과 스킬로 제어한다.

---
관련 문서: [[README]] | [[STATUS]]

#Charter #GOAL #Knowledge
