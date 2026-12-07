# Project Status

## 현재 현황 (2026-12-07)
- 신규 프로젝트 표준 구조(`.agents/rules/`, `.agents/skills/`, `.agents/knowledge/`) 및 지식 베이스 초기화 완료.
- 전역 설정 SSOT(`config/`) 및 배포·무결성 검증 스크립트(`sync.ps1`) 운영 중.
- 최근 세션 아카이브: [[Session_Summary_20261207]]

## 핵심 결정 요약
- **SSOT & 배포 자동화**: `config/` 하위 5개 핵심 관리 파일을 단일 진실 공급원으로 유지하며, 배포 시 자동 백업 및 SHA-256 해시 일치 검증을 강제한다.
- **가성비 중심 PDCA 모델 라우팅**: 작업 성격(`Plan` / `Do` / `Check` / `Action` / `Lookup`)과 모델 체급을 매핑하여 과스펙 토큰 낭비와 저스펙 재작업을 동시에 방지한다.
- **컨텍스트·안전 제어**: 부분 열람·출력 캡핑 규칙 및 브라우저 자동 조작 차단 훅(`block-browser.ps1`)을 전역 적용한다.

## 다음 작업 (Next Steps)
- 신규 모델 출시, 체급 변경 또는 Antigravity 신규 기능 도입 시 `config/AGENTS.md` 및 전역 스킬 개정.
- 개정 후 `sync.ps1` 실행으로 로컬 시스템(`~/.gemini/config/`) 동기화 및 동작 검증.

---
관련 문서: [[GOAL]] | [[README]]

#Knowledge #Status
