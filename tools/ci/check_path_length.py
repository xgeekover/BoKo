#!/usr/bin/env python3
"""C4_paths 저장소 경로 길이 검사 (P7-T2 — Queen D-145 · D-155, ARCHITECTURE §10.2 "저장소 경로 길이").

추적 파일(`git ls-files -z`) 경로의 글자 수(저장소 루트 기준 · `/` 하나 = 1자 — Windows `\\`도 1자)를 재서 가장 긴 것이 한도(기본 230)를
넘는지 본다. **경고 검사**다: 넘어도 종료 0 · 마지막 줄 WARN — 판정 PL1(judge_ci.py)이 `warn`으로 남긴다(실패로 세지 않음). 고치는 길은
이름 줄이기 **제안**뿐이다(보관본 폴더 이름은 매니페스트 · 보고서 인용이 걸려 Queen이 정한다 — D-145).
까닭(D-145): Windows 경로 한도 MAX_PATH = 260(끝 NUL 포함 → 경로 259자). `core.longpaths`를 켜지 않은 Git for Windows는 그보다 긴 경로를
checkout하지 못하고, 그러면 색인을 만들지 못한 채 일부 파일이 없는 작업 트리가 남는다(RD-LOW 1차 세션 2-1 — 그때 저장소 최장 246자 +
사용자 폴더). 한도 230 = clone 폴더(드라이브 · 구분자 포함)에 259 − 1 − 230 = **28자**를 남긴다(예 `C:\\Users\\<14자 이름>\\BoKo` 안쪽 ·
지시서의 `C:\\bk`는 넉넉함). 출력 마지막 칸 `clone_root_budget` = 지금 최장 경로로 남는 clone 폴더 글자 수(259 − 1 − max).
출력: 넘는 경로가 있으면 긴 순서로 `PATH_LENGTH_OVER <len> <path>`(최대 --list 줄) · 넘는 경로를 앞 조각으로 묶은 `PATH_LENGTH_GROUP <수> <최장> <앞 조각>`
(줄이기 제안의 단위) · 마지막 줄 `PATH_LENGTH RESULT: PASS|WARN|FAIL max=<n> limit=<L> over=<k> files=<m> clone_root_budget=<b> longest=<path>`.
종료 코드 0(PASS · WARN) · 1(FAIL — git 목록을 못 읽음) · 2(사용법). 표준 라이브러리만.
실행: python3 -I tools/ci/check_path_length.py [--repo <저장소 루트>] [--max N] [--list N] [--group-depth N]
"""
import os
import subprocess
import sys

WINDOWS_MAX_PATH_CHARS = 259      # MAX_PATH 260 − 끝 NUL
DEFAULT_LIMIT = 230               # 제안 근거 = 머리 주석(D-145 — clone 폴더 28자 몫)
DEFAULT_LIST = 20
DEFAULT_GROUP_DEPTH = 5           # docs/release/perf/data/<보관본>/<결과 폴더> 단위로 묶는다


def usage():
    print("usage: check_path_length.py [--repo DIR] [--max N] [--list N] [--group-depth N]", file=sys.stderr)
    return 2


def tracked_paths(repo):
    p = subprocess.run(["git", "-C", repo, "ls-files", "-z"], stdin=subprocess.DEVNULL, capture_output=True, timeout=60)
    if p.returncode != 0:
        raise RuntimeError((p.stderr or b"").decode("utf-8", "replace").strip()[:200] or "git ls-files exit %d" % p.returncode)
    return [x.decode("utf-8", "surrogateescape") for x in p.stdout.split(b"\0") if x]


def main(argv):
    here = os.path.dirname(os.path.abspath(__file__))
    repo = os.path.abspath(os.path.join(here, "..", ".."))
    limit, n_list, depth = DEFAULT_LIMIT, DEFAULT_LIST, DEFAULT_GROUP_DEPTH
    i = 1
    try:
        while i < len(argv):
            k = argv[i]
            if k == "--repo":
                repo = os.path.abspath(argv[i + 1]); i += 2
            elif k == "--max":
                limit = int(argv[i + 1]); i += 2
            elif k == "--list":
                n_list = int(argv[i + 1]); i += 2
            elif k == "--group-depth":
                depth = int(argv[i + 1]); i += 2
            else:
                return usage()
    except (IndexError, ValueError):
        return usage()
    if limit < 1 or limit > WINDOWS_MAX_PATH_CHARS or n_list < 0 or depth < 1:
        return usage()
    try:
        paths = tracked_paths(repo)
    except (OSError, subprocess.SubprocessError, RuntimeError) as e:
        print("PATH_LENGTH RESULT: FAIL reason=git_ls_files detail=%s" % str(e).replace("\n", " ")[:160])
        return 1
    if not paths:
        print("PATH_LENGTH RESULT: FAIL reason=no_tracked_files")
        return 1
    longest = max(paths, key=lambda s: (len(s), s))
    top = len(longest)
    over = sorted((p for p in paths if len(p) > limit), key=lambda s: (-len(s), s))
    for p in over[:n_list]:
        print("PATH_LENGTH_OVER %d %s" % (len(p), p))
    if len(over) > n_list:
        print("PATH_LENGTH_OVER ... %d more" % (len(over) - n_list))
    groups = {}
    for p in over:
        key = "/".join(p.split("/")[:depth])
        n, mx = groups.get(key, (0, 0))
        groups[key] = (n + 1, max(mx, len(p)))
    for key, (n, mx) in sorted(groups.items(), key=lambda kv: (-kv[1][1], kv[0])):
        print("PATH_LENGTH_GROUP %d %d %s" % (n, mx, key))
    verdict = "WARN" if over else "PASS"
    print("PATH_LENGTH RESULT: %s max=%d limit=%d over=%d files=%d clone_root_budget=%d longest=%s" % (
        verdict, top, limit, len(over), len(paths), WINDOWS_MAX_PATH_CHARS - 1 - top, longest))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
