#!/usr/bin/env python3
"""P7-M 원자료 보관본 만들기 — 결과 폴더(build/perf/… — git 밖)를 docs/release/perf/data/<날짜>_<device_id>_P7/<결과 이름>/로 옮겨 적는다.
표준 라이브러리만, `python3 -I`. PERFORMANCE_PLAN §7.3 "판정에 쓴 실행 폴더를 압축 없이 복사(파일 크기가 크면 frame_ms만 남기고 samples는
1/10로 줄인 사본 + 원본 SHA-256)"를 따른다.

  · 옮기는 것: 계획 · 요약 · 조건 파일(plan.json · ab_plan.json · summary.txt · rd_result.txt · conditions_session.txt · device.json · build_info.json ·
    RD 세션 메모 session_notes.md · device_notes.md — D-147)과
    실행 폴더마다 런처 파일(conditions.json · run_env.json · rss.csv · cpu.csv · gpu_util.csv · stdout.log · skipped.json · timeout.json ·
    soak_checkpoints.jsonl · soak_stage_pass.jsonl)과 결과 JSON(`boko.perf_result`). 사용자 폴더(home*/) · 로그(matrix.log · ab.log)는 옮기지 않는다.
  · 결과 JSON이 --max-json-kb(기본 160)보다 크면 줄인 사본: frame_ms는 그대로, samples · samples_1s · frame_cpu_gpu의 틀마다 배열 ·
    content_stats 구간의 frames_ms · covered는 --decimate(기본 10)개마다 하나. 칸 `archive_reduced` = {원본 SHA-256 · 크기 · 줄인 칸 · 배수}.
    판정 출력(pt0N.json)은 줄이기 전 원본으로 낸 것이다(원본은 build/ — 원본 SHA-256으로 대조).
  · 글 파일(.json · .jsonl · .csv · .log · .txt)의 절대 경로는 지운다: 결과 폴더 경로 → `<result>`, 저장소 경로 → `<repo>`, 홈 → `~`,
    그 밖 사용자 홈 꼴(`/` + `Users/<이름>`) → `~`, 외부 볼륨 · 임시 폴더 꼴(`/` + `Volumes/…` · `/` + `private/…`)은 `<abs>`로. 바꾼 파일은 목록에 원본 SHA-256과 함께 적는다.
  · 목록 `ARCHIVE_MANIFEST.json`(format boko.p7m_archive): 파일마다 상대 경로 · 보관본 SHA-256 · 크기 · (줄였거나 경로를 바꿨으면) 원본 SHA-256 · 크기.
  · (P7-P 후속 — Queen D-157 · D-145, CI `C4_paths` · 판정 PL1과 같은 셈) **경로 길이 미리 보기**: 옮기기 전에 보관될 모든 파일(목록 포함)의
    저장소 기준 경로 글자 수(`/` 하나 = 1자)를 재서 --max-path(기본 230 — `tools/ci/check_path_length.py` DEFAULT_LIMIT과 같은 값)를 넘으면 긴 순서로
    `P7M_ARCHIVE_PATH_OVER <글자 수> <경로>`를 찍고 **아무것도 쓰지 않은 채** 종료 1(`P7M_ARCHIVE: REFUSED path_over=<k> max=<n> limit=<L>`).
    --allow-long-paths면 같은 줄을 경고로 찍고 옮긴다. 보관 폴더가 --repo 밖이면 재지 않는다(`P7M_ARCHIVE_PATH_CHECK skipped=outside_repo`).
    줄이는 길 = 보관 폴더 · 결과 폴더 이름을 짧게(보관본 이름 되풀이 빼기 — PHASE7_NOTES_T2.md 2.3절).
사용: python3 -I tools/performance/p7m_archive.py <결과 폴더> <보관 폴더> [--max-json-kb 160] [--decimate 10] [--repo <저장소>]
      [--max-path 230] [--allow-long-paths]
표준 출력 마지막 줄 `P7M_ARCHIVE: files=<n> bytes=<b> reduced=<r> sanitized=<s>`(거절이면 `P7M_ARCHIVE: REFUSED …` · 종료 1).
"""
import hashlib
import json
import os
import re
import shutil
import sys

KEEP_TOP = {"plan.json", "ab_plan.json", "summary.txt", "rd_result.txt", "conditions_session.txt", "device.json", "build_info.json",
            "session_notes.md", "device_notes.md"}   # (D-147) RD 세션 메모 — RD_SESSION_GUIDE 3절 · 8절이 결과 폴더에 둔다
KEEP_RUN = {"conditions.json", "run_env.json", "rss.csv", "cpu.csv", "gpu_util.csv", "stdout.log", "skipped.json", "timeout.json",
            "soak_checkpoints.jsonl", "soak_stage_pass.jsonl", "build_info.json", "device.json", "summary.txt"}
TEXT_EXT = (".json", ".jsonl", ".csv", ".log", ".txt")
RUN_RE = re.compile(r"^\d{8}T\d{6}Z-BENCH-\d\d")
MAX_PATH_CHARS = 230   # tools/ci/check_path_length.py DEFAULT_LIMIT(D-145 — Windows MAX_PATH 259자에서 clone 폴더 28자 몫)
MANIFEST = "ARCHIVE_MANIFEST.json"


def sha(b):
    return hashlib.sha256(b).hexdigest()


def decimate(v, k):
    return v[::k] if isinstance(v, list) and len(v) > k else v


def reduce_result(d, k):
    reduced = []
    for key in ("samples", "samples_1s"):
        if isinstance(d.get(key), list) and len(d[key]) > k:
            d[key] = decimate(d[key], k)
            reduced.append(key)
    fcg = d.get("frame_cpu_gpu")
    if isinstance(fcg, dict):
        for key, v in list(fcg.items()):
            if isinstance(v, list) and len(v) > k and key != "measured_viewports":
                fcg[key] = decimate(v, k)
                reduced.append("frame_cpu_gpu." + key)
    cs = d.get("content_stats")
    if isinstance(cs, dict):
        for sg in cs.get("segments") or []:
            for key in ("frames_ms", "covered"):
                if isinstance(sg.get(key), list) and len(sg[key]) > k:
                    sg[key] = decimate(sg[key], k)
                    if "content_stats.segments." + key not in reduced:
                        reduced.append("content_stats.segments." + key)
    return reduced


def sanitize(text, subs):
    out = text
    for a, b in subs:
        if a:
            out = out.replace(a, b)
    out = re.sub(r"/" + r"Users/[^/\s\"']+", "~", out)
    out = re.sub(r"/(" + "Vol" + "umes|pri" + "vate" + r")/[^\s\"',)]*", "<abs>", out)
    return out


def path_over(dst, repo, rels, limit):
    """보관될 경로(저장소 기준 · `/` 구분)가 limit 글자를 넘는 것 → [(글자 수, 경로)] 긴 순서. 보관 폴더가 저장소 밖이면 None"""
    base = os.path.relpath(dst, repo).replace(os.sep, "/")
    if base == ".." or base.startswith("../") or os.path.isabs(base):
        return None
    over = []
    for rel in rels:
        full = rel if base == "." else base + "/" + rel
        if len(full) > limit:
            over.append((len(full), full))
    return sorted(over, key=lambda x: (-x[0], x[1]))


def main(argv):
    if len(argv) < 2:
        print(__doc__.strip().splitlines()[-3], file=sys.stderr)
        return 2
    src, dst = os.path.abspath(argv[0]), os.path.abspath(argv[1])
    max_kb = 160
    k = 10
    repo = os.getcwd()
    if "--max-json-kb" in argv:
        max_kb = int(argv[argv.index("--max-json-kb") + 1])
    if "--decimate" in argv:
        k = int(argv[argv.index("--decimate") + 1])
    if "--repo" in argv:
        repo = os.path.abspath(argv[argv.index("--repo") + 1])
    limit = MAX_PATH_CHARS
    if "--max-path" in argv:
        limit = int(argv[argv.index("--max-path") + 1])
    allow_long = "--allow-long-paths" in argv
    home = os.path.expanduser("~")
    subs = [(src, "<result>"), (repo, "<repo>"), (os.path.realpath(src), "<result>"), (home, "~")]
    picked = []                                   # (원본 경로, 이름, 결과 JSON인가) — 경로 길이를 먼저 보고 옮긴다
    for dp, dn, fn in os.walk(src):
        rel_dir = os.path.relpath(dp, src)
        parts = [] if rel_dir == "." else rel_dir.split(os.sep)
        if any(p.startswith("home") for p in parts):
            dn[:] = []
            continue
        dn[:] = sorted(d for d in dn if not d.startswith("home"))
        in_run = any(RUN_RE.match(p) for p in parts)
        for name in sorted(fn):
            is_result = in_run and name.endswith(".json") and RUN_RE.match(name)
            if in_run:
                if not (name in KEEP_RUN or is_result):
                    continue
            elif name not in KEEP_TOP:
                continue
            picked.append((os.path.join(dp, name), name, is_result))
    over = path_over(dst, repo, [os.path.relpath(p, src).replace(os.sep, "/") for p, _n, _r in picked] + [MANIFEST], limit)
    if over is None:
        print("P7M_ARCHIVE_PATH_CHECK skipped=outside_repo")
    elif over:
        for n, rel in over:
            print("P7M_ARCHIVE_PATH_OVER %d %s" % (n, rel))
        if not allow_long:
            print("P7M_ARCHIVE: REFUSED path_over=%d max=%d limit=%d" % (len(over), over[0][0], limit))
            return 1
        print("P7M_ARCHIVE_PATH_CHECK warning path_over=%d max=%d limit=%d (--allow-long-paths)" % (len(over), over[0][0], limit))
    manifest = []
    n_red = n_san = total = 0
    for path, name, is_result in picked:
        with open(path, "rb") as f:
            raw = f.read()
        data = raw
        entry = {"path": os.path.relpath(path, src).replace(os.sep, "/")}
        reduced = []
        if is_result and len(raw) > max_kb * 1024:
            try:
                d = json.loads(raw.decode("utf-8"))
            except ValueError:
                d = None
            if isinstance(d, dict) and d.get("format") == "boko.perf_result":
                reduced = reduce_result(d, k)
                d["archive_reduced"] = {"original_sha256": sha(raw), "original_size": len(raw), "kept": ["frame_ms"], "decimated": reduced,
                                        "factor": k, "note": "PERFORMANCE_PLAN 7.3 - reduced copy; verdicts were computed from the original (build/, not committed)"}
                data = json.dumps(d, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
        if name.endswith(TEXT_EXT):
            t = data.decode("utf-8", errors="replace")
            t2 = sanitize(t, subs)
            if t2 != t:
                data = t2.encode("utf-8")
                entry["sanitized"] = True
                n_san += 1
        if reduced or entry.get("sanitized"):
            entry["original_sha256"] = sha(raw)
            entry["original_size"] = len(raw)
        if reduced:
            entry["reduced"] = reduced
            n_red += 1
        out_path = os.path.join(dst, entry["path"])
        os.makedirs(os.path.dirname(out_path), exist_ok=True)
        with open(out_path, "wb") as f:
            f.write(data)
        entry["sha256"] = sha(data)
        entry["size"] = len(data)
        total += len(data)
        manifest.append(entry)
    man = {"format": "boko.p7m_archive", "schema_version": 1, "script": "tools/performance/p7m_archive.py", "max_json_kb": max_kb, "decimate": k,
           "files": manifest}
    with open(os.path.join(dst, MANIFEST), "w", encoding="utf-8") as f:
        json.dump(man, f, ensure_ascii=False, indent=1)
    print("P7M_ARCHIVE: files=%d bytes=%d reduced=%d sanitized=%d" % (len(manifest), total, n_red, n_san))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
