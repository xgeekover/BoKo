# 서드파티 자산·라이브러리 대장 (D-013, ADR-0002, REQ-PROC-903)

> 저장소에 들어온 **모든** 서드파티 파일을 여기 적는다. 검사: `tests/unit/tools/test_project_settings.gd` PS-T08 —
> `addons/` 아래 폴더마다, `assets/fonts/` 아래 파일마다 이 표에 줄이 있어야 한다.
> 새 외부 의존(애드온·라이브러리·SDK)은 ADR로만 들인다(ARCHITECTURE §12.1 "외부 서비스" 행). 네트워크·텔레메트리·광고·결제 SDK 0.

| 경로 | 이름 · 버전 | 출처(공식) | 무결성 | 라이선스 | 저작권 | 용도 · 배포 | 들인 날 · 근거 |
|---|---|---|---|---|---|---|---|
| `addons/gdUnit4/` | GdUnit4 **6.2.3** | <https://github.com/godot-gdunit-labs/gdUnit4> 태그 `v6.2.3` — `https://github.com/godot-gdunit-labs/gdUnit4/archive/refs/tags/v6.2.3.zip` | zip 474,730 B, SHA-256 `8fb1a298af110be6d73067af66132bf036049deb6d5929d4a16756e18d2228bb`(TECH_SPIKE_REPORT §5.2 값과 일치) | MIT (`addons/gdUnit4/LICENSE`) | Copyright (c) 2023 Mike Schulze | 테스트 프레임워크 — **게임 빌드에 넣지 않는다**(내보내기 `exclude_filter`, ARCHITECTURE §10.2). zip의 `addons/gdUnit4/`만 복사, 수정 없음. 첫 `--import` 때 생긴 `.uid` 파일 포함 | 2026-11-29 · ADR-0002 결정 1, P1-A |

## 변경 이력

| 날짜 | 내용 |
|---|---|
| 2026-11-29 | 대장 생성, GdUnit4 6.2.3 등록(P1-A) |
