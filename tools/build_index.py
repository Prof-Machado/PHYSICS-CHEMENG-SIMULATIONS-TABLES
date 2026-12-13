"""Regenerates the post index in README.md from the folders in posts/.

Usage: python tools/build_index.py [repo_root]
Each post folder needs a README.md whose first line is "# Title".
"""
import re
import sys
from pathlib import Path

root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent
TOOL = {".py": "Python", ".m": "MATLAB", ".wl": "Wolfram Language", ".xlsx": "Excel", ".html": "HTML/CSS/JS"}

rows = ["| Date | Post | Tool | Preview |", "|---|---|---|---|"]
for post in sorted((root / "posts").iterdir(), reverse=True):
    if not (post / "README.md").exists():
        continue
    title = (post / "README.md").read_text(encoding="utf-8").splitlines()[0].lstrip("# ").strip()
    tool = next((TOOL[f.suffix] for ext in TOOL for f in post.iterdir() if f.suffix == ext), "")
    thumb = next(f for f in ("animacao.gif", "grafico.png", "codigo.png") if (post / f).exists())
    link = f"posts/{post.name}"
    rows.append(f"| {post.name[:10]} | [{title}]({link}/) | {tool} | "
                f'<a href="{link}/"><img src="{link}/{thumb}" width="180" alt="{title}"></a> |')

readme = root / "README.md"
text = readme.read_text(encoding="utf-8")
block = "<!-- INDEX:START -->\n" + "\n".join(rows) + "\n<!-- INDEX:END -->"
new, n = re.subn(r"<!-- INDEX:START -->.*?<!-- INDEX:END -->", lambda _: block, text, flags=re.S)
assert n == 1, "README.md needs exactly one INDEX:START/END block"
readme.write_text(new, encoding="utf-8")
print(f"{readme}: {len(rows) - 2} posts")
