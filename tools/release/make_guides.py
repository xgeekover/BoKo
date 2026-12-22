#!/usr/bin/env python3
"""설치 안내를 부모에게 보내는 PDF로 만들기(ADR-0027 결정 5 — Queen D-179, 검토 R-β 1번).

docs/release/INSTALL_{ko,en}.md가 정본이다. 마크다운 파일은 부모의 컴퓨터에서 글자표와 그림이 깨져 보이므로, 그림을 품은 PDF로 바꿔 패키지와 함께 보낸다.
빼는 것: "만드는 사람에게" 절 · 빈 그림 자리 줄 · 확인 표시의 번호(M-4 등 — "확인 못 함"은 남긴다). 다른 언어 안내의 링크는 PDF 이름으로 바꾼다.
아는 꼴만 바꾼다: 모르는 마크다운이 남으면 FAIL(글자가 깨진 채 나가지 않게). 인쇄는 이 컴퓨터에 있는 크롬 계열 브라우저가 한다(인터넷을 쓰지 않음).

사용: python3 -I tools/release/make_guides.py --out <폴더> [--browser <실행 파일>] [--html-only] [--repo <저장소 — 시험용>]
마지막 줄: `RELEASE_GUIDES RESULT: PASS|FAIL version=<판> files=<n> pictures=<n> reasons=<…|->`. 종료 0 · 1 · 2.
"""
import base64
import glob
import html
import os
import re
import subprocess
import sys
import tempfile

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
LANGS = {"ko": "만드는 사람에게", "en": "For the makers"}
BROWSERS = ("/Applications/Google Chrome.app/Contents/MacOS/Google Chrome", "/Applications/Chromium.app/Contents/MacOS/Chromium",
            "~/Library/Caches/ms-playwright/chromium_headless_shell-*/*/chrome-headless-shell",
            "~/Library/Caches/ms-playwright/chromium-*/*/*.app/Contents/MacOS/*", "/usr/bin/google-chrome", "/usr/bin/chromium")
CSS = """
@font-face { font-family: G; src: url("%s"); font-weight: 400 } @font-face { font-family: G; src: url("%s"); font-weight: 700 }
@page { size: A4; margin: 17mm 16mm 18mm; @bottom-center { content: counter(page) " / " counter(pages); font: 9pt G; color: #667 } }
body { font: 11pt/1.6 G, sans-serif; color: #1E2A3B; margin: 0; word-break: keep-all; overflow-wrap: break-word }
h1 { font-size: 22pt; margin: 0 0 4mm } h2 { font-size: 15.5pt; margin: 9mm 0 2.5mm; border-bottom: 2px solid #3DDC84; padding-bottom: 1mm }
h3 { font-size: 12.5pt; margin: 6mm 0 2mm } h1, h2, h3 { break-after: avoid } p { margin: 2mm 0 } li { margin: 1.4mm 0 } li, tr, img, blockquote { break-inside: avoid }
ol, ul { margin: 2mm 0; padding-left: 7mm } table { border-collapse: collapse; margin: 3mm 0; width: 100%% } th, td { border: 1px solid #C9D3E0; padding: 1.6mm 2.4mm; text-align: left; vertical-align: top }
th { background: #EAF6FF } td code { white-space: nowrap } thead { display: table-header-group } tbody tr:first-child { break-before: avoid } code { font: 10pt Menlo, Consolas, monospace; background: #F1F4F8; padding: 0 1mm; word-break: break-all } blockquote { margin: 3mm 0; padding: 1.5mm 4mm; background: #FFF6E3; border-left: 3px solid #FFC93C }
img { display: block; max-width: 118mm; margin: 2.5mm 0; border: 1px solid #C9D3E0; border-radius: 2mm } hr { border: 0; border-top: 1px solid #C9D3E0; margin: 8mm 0 4mm }
"""


class Stop(Exception):
    pass


def inline(text):
    """굵게 · 코드 · 글만. 링크는 앞에서 풀었다."""
    out = []
    for i, part in enumerate(re.split(r"`([^`]+)`", text)):
        if i % 2:
            out.append("<code>%s</code>" % html.escape(part))
        else:
            part = re.sub(r"\*\*(.+?)\*\*", r"<b>\1</b>", html.escape(part, quote=False))
            if re.search(r"\*\*|`|\]\(", part):
                raise Stop("unknown_inline:" + part[:60])
            out.append(part)
    return "".join(out)


def cells(line):
    return [c.strip() for c in line.strip().strip("|").split("|")]


class Page:
    def __init__(self, folder):
        self.folder, self.pictures = folder, 0

    def picture(self, alt, name):
        path = os.path.normpath(os.path.join(self.folder, name))
        if not path.startswith(self.folder + os.sep) or not os.path.isfile(path):
            raise Stop("picture_missing:" + name)
        self.pictures += 1
        data = base64.b64encode(open(path, "rb").read()).decode("ascii")
        return '<img alt="%s" src="data:image/png;base64,%s">' % (html.escape(alt), data)

    def blocks(self, lines):
        """들여쓰기로 묶음을 나누어 차례로 바꾼다. 목록 칸 안의 묶음은 들여쓰기를 걷고 다시 부른다."""
        out, i = [], 0
        while i < len(lines):
            line = lines[i]
            mark = re.match(r"(\d+\.|-) (.*)", line)
            if not line.strip():
                i += 1
            elif line.startswith("#"):
                level = len(line) - len(line.lstrip("#"))
                if level > 3:
                    raise Stop("unknown_heading:" + line[:40])
                out.append("<h%d>%s</h%d>" % (level, inline(line[level:].strip()), level))
                i += 1
            elif line.strip() == "---":
                out.append("<hr>")
                i += 1
            elif line.startswith("|"):
                rows = []
                while i < len(lines) and lines[i].startswith("|"):
                    rows.append(cells(lines[i]))
                    i += 1
                if len(rows) < 3 or any(len(r) != len(rows[0]) for r in rows) or not all(re.fullmatch(r":?-+:?", c) for c in rows[1]):
                    raise Stop("bad_table:" + " ".join(rows[0])[:40])
                out.append("<table><thead><tr>%s</tr></thead><tbody>%s</tbody></table>" % ("".join("<th>%s</th>" % inline(c) for c in rows[0]),
                                                            "".join("<tr>%s</tr>" % "".join("<td>%s</td>" % inline(c) for c in r) for r in rows[2:])))
            elif line.startswith(">"):
                quote = []
                while i < len(lines) and lines[i].startswith(">"):
                    quote.append(lines[i][1:].strip())
                    i += 1
                out.append("<blockquote>%s</blockquote>" % self.blocks(quote))
            elif mark:
                tag, items, width = ("ul" if mark.group(1) == "-" else "ol"), [], len(mark.group(1)) + 1
                first = mark.group(1)
                while i < len(lines):
                    m = re.match(r"(\d+\.|-) (.*)", lines[i])
                    if m and (m.group(1) == "-") == (tag == "ul"):
                        items.append([m.group(2)])
                    elif not lines[i].strip() or lines[i].startswith(" " * width):
                        items[-1].append(lines[i][width:] if lines[i].strip() else "")
                    else:
                        break
                    i += 1
                start = "" if tag == "ul" or first == "1." else ' start="%s"' % first[:-1]
                out.append("<%s%s>%s</%s>" % (tag, start, "".join("<li>%s</li>" % self.blocks(it) for it in items), tag))
            elif line.startswith("!["):
                m = re.fullmatch(r"!\[([^\]]*)\]\(([^)]+)\)", line.strip())
                if not m:
                    raise Stop("bad_picture:" + line[:60])
                out.append(self.picture(m.group(1), m.group(2)))
                i += 1
            elif line.startswith(" "):
                raise Stop("unknown_indent:" + line.strip()[:60])
            else:
                text = []
                while i < len(lines) and lines[i].strip() and not re.match(r"(#|>|\||!\[|- |\d+\. |---$)", lines[i]):
                    text.append(inline(lines[i].strip()))
                    i += 1
                out.append("<p>%s</p>" % "<br>".join(text))
        return "".join(out)


def for_parents(text, lang, version):
    """보호자에게 필요 없는 것을 뺀 글."""
    cut = re.search(r"^## %s.*$" % re.escape(LANGS[lang]), text, re.M)
    if not cut:
        raise Stop("makers_part_missing:" + lang)
    text = text[:cut.start()]
    text = re.sub(r"^ *> (그림 자리|Picture goes here).*\n", "", text, flags=re.M)
    text = re.sub(r"(확인 못 함|not checked) [A-Z]-\w+", r"\1", text)
    text = re.sub(r"\[INSTALL_(ko|en)\.md\]\(INSTALL_\1\.md\)", r"BoKo-%s-INSTALL_\1.pdf" % version, text)
    names = set(re.findall(r"BoKo-(\d+\.\d+\.\d+)", text))
    if names != {version}:
        raise Stop("version_in_guide:" + ",".join(sorted(names)))
    if re.search(r"\b[MWL]-[\d가-힣a-z]\b|TODO", text):
        raise Stop("maker_mark_left")
    return text


def pictures_in_pdf(data):
    """PDF에 정말 든 그림 수 — 비침 가면(다른 그림의 /SMask가 가리키는 것)은 빼고 센다."""
    masks = set(re.findall(rb"/SMask (\d+) 0 R", data))
    return sum(1 for m in re.finditer(rb"(?m)^(\d+) 0 obj\s*<<([^>]*?/Subtype\s*/Image\b[^>]*)>>", data, re.S) if m.group(1) not in masks)


def find_browser(asked):
    for pattern in ([asked] if asked else BROWSERS):
        found = sorted(p for p in glob.glob(os.path.expanduser(pattern)) if os.access(p, os.X_OK))
        if found:
            return found[-1]
    raise Stop("no_browser")


def main(argv):
    opts = {"--out": "", "--browser": "", "--repo": REPO}
    html_only = "--html-only" in argv
    argv = [a for a in argv if a != "--html-only"]
    if len(argv) % 2 or any(k not in opts for k in argv[::2]):
        print(__doc__)
        return 2
    opts.update(zip(argv[::2], argv[1::2]))
    if not opts["--out"]:
        print(__doc__)
        return 2
    repo = os.path.abspath(opts["--repo"])
    version, made, pictures, reasons = "-", 0, 0, []
    try:
        version = re.search(r'CORE_VERSION[^"\n]*"([\d.]+)"', open(os.path.join(repo, "core/domain/common/core_info.gd"), encoding="utf-8").read()).group(1)
        folder = os.path.join(repo, "docs", "release")
        fonts = tuple("file://" + os.path.join(repo, "assets/fonts", f) for f in ("Pretendard-Regular.otf", "Pretendard-Bold.otf"))
        os.makedirs(opts["--out"], exist_ok=True)
        browser = "" if html_only else find_browser(opts["--browser"])
        with tempfile.TemporaryDirectory() as work:
            for lang in LANGS:
                page = Page(folder)
                text = for_parents(open(os.path.join(folder, "INSTALL_%s.md" % lang), encoding="utf-8").read(), lang, version)
                body = page.blocks(text.split("\n"))
                name = "BoKo-%s-INSTALL_%s" % (version, lang)
                doc = '<!DOCTYPE html><html lang="%s"><head><meta charset="utf-8"><title>%s</title><style>%s</style></head><body>%s</body></html>' % (
                    lang, name, CSS % fonts, body)
                source = os.path.join(opts["--out"] if html_only else work, name + ".html")
                open(source, "w", encoding="utf-8").write(doc)
                pictures += page.pictures
                if not html_only:
                    target = os.path.join(os.path.abspath(opts["--out"]), name + ".pdf")
                    if os.path.exists(target):
                        os.remove(target)
                    ran = subprocess.run([browser, "--headless", "--disable-gpu", "--no-first-run", "--user-data-dir=" + os.path.join(work, "profile"),
                                    "--host-resolver-rules=MAP * ~NOTFOUND", "--no-pdf-header-footer", "--print-to-pdf=" + target, "file://" + source],
                                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=120, check=False)
                    data = open(target, "rb").read() if os.path.isfile(target) else b""
                    if not data.startswith(b"%PDF-") or len(data) < 20000:
                        raise Stop("pdf_not_made:" + lang)
                    if ran.returncode != 0:                    # 끝까지 쓰지 못한 PDF를 내보내지 않는다(BUG-0141)
                        raise Stop("browser_exit:%s:%d" % (lang, ran.returncode))
                    if pictures_in_pdf(data) < page.pictures:
                        raise Stop("pictures_in_pdf:%s:%d/%d" % (lang, pictures_in_pdf(data), page.pictures))
                    if re.search(rb"/Users/|/Volumes/|/private/|file://", data):
                        raise Stop("path_in_pdf:" + lang)
                made += 1
    except (Stop, OSError, AttributeError, subprocess.TimeoutExpired) as e:
        reasons.append(str(e).replace(repo, "<repo>").replace(" ", "_")[:160])
    ok = not reasons and made == len(LANGS)
    print("RELEASE_GUIDES RESULT: %s version=%s files=%d pictures=%d reasons=%s" % ("PASS" if ok else "FAIL", version, made, pictures, ",".join(reasons) or "-"))
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
