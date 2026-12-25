#!/usr/bin/env python3
"""창 없는 그리기(run_shot.sh)가 붙을 로컬 디버그 소켓 — 받은 것을 버리기만 한다.

Godot 4.7의 macOS embedded 디스플레이 드라이버는 편집기에 끼운 게임 창용이라 디버거 연결이 없으면 시작하다 죽는다.
127.0.0.1에만 열고, 부모 명령이 끝나면 함께 끝난다. 사용: debug_sink.py <포트> [<W>x<H>]
크기를 주면 붙은 게임에 창 크기를 알려 준다(embedded 창은 --resolution을 듣지 않고 편집기가 보내는 embed:window_size만 듣는다).
"""
import socket
import struct
import sys
import threading
import time

VAR_INT, VAR_STRING, VAR_VECTOR2I, VAR_ARRAY = 2, 4, 6, 28      # Godot Variant 종류 번호(이진 직렬화)
INT64 = 1 << 16


def pack_string(text: str) -> bytes:
    raw = text.encode()
    return struct.pack("<II", VAR_STRING, len(raw)) + raw + b"\0" * (-len(raw) % 4)


def pack_array(items: list) -> bytes:
    return struct.pack("<II", VAR_ARRAY, len(items)) + b"".join(items)


def size_packet(width: int, height: int) -> bytes:
    """원격 디버거 말 [이름, 스레드, [Vector2i 크기]] 한 덩어리."""
    size = struct.pack("<Iii", VAR_VECTOR2I, width, height)
    message = pack_array([pack_string("embed:window_size"), struct.pack("<Iq", VAR_INT | INT64, 1), pack_array([size])])
    return struct.pack("<I", len(message)) + message


def serve(conn: socket.socket, hello: bytes) -> None:
    try:
        for _ in range(3 if hello else 0):      # 게임이 듣기 시작하기 전에 간 것은 버려질 수 있다
            conn.sendall(hello)
            time.sleep(0.15)
        while conn.recv(65536):
            pass
    except OSError:
        pass


def main() -> None:
    hello = size_packet(*(int(v) for v in sys.argv[2].split("x"))) if len(sys.argv) > 2 else b""
    server = socket.socket()
    server.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    server.bind(("127.0.0.1", int(sys.argv[1])))
    server.listen(8)
    while True:
        conn, _ = server.accept()
        threading.Thread(target=serve, args=(conn, hello), daemon=True).start()


main()
