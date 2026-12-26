# SMOKE — 릴리스 빌드 자동 스모크(macos)

| 항목 | 값 |
|---|---|
| 커밋 | 9f530805435a33b6d3ca839dd4a91d627b9e2095 |
| 빌드 | Core 0.5.1 · 릴리스 패키지에서 꺼낸 사본(바이트 그대로) |
| 패키지 | BoKo-0.5.1-macos-universal.dmg |
| 패키지 SHA-256 | c24613cf19190411abd7da0f65139b7ac31c3fca6e7e8417d4dee7cacae9042b |
| 기기 | 개발 머신 · macOS 27.2 · arm64 |
| 실행자 | 자동(tools/release/smoke_release.sh) |
| 일시 | 2026-12-26 21:07 |
| 결과 | 통과 |
| 창 실행 | 통과 |
| 남은 인스턴스 잠금 | as_shipped:left_and_removed harness:none_left windowed:left_and_removed |
| 게임 바이트 | 실행 앞뒤 같음: 예 (파일 목록 해시 d04b25a468eb4445952fa6c658cd190484cb2e8ce325e316b49dab274dbae859) |

자동 기록이다. 사람이 하는 실행 확인(MAN-P8-01)을 대신하지 않는다.

```
SMOKE_RUN as_shipped PASS loaded=4 quarantined=0 errors=0 warnings=0 reasons=-
SMOKE_RUN harness PASS loaded=4 quarantined=0 errors=0 warnings=0 reasons=-
SMOKE_RUN windowed PASS loaded=4 quarantined=0 errors=0 warnings=0 reasons=-
```
