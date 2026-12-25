#!/usr/bin/env python3
"""창 없는 그리기(run_shot.sh)가 붙을 로컬 디버그 소켓 — 받은 것을 버리기만 한다.

Godot 4.7의 macOS embedded 디스플레이 드라이버는 편집기에 끼운 게임 창용이라 디버거 연결이 없으면 시작하다 죽는다.
127.0.0.1에만 열고, 부모 명령이 끝나면 함께 끝난다. 사용: debug_sink.py <포트>
"""
import socket
import sys
import threading


def drain(conn: socket.socket) -> None:
    try:
        while conn.recv(65536):
            pass
    except OSError:
        pass


def main() -> None:
    server = socket.socket()
    server.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    server.bind(("127.0.0.1", int(sys.argv[1])))
    server.listen(8)
    while True:
        conn, _ = server.accept()
        threading.Thread(target=drain, args=(conn,), daemon=True).start()


main()
