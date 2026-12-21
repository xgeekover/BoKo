# RD-LOW-01 보관본 등급 표시 — 근사 기준 기기(D-148)

> P7-P(Phase 7 단계 6 — 반박 검토 R-α M2 · D-155)가 보관 뒤에 더한 표시 파일이다. **두 `ARCHIVE_MANIFEST.json` 밖**에 두었고 보관본 파일은 한 바이트도 고치지 않았다.
> 보고서 = `docs/release/perf/2026-12-20_RD-LOW-01_P7_r1.md`.

| 항목 | 내용 |
|---|---|
| 등급 | 결과 `device.json` · 판정 `pt01.json` · `pt03.json` · `pt04.json` · `pt06.json`의 `class: low`는 **RD-LOW 근사(RD-LOW-01)**로 읽는다 — 사용자 결정 D-148(PERFORMANCE_PLAN §4.1 "사용자가 합의한 대체 환경"). 정의 밖 칸은 CPU 기본 클럭 하나(이름 1.80 GHz · `base_clock_mhz` 1992 — 정의 2.0 ~ 2.5 GHz). GPU · RAM · 화면 · OS는 정의 안 |
| 판정 값 | 판정 파일의 `MET`(PT-01) · `NOT_MET`(PT-04) · `UNDECIDABLE`(PT-03) · `COMPLETE`(PT-06)는 모두 **"근사(D-148)"** 판정이다 — 정의대로의 RD-LOW 판정이 아니다. 판정 도구는 결과의 `device.class`(런처 `-DeviceClass low`)를 읽을 뿐 근사를 따로 적지 않는다(`approx`였다면 `REFERENCE_ONLY approx`). `low`로 판정한 근거 = §4.1 "범위 밖 기기를 RD-LOW로 쓰려면 사용자가 합의한 대체 환경으로 승인" — D-148이 그 승인이다 |
| `device_notes.md` | `2026-12-20_RD-LOW-01_P7_smoke_3f90687/device_notes.md`의 "등급 초안: 범위 밖"은 세션이 적은 **초안**이다(§4.1 — 등급은 맥 쪽이 정함). 맥 쪽 결정은 D-148(2026-12-20 — 근사 기준 기기로 씀)이다. §4.1은 결정 번호를 `device_notes.md`에도 적으라 하지만 그 파일은 보관본(목록 안)이라 고치지 않고 이 파일이 대신한다 |
| 판정 도구 판 | 판정 `pt0N.json`은 P7-J2가 고친 도구(커밋 `93144f42` — PERFORMANCE_PLAN v0.6.4 입력 줄, D-143 Q-M-6 · D-144)로 냈다. **PT-01 달성은 이 입력 줄(pt01 입력 = BENCH-05 대본 결과만)에 기댄다**: J2 전 도구(커밋 `8b41268c`)로 같은 자료를 판정하면 `PT01_RESULT: REFERENCE_ONLY exact=unknown budget=ok reps=ok device=low transitions=100`(BENCH-05 밖 전환 20개는 정확 검사 칸이 없다) · `PT04_RESULT: NOT_MET device=low scenes=6 reps=short`(⑧ 작은 창 2행이 판정 행으로 들어가 반복 수 미달)이다. J2 커밋 시각(2026-12-20 07:07Z)은 이 세션 시작(`smoke` 08:30Z)보다 앞이다 — 자료를 보고 바꾼 규칙이 아니다 |
| 폴더 해시 | 이 파일을 더하기 전(보관 때) 폴더 목록 SHA-256 = `eb895f8a0497fbfde8e53e69968811fe3ee14c1b25194475790830777a5963b9`(1,059파일). 더한 뒤 값은 보고서 원자료 칸에 적었다(이 파일이 자기 해시를 담을 수 없다) |
