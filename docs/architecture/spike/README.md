# Tech spike copies (A1, Phase 0)

재현용 사본이다. 결과·해석은 `../TECH_SPIKE_REPORT.md` 를 본다.

- 각 하위 폴더(`exit_codes`, `classname`, `render`, `modules`, `i18n`, `lang`, `frameworks/*`)는 독립된 작은 Godot 프로젝트다. **스크래치 폴더로 복사해서** 실행한다(이 폴더 안에서 import 하면 `.godot/` 가 생긴다).
- 이 폴더의 `.gdignore` 는 Phase 1 루트 프로젝트가 이 사본들을 가져오지 않게 한다.
- 서드파티 애드온(GUT, GdUnit4)은 넣지 않았다. 버전·URL·SHA-256은 보고서 §5 참고. `frameworks/*` 에는 테스트 파일과 `project.godot` 만 있다.
- `tools/g`: 격리된 HOME으로 Godot 실행. `tools/to`: N초 타임아웃(perl). `tools/bench_reps.sh`: 렌더 벤치 반복.
- `ci/check_scripts.gd`: 모든 `.gd` 를 로드해 Logger로 오류를 세고 `quit(0|1)` — CI 3단계 후보.
