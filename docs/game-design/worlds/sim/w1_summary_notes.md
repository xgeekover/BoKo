보코 시작 방향 곡선(GAME_DESIGN §3.2): s01~s04 `N`(카메라를 등짐) → s05~s07 `E` → s07에서 처음 `S`를 보며 회전(스위치에서 나올 때) → s08~ 섞임.
별 기준: 모든 스테이지 `two_star_block_slack = 2`, `par.commands` 사용(GAME_DESIGN §7.2). 실행 한도: 스테이지마다 `execution_limits.max_commands = max(50, 3 × par.commands)`(CODING_ENGINE §7.1 권고). 보상: 일반·튜토리얼은 Core 기본(첫 성공 코인 10·XP 20, 새 별당 5·5), s12는 도전 보상(30·50, 새 별당 10·10).
보석 총 7개(s03·s05·s06·s11 각 1, s12 3), 코인 15개(모두 par 경로 위 — 검증 항목).
