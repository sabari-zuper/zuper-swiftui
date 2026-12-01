#!/usr/bin/env python3
"""Builds one evidence sheet per component: rows = light / dark / accessibility, columns = .zuper
(identical to 3.0.13, proved by the snapshot test) | .native. Rendered to PNG with headless Chrome.

    scripts/compare-sheet.py Collapse Text …   (default: every component)
Output: /tmp/zsw-evidence/<Component>-iOS<26|17>.png
"""
import pathlib, re, subprocess, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SNAP = ROOT / "Tests/SnapshotTests/__Snapshots__"
OUT = pathlib.Path("/tmp/zsw-evidence"); OUT.mkdir(exist_ok=True)
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
MODES = ["light", "dark", "accessibility"]


def height(path):  # point height of a 3x snapshot
    out = subprocess.run(["sips", "-g", "pixelHeight", str(path)], capture_output=True, text=True).stdout
    return int(re.search(r"pixelHeight: (\d+)", out).group(1)) // 3


names = sys.argv[1:] or sorted({p.name.split(".")[0][5:] for p in (SNAP / "iOS26/zuper").glob("*.png")})
for name in names:
    for os in ("iOS26", "iOS17"):
        width = 402 if os == "iOS26" else 375
        rows, total = [], 60
        for mode in MODES:
            imgs = [SNAP / os / v / f"test_{name}.{mode}.png" for v in ("zuper", "native")]
            total += max(height(i) for i in imgs) + 2
            cells = "".join(f'<td><img src="file://{i}"></td>' for i in imgs)
            rows.append(f"<tr><th>{mode}</th>{cells}</tr>")
        html = f"""<html><head><style>
body{{margin:0;font:600 13px -apple-system,system-ui;background:#fff}}
table{{border-collapse:collapse}} td{{vertical-align:top;border:1px solid #ccc;padding:0}}
th{{background:#f2f2f7;padding:4px 6px;font-size:12px}} tbody th{{writing-mode:vertical-rl;transform:rotate(180deg)}}
img{{width:{width}px;display:block}}</style></head><body>
<table><thead><tr><th>{name}<br>{os}</th><th>before · .zuper (= 3.0.13)</th><th>after · .native</th></tr></thead>
<tbody>{''.join(rows)}</tbody></table></body></html>"""
        page = OUT / f"{name}-{os}.html"
        page.write_text(html)
        png = OUT / f"{name}-{os}.png"
        subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars",
                        "--allow-file-access-from-files", "--force-device-scale-factor=1",
                        f"--window-size={width * 2 + 160},{total}", f"--screenshot={png}", f"file://{page}"],
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        print(png)
