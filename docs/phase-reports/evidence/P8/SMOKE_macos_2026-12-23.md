# SMOKE — 릴리스 빌드 자동 스모크(macos)

| 항목 | 값 |
|---|---|
| 커밋 | a5651f60bcc0c0a949174a504c6260998fed62f6 |
| 빌드 | Core 0.3.5 · 릴리스 패키지에서 꺼낸 사본(바이트 그대로) |
| 패키지 | BoKo-0.3.5-macos-universal.dmg |
| 패키지 SHA-256 | ab8771c2c5e06b888129d303c37993ffb0fc1cdb880b34d0d56f785bdf5e1ac6 |
| 기기 | 개발 머신 · macOS 27.2 · arm64 |
| 실행자 | 자동(tools/release/smoke_release.sh) |
| 일시 | 2026-12-23 01:09 |
| 결과 | 통과 |
| 창 실행 | 통과 |
| 남은 인스턴스 잠금 | as_shipped:left_and_removed harness:none_left windowed:left_and_removed |
| 게임 바이트 | 실행 앞뒤 같음: 예 (파일 목록 해시 5cad75f1784329227d39d93cb7e3e01b148a63330a91ae0444a910f59d3fd3a4) |

자동 기록이다. 사람이 하는 실행 확인(MAN-P8-01)을 대신하지 않는다.

```
SMOKE_RUN as_shipped PASS loaded=4 quarantined=0 errors=0 warnings=0 reasons=-
SMOKE_RUN harness PASS loaded=4 quarantined=0 errors=0 warnings=0 reasons=-
SMOKE_RUN windowed PASS loaded=4 quarantined=0 errors=0 warnings=0 reasons=-
```
