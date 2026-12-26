@abstract
class_name UpdatePort
extends RefCounted
## 새 버전 확인 · 내려받기 · 바꾸기(ADR-0033). **게임에서 인터넷을 쓰는 유일한 곳**이다 — 그 밖의 네트워크 금지(R-12 · REQ-SAFE-901)는 그대로다.
## 실구현: core/infrastructure/platform/update/web_update_adapter.gd · 시험 대역: tests/support/fake_update_port.gd.
## 규칙: 보내는 것은 요청 주소뿐(이름 · 기록 · 버전 없음) · 실패는 조용히(게임은 그대로) · 기다리는 일은 모두 뒤에서(poll로 알린다).

## 글 하나를 받았다(ok = 받음). 받지 못하면 text = ""
signal text_ready(url: String, ok: bool, text: String)
## 꾸러미 받기가 끝났다. code = &""(다 받음) | &"download_failed"
signal download_ended(code: StringName)
## 확인과 풀기가 끝났다. code = &""(됨) | &"bad_file"(해시가 다르거나 있어야 할 파일이 없음) | &"no_space"(쓰지 못함)
signal unpack_ended(code: StringName)

@abstract func releases_url() -> String
@abstract func file_url(version: String, file_name: String) -> String
## 글 받기(한 번에 하나). 끝나면 text_ready
@abstract func fetch_text(url: String, max_bytes: int) -> void
## 게임에 든 공개 열쇠로 서명 확인
@abstract func is_signed(payload: String, signature: String) -> bool
## 이 컴퓨터에서 스스로 바꿀 수 있는가: &""(된다) | &"not_here"(윈도우의 배포판이 아님) | &"read_only"(게임 폴더에 쓸 수 없음) | &"no_space"
@abstract func install_block() -> StringName
@abstract func download(url: String, file_name: String, size: int) -> void
@abstract func downloaded_bytes() -> int
@abstract func unpack(file_name: String, sha256: String) -> void
## 풀어 둔 새 게임을 "바꾸기" 일로 켠다. OK면 이 게임은 곧 꺼져야 한다(새 게임이 기다린다)
@abstract func start_swap(from_version: String) -> Error
## 받던 것을 그만둔다
@abstract func cancel() -> void
## 지난번 바꾸기가 어떻게 끝났는가: &""(없었음) | &"updated" | &"failed" — 켤 때 받은 인수
@abstract func last_result() -> StringName
## 지난 바꾸기가 남긴 것(내려받은 것 · 풀어 둔 것 · 앞 버전 파일)을 치운다. 메인 메뉴가 열린 뒤 — 새 버전이 잘 켜진 것을 본 다음이다
@abstract func clean_up() -> void
## 끌 때: 받던 것을 버리고 뒤 스레드가 끝나기를 기다린다
@abstract func close() -> void
## 매 프레임(Main) — 뒤에서 끝난 일을 신호로 알린다
@abstract func poll() -> void
