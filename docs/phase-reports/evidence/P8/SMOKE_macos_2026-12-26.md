# SMOKE — 릴리스 빌드 자동 스모크(macos)

| 항목 | 값 |
|---|---|
| 커밋 | 03efd3a9da5fdec45606a50d75d02eb3be9d3781 |
| 빌드 | Core 0.5.0 · 릴리스 패키지에서 꺼낸 사본(바이트 그대로) |
| 패키지 | BoKo-0.5.0-macos-universal.dmg |
| 패키지 SHA-256 | 3ed21dc4c0d17b04134a71cf365cfe4ee2683afc925185d101a4d286a59b18f7 |
| 기기 | 개발 머신 · macOS 27.2 · arm64 |
| 실행자 | 자동(tools/release/smoke_release.sh) |
| 일시 | 2026-12-26 10:56 |
| 결과 | 통과 |
| 창 실행 | 통과 |
| 남은 인스턴스 잠금 | as_shipped:left_and_removed harness:none_left windowed:left_and_removed |
| 게임 바이트 | 실행 앞뒤 같음: 예 (파일 목록 해시 79efbba008acd964b20331201ec2d24b4e2d020e460721ac2063a03a3cff244b) |

자동 기록이다. 사람이 하는 실행 확인(MAN-P8-01)을 대신하지 않는다.

```
SMOKE_RUN as_shipped PASS loaded=4 quarantined=0 errors=0 warnings=0 reasons=-
SMOKE_RUN harness PASS loaded=4 quarantined=0 errors=0 warnings=0 reasons=-
SMOKE_RUN windowed PASS loaded=4 quarantined=0 errors=0 warnings=0 reasons=-
```
