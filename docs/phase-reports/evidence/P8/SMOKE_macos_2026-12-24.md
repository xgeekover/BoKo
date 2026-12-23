# SMOKE — 릴리스 빌드 자동 스모크(macos)

| 항목 | 값 |
|---|---|
| 커밋 | 97e56ad3bd3fd630969db30e226c11a8432631d0 |
| 빌드 | Core 0.4.0 · 릴리스 패키지에서 꺼낸 사본(바이트 그대로) |
| 패키지 | BoKo-0.4.0-macos-universal.dmg |
| 패키지 SHA-256 | 7ee2f1c580ce775ecd238cee983a5469846e20a118580b0e5ce1ff398f855b2b |
| 기기 | 개발 머신 · macOS 27.2 · arm64 |
| 실행자 | 자동(tools/release/smoke_release.sh) |
| 일시 | 2026-12-24 06:10 |
| 결과 | 통과 |
| 창 실행 | 통과 |
| 남은 인스턴스 잠금 | as_shipped:left_and_removed harness:none_left windowed:left_and_removed |
| 게임 바이트 | 실행 앞뒤 같음: 예 (파일 목록 해시 2bdab644a8c20772222dc03d4a4d40fd2b9573b6a5a404b01968aa0b347c48ed) |

자동 기록이다. 사람이 하는 실행 확인(MAN-P8-01)을 대신하지 않는다.

```
SMOKE_RUN as_shipped PASS loaded=4 quarantined=0 errors=0 warnings=0 reasons=-
SMOKE_RUN harness PASS loaded=4 quarantined=0 errors=0 warnings=0 reasons=-
SMOKE_RUN windowed PASS loaded=4 quarantined=0 errors=0 warnings=0 reasons=-
```
