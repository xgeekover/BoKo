@abstract
class_name SpeechPort
extends RefCounted
## 읽어 주기 포트 — **스텁**(Phase 6 단계 0 계약, P6-S — ARCHITECTURE §5.8.1 · ADR-0025 · REQ-UI-809). 이름·인수·반환 꼴만 정했다.
## 실구현(P6-AX): core/infrastructure/platform/godot_speech_adapter.gd(운영체제 음성만 — 네트워크 0) · 시험 대역: tests/support/fake_speech_port.gd.
## 규칙 SP-1~SP-5(ARCHITECTURE §5.8.1): 포트가 없거나(AppServices.speech = null) 음성이 0개면 「🔊」 버튼을 숨긴다 ·
## 화면에 보이는 번역 문장을 읽는다 · 운영체제 음성은 오디오 버스를 거치지 않으므로 음량은 인수로 받는다 · 창 포커스를 잃으면 멈춘다.
## 그 로케일("ko" | "en")에 쓸 수 있는 음성 ID 목록(없으면 빈 목록)
@abstract func list_voices(locale: String) -> PackedStringArray
## 문장 하나 읽기(앞에 읽던 것은 멈춘다). volume 0.0~1.0. 시작하면 true, 음성이 없거나 실패하면 false
@abstract func speak(text: String, locale: String, volume: float) -> bool
## 읽기 멈춤(읽는 것이 없으면 아무 일 없음)
@abstract func stop() -> void
## 지금 읽는 중인가
@abstract func is_speaking() -> bool
