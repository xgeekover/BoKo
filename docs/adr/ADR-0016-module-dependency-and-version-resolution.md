# ADR-0016: 모듈 의존성·버전 해석 — 명시 범위, 위상 정렬, 순환·실패 전파, 신뢰 방향

- **상태**: Accepted (2026-11-29 사용자 Phase 0 승인)
- **날짜**: 2026-11-28
- **작성**: B2 모듈 시스템 설계자
- **근거 자료**: `docs/module-system/MODULE_SYSTEM.md` §1.3·§1.4·§2.2·§3.4.10·§5.4·§5.5, `DATA_MODEL.md` §2.3·§8.4·§9.2(Dependency)·§9.3, `ARCHITECTURE.md` §3.3(DependencyResolver)·§12, PRD I-20, BRIEF D-022

## 맥락

- 원문 §7: manifest에 `dependencies`, 검증 항목에 "의존성 호환성"·"Core 버전 호환성", 원문 §14 Module Test "버전 불일치"·"의존성 오류". 원문 §13 Phase 5 게이트 "모듈 간 독립성 확인".
- DATA_MODEL §9.2 `Dependency` = `module_id`, `min_version`, `max_version_exclusive|null`, `optional`. §9.3: 0.x 동안 Core `C ≥ M`, 1.0부터 MAJOR 일치, 순환은 모두 격리, 필수 의존 실패는 전파(`disabled_dependency`).
- v1의 `content_kind`는 `world`뿐이고 모듈 간 파일 참조가 금지된다 → 의존성이 실제로 하는 일이 적다. 반면 월드 잠금 순서(W1 → W2 …)는 흔하다. PRD I-20 기본안: 잠금 순서는 의존성이 아니라 `world.json` 진행 조건.
- 해석 결과는 결정적이어야 한다(같은 입력 → 같은 등록 순서·보고 — 골든 테스트, CI diff).

## 결정

1. **범위 문법을 두지 않는다**: `min_version`(포함)과 `max_version_exclusive`(배타, null = 상한 없음) 두 값만. 작성자 안내: 대상이 0.x면 상한 `0.(y+1).0`, 1.0 이상이면 `(x+1).0.0`.
2. **해석 알고리즘**(`DependencyResolver`, domain, O(V+E)):
   1. 선언 검사: `DEP_SELF`, `DEP_DUPLICATE`, `DEP_BAD_RANGE`.
   2. 대상 찾기(자기 오류가 있는 모듈도 "설치됨"으로 본다): 없음 → `DEP_MISSING`(필수) / `DEP_OPTIONAL_MISSING`(경고). 범위 밖 → `DEP_VERSION_MISMATCH` / `DEP_OPTIONAL_MISMATCH`(경고, 없는 것으로 취급). builtin → external 의존 → `DEP_TRUST_MISMATCH`.
   3. 순환: **필수** 간선만으로 Tarjan 강한 연결 요소, 크기 ≥ 2인 요소의 모든 모듈 `DEP_CYCLE`.
   4. 순서: Kahn 위상 정렬, 동률은 `module_id` 사전순.
   5. 전파: 위상 순서대로 — 자기 오류 → `quarantined`, 필수 의존 중 `ok`가 아닌 것이 있으면 `DEP_FAILED` → `disabled_dependency`, 그 밖 `ok`. 선택 의존은 실패를 전파하지 않는다.
3. **v1 의존성의 효과**는 ① 존재·버전 보장 ② 등록 순서 ③ 다른 모듈 NsId 참조 허가(잠금 조건 밖에서 다른 모듈 ID를 참조하려면 선언 필수, 아니면 `REF_UNDECLARED_DEPENDENCY`) 세 가지뿐. 다른 모듈의 파일·자산을 경로로 쓰는 일은 없다.
4. **잠금 해제 조건은 의존성이 아니다**: 다른 월드를 가리키는 조건은 선언 없이 쓰고, 대상 모듈이 **부팅에서 등록되지 않았으면** 충족으로 간주(`UnlockStatus.assumed`, 경고 `REF_UNLOCK_TARGET_MISSING`). 런타임 진입 실패(`unavailable`)는 "없음"이 아니며, 저장에 대상의 기록이 있으면 기록으로 판정한다(DATA_MODEL U-DM-09의 모듈 시스템 쪽 세부).
5. 4개 기본 월드는 서로 `dependencies`가 없다.
6. **Core 호환**은 `SemVer.core_compatibility()`로 판정해 `VERSION_CORE_TOO_OLD`·`VERSION_CORE_MAJOR_MISMATCH`를 내고, 쓰는 메커닉·블록의 `since_core`가 `minimum_core_version`보다 높으면 `VERSION_FEATURE_TOO_NEW`(최소 버전을 정직하게).

## 근거

- 두 값 범위는 아이용 콘텐츠 도구·SDK에서 해석 차이가 없다(`^0.2.3`의 의미를 모두가 같게 알지 않는다).
- 자기 오류가 있는 모듈도 "설치됨"으로 보면 오류 메시지가 정확해진다("없음"이 아니라 "있지만 격리됨" → `DEP_FAILED`).
- 필수 간선만으로 순환을 보면 선택 의존 때문에 멀쩡한 모듈이 격리되지 않는다. 사전순 동률 규칙으로 결정성이 생긴다.
- 잠금 순서를 의존성으로 표현하면 W1 하나가 빠질 때 W2~W4가 모두 `disabled_dependency`가 된다 → 원문 §7 "잘못된 모듈은 전체 게임에 영향을 주지 않도록 격리"와 Phase 5 "모듈 간 독립성"에 어긋난다. 간주 규칙은 한 섬이 빠져도 다른 섬이 영영 잠기지 않게 한다(아이 관점).
- builtin → external 금지: 출시 콘텐츠가 사용자 콘텐츠 유무에 묶이면 안 된다.

## 대안과 기각 이유

| 대안 | 기각 이유 |
|---|---|
| npm식 범위 문법(`^`, `~`, `>=…<…`) | 0.x에서 `^`의 의미가 특수해 오해가 잦다. 파서·문서 비용. 두 값으로 충분 |
| 잠금 순서를 `dependencies`로 | 독립성·격리 위반(위 근거) |
| 순환 시 고리 하나만 끊고 나머지 로드 | 어느 쪽을 끊을지 임의적 → 비결정적·설명 곤란 |
| 선택 의존 범위 밖이면 오류 | 선택 의존의 뜻("없어도 된다")과 모순 |
| 없는 모듈을 가리키는 잠금 조건은 "미충족" | 한 모듈 고장으로 뒤 월드가 영영 잠김 |

## 결과

- 장점: 예측 가능한 격리 범위(모듈 간 영향은 `module_id` 중복과 필수 의존 전파뿐), 결정적 순서, 간단한 작성 규칙.
- 단점: 범위 표현력이 낮다(여러 구간 OR 불가) — v1에서 필요 사례 없음. 간주 규칙 때문에 커리큘럼 순서를 건너뛸 수 있는 상황이 이론상 있다(대상 모듈이 설치에 없을 때만).
- 후속: Phase 1 `SemVer`·`DependencyResolver` 단위 테스트(MT-067·MT-070~079), B3의 U-DM-09 확인, 향후 `content_kind: asset_pack` 도입 시 "의존 모듈 자산 키" 규칙 ADR.

## 관련 REQ·문서

- REQ-MOD-014·033·040·041·046·906, REQ-TEST-017·018, REQ-PROC-153
- BRIEF D-009·D-022 / DATA_MODEL §2.3·§8.4·§9.2·§9.3 / ARCHITECTURE §3.3·§12 / PRD I-20 / MODULE_SYSTEM §5.4·§5.5

## 개정 이력

- 개정(2026-11-28, 수정 라운드 1 F5 — 결정 유지): "결과 > 후속"의 "B3의 U-DM-09 확인"은 끝났다 — DATA_MODEL v0.3 §8.4·§15가 결정 4(부팅 미등록일 때만 충족 간주, 런타임 `unavailable` 제외, 저장 기록 우선)를 반영해 U-DM-09를 "해소"로 적었고 GAME_DESIGN이 동의했다(MODULE_SYSTEM DMP-8 반영됨).
