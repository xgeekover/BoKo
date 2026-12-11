# W1 기준 해답 임시 검증기 (Phase 0, Python)

GAME_DESIGN 작성자(B3)가 CODING_ENGINE §8 의미 규칙을 Python으로 옮겨 W1 스테이지 기준 해답과 par를 검증한 도구. **정식 검증이 아니다** — 정식은 Phase 4 GdUnit4 자동 테스트(실제 BoardSimulation). Phase 4에서 두 결과를 대조하는 기준선으로 쓴다.

- 실행: `python3 verify.py` → 마지막 줄 `ALL OK` (2026-11-28 수정 라운드 1 F2 재실행: 해답 30 일치, checks 237, failed 0)
- `boko_sim.py` 시뮬레이터(tick·`timed_platform` — 서 있는 동안 사라지면 낙하 TP-3, `sense_blocked`는 `tick + 1` 기준 TP-5, 반복 열쇠 `tick mod L` TP-7), 프로그램 검증(`validate_program` — 팔레트·`max_blocks`·`block_limits`·`palette.input_limits`), `preset_variables`
- `w1_stages.py` W1 12개 스테이지(DATA_MODEL v0.3 형식), `search.py` par 최소성 탐색(`input_limits`·`on_goals_met` 반영)
- `sketches.py` W2~W4 스케치 점검(의도 해답 · L1만으로 불가 · 앞 월드 전략 `SHORTCUTS` · `max_blocks ≥ 의도 해답 + 2`) — `python3 sketches.py [module|stage]`
- 문서 생성: W1 = `python3 verify.py && python3 gen_w1.py && python3 gen_w1_tables.py && python3 build_w1_doc.py` (`w1_head.md`·`w1_summary_notes.md`·`w1_tail.md`가 손으로 쓴 부분) / W2~W4 = P5부터 각자(W2 `w2_*` · W3 P5-C3 · W4 손 + `w4_verify.py`) — `gen_worlds.py`는 월드 파일을 쓰지 않는다(공유 함수만)
- **W4 별항구(P5-C4, Phase 5)**: `w4_verify.py`가 **모듈 데이터 그대로**(`modules/space_adventure/stages/*.json`)를 이 시뮬레이터로 돌려 `out/w4_verify.json`(제품 엔진 대조 기준선 — `tools/development/content/compare_baseline.py <엔진 결과> --baseline …/out/w4_verify.json`)과 형식 규칙·개념 필수성 결과를 낸다. `w4_search.py` = 개념 블록을 뺀 팔레트로 블록 n개 이하 프로그램 전수 탐색(시험한 n까지만 주장). 실행 `cd docs/game-design/worlds/sim && PYTHONDONTWRITEBYTECODE=1 python3 w4_verify.py`(약 40분, `--quick` = 전수 탐색 생략, `--only s11` = 그 스테이지만 다시). W4 월드 파일은 v0.3부터 손으로 고친다. `gen_worlds.py`는 W2·W3·W4 모두 거부(덮어쓰기 금지 표 `OWN_GENERATOR` — CR-C2-1 · CR-C3-3)
- `boko_sim_v0_pulse.py`는 D-031 이전 초안(참고용), `explore.py`·`show_sk.py`는 탐색 보조
- 바이트코드 캐시를 남기지 않으려면 `PYTHONDONTWRITEBYTECODE=1`
