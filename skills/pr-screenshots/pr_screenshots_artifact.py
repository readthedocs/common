#!/usr/bin/env python3
"""Build a self-contained HTML page with PR screenshots and (optionally)
publish it as a GitHub pull request artifact.

Screenshots are embedded as base64 data URIs, so the page needs nothing
outside itself (GitHub renders HTML artifacts in a restricted sandbox).

Usage examples
--------------
Single screenshots:
    pr_screenshots_artifact.py -o screenshots.html --title "Flyout v2" \
        --shot "Desktop=./desktop.png" --shot "Mobile=./mobile.png"

Before/after pairs:
    pr_screenshots_artifact.py -o screenshots.html --title "Flyout v2" \
        --pair "Flyout open=./before.png,./after.png"

Publish to a PR (needs gh authenticated with a fine-grained token or
GitHub App token with "Pull requests: write"):
    pr_screenshots_artifact.py ... --publish readthedocs/addons#123 \
        --artifact-name screenshots

Delete an artifact:
    pr_screenshots_artifact.py --publish readthedocs/addons#123 \
        --artifact-name screenshots --delete
"""

from __future__ import annotations

import argparse
import base64
import html
import json
import mimetypes
import subprocess
import sys
from datetime import datetime
from datetime import timezone
from pathlib import Path


N_STRIPS = 50

CSS = """
:root{color-scheme:light dark;--fg:#1f2328;--muted:#59636e;--bg:#fff;--card:#f6f8fa;--border:#d1d9e0;--accent:#0969da}
@media (prefers-color-scheme:dark){:root{--fg:#f0f6fc;--muted:#9198a1;--bg:#0d1117;--card:#151b23;--border:#3d444d;--accent:#4493f8}}
*{box-sizing:border-box}
body{margin:0;padding:24px;font:14px/1.5 -apple-system,BlinkMacSystemFont,"Segoe UI",Helvetica,Arial,sans-serif;color:var(--fg);background:var(--bg)}
header{margin-bottom:24px;border-bottom:1px solid var(--border);padding-bottom:12px}
h1{font-size:20px;margin:0 0 4px}
.meta{color:var(--muted);font-size:12px}
.meta code{font-size:12px}
section{background:var(--card);border:1px solid var(--border);border-radius:8px;padding:16px;margin-bottom:24px}
h2{font-size:16px;margin:0 0 8px}
.note{color:var(--muted);margin:0 0 12px}
.hint{color:var(--muted);font-size:12px;margin:0 0 8px;display:none}
figure{margin:0}
figcaption{font-size:12px;font-weight:600;color:var(--muted);text-transform:uppercase;letter-spacing:.04em;margin-bottom:6px}
img{max-width:100%;height:auto;display:block;border:1px solid var(--border);border-radius:6px;background:#fff}
/* zoom (natural size in place): checkbox + label, no JS */
.zt{position:absolute;opacity:0;pointer-events:none}
.thumb{display:block;cursor:zoom-in}
.zt:checked+.thumb{overflow-x:auto;cursor:zoom-out}
.zt:checked+.thumb img{max-width:none}
/* mode switch: radios + labels, no JS */
.mr{position:absolute;opacity:0;pointer-events:none}
.modes{display:flex;gap:4px;margin-bottom:12px}
.modes label{font-size:12px;padding:3px 10px;border:1px solid var(--border);background:var(--bg);border-radius:6px;cursor:pointer}
.ms:checked~.modes .ls,.md:checked~.modes .ld{background:var(--accent);border-color:var(--accent);color:#fff}
.pair{display:grid;grid-template-columns:minmax(0,1fr) minmax(0,1fr);gap:16px}
.pair figure:has(.zt:checked){grid-column:1/-1}
@media (max-width:800px){.pair{grid-template-columns:1fr}}
.strips,.tag{display:none}
/* slider mode: the "before" figure is laid over the "after" one and clipped */
.md:checked~.hint{display:block}
.md:checked~.pair{display:block;position:relative;width:fit-content;max-width:100%}
.md:checked~.pair figcaption{display:none}
.md:checked~.pair .fb{position:absolute;top:0;left:0;bottom:0;width:50%;overflow:hidden;z-index:1;border-right:2px solid var(--accent)}
.md:checked~.pair .fb .thumb{height:100%}
.md:checked~.pair .fb img{height:100%;width:auto;max-width:none;border-right:0;border-radius:6px 0 0 6px}
.md:checked~.pair .strips{display:flex;position:absolute;inset:0;z-index:2;cursor:ew-resize}
.md:checked~.pair .strips i{flex:1}
.md:checked~.pair .tag{display:block;position:absolute;top:6px;z-index:3;font-size:11px;font-weight:600;background:rgba(0,0,0,.6);color:#fff;padding:1px 6px;border-radius:4px;pointer-events:none}
""" + "".join(
    f".pair:has(.strips i:nth-child({k}):hover) .fb{{width:{(k - 0.5) / N_STRIPS * 100:.2f}%}}"
    for k in range(1, N_STRIPS + 1)
)


def data_uri(path: Path) -> str:
    mime = mimetypes.guess_type(path.name)[0] or "image/png"
    return f"data:{mime};base64,{base64.b64encode(path.read_bytes()).decode()}"


def parse_spec(spec: str, n: int) -> tuple[str, list[Path], str]:
    """'Label=path[,path2][|note]' -> (label, [paths], note)."""
    note = ""
    if "|" in spec:
        spec, note = spec.split("|", 1)
    if "=" not in spec:
        sys.exit(f"Bad spec (expected 'Label=path'): {spec}")
    label, paths = spec.split("=", 1)
    files = [Path(p.strip()) for p in paths.split(",")]
    if len(files) != n:
        sys.exit(f"'{label}' needs {n} image(s), got {len(files)}")
    for f in files:
        if not f.is_file():
            sys.exit(f"Image not found: {f}")
    return label.strip(), files, note.strip()


def slug(i: int) -> str:
    return f"s{i}"


def build(
    title: str, pr: str | None, commit: str | None, shots: list[str], pairs: list[str]
) -> str:
    """Return the page. No JavaScript: GitHub renders HTML artifacts in a
    sandbox that does not run scripts, so everything interactive is CSS."""
    e = html.escape
    sections = []
    items = [("pair", p) for p in pairs] + [("shot", s) for s in shots]
    for i, (kind, spec) in enumerate(items):
        sid = slug(i)

        def zoomable(path: Path, alt: str, zid: str) -> str:
            return (
                f'<input type="checkbox" class="zt" id="{zid}">'
                f'<label class="thumb" for="{zid}"><img src="{data_uri(path)}" alt="{e(alt)}"></label>'
            )

        if kind == "pair":
            label, (before, after), note = parse_spec(spec, 2)
            strips = "<i></i>" * N_STRIPS
            body = f"""
  <input type="radio" class="mr ms" name="m{sid}" id="{sid}-s" checked>
  <input type="radio" class="mr md" name="m{sid}" id="{sid}-d">
  <div class="modes"><label class="ls" for="{sid}-s">Side by side</label><label class="ld" for="{sid}-d">Slider</label></div>
  <p class="hint">Move the pointer over the image: before is left of the line, after is right of it.</p>
  <div class="pair">
    <figure class="fb"><figcaption>Before</figcaption>{zoomable(before, label + " — before", sid + "-zb")}</figure>
    <figure class="fa"><figcaption>After</figcaption>{zoomable(after, label + " — after", sid + "-za")}</figure>
    <div class="strips">{strips}</div>
    <span class="tag" style="left:6px">Before</span><span class="tag" style="right:6px">After</span>
  </div>"""
        else:
            label, (img,), note = parse_spec(spec, 1)
            body = f"\n  <figure>{zoomable(img, label, sid + '-z')}</figure>"
        note_html = f'\n  <p class="note">{e(note)}</p>' if note else ""
        sections.append(f'<section id="{sid}">\n  <h2>{e(label)}</h2>{note_html}{body}\n</section>')

    meta = []
    if pr:
        meta.append(f"PR <code>{e(pr)}</code>")
    if commit:
        meta.append(f"commit <code>{e(commit[:12])}</code>")
    meta.append(datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC"))
    return f"""<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{e(title)}</title><style>{CSS}</style></head>
<body>
<header><h1>{e(title)}</h1><div class="meta">{" · ".join(meta)}</div></header>
{chr(10).join(sections)}
</body></html>
"""


def gh_json(*args: str, input_: str | None = None) -> dict:
    out = subprocess.run(["gh", *args], input=input_, capture_output=True, text=True)
    if out.returncode != 0:
        sys.exit(f"gh {' '.join(args[:3])} failed:\n{out.stderr or out.stdout}")
    return json.loads(out.stdout) if out.stdout.strip() else {}


def main() -> None:
    ap = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    ap.add_argument("-o", "--output", default="screenshots.html")
    ap.add_argument("--title", default="Screenshots")
    ap.add_argument("--shot", action="append", default=[], help="'Label=path[|note]'")
    ap.add_argument("--pair", action="append", default=[], help="'Label=before,after[|note]'")
    ap.add_argument("--publish", metavar="OWNER/REPO#N", help="Upload as a PR artifact")
    ap.add_argument("--artifact-name", default="screenshots")
    ap.add_argument(
        "--delete",
        action="store_true",
        help="Delete --artifact-name from the --publish pull request and exit",
    )
    args = ap.parse_args()
    if args.delete:
        if not args.publish:
            ap.error("--delete needs --publish owner/repo#N")
        repo, _, number = args.publish.partition("#")
        gh_json(
            "api",
            "-X",
            "DELETE",
            "-H",
            "X-GitHub-Api-Version: 2026-03-10",
            f"repos/{repo}/pulls/{number}/artifacts/{args.artifact_name}",
        )
        print(f"Deleted artifact '{args.artifact_name}' from {args.publish}")
        return
    if not args.shot and not args.pair:
        ap.error("add at least one --shot or --pair")

    repo = number = commit = None
    if args.publish:
        repo, _, number = args.publish.partition("#")
        if not number.isdigit():
            ap.error("--publish must look like owner/repo#123")
        commit = gh_json("api", f"repos/{repo}/pulls/{number}")["head"]["sha"]

    page = build(args.title, args.publish, commit, args.shot, args.pair)
    Path(args.output).write_text(page, encoding="utf-8")
    print(f"Wrote {args.output} ({len(page.encode()) / 1024:.0f} KiB)")

    if args.publish:
        payload = json.dumps({"type": "embedded_html", "body": page, "commit_oid": commit})
        res = gh_json(
            "api",
            "-X",
            "PUT",
            "-H",
            "X-GitHub-Api-Version: 2026-03-10",
            f"repos/{repo}/pulls/{number}/artifacts/{args.artifact_name}",
            "--input",
            "-",
            input_=payload,
        )
        print(
            f"Artifact #{res.get('number', res.get('id'))} '{res.get('name')}' published "
            f"on {repo}#{number} (commit {commit[:12]})"
        )
        print(
            f"https://github.com/{repo}/pull/{number}/artifacts/{res.get('number', res.get('id'))}"
        )


if __name__ == "__main__":
    main()
