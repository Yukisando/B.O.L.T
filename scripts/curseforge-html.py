"""Build BOLT's CurseForge description (.github/curseforge.html) from README.md.

CurseForge's description editor imports HTML, not Markdown. Screenshots point at the raw
GitHub copies, since CurseForge can't read the repo's relative paths.

Run from the repo root after changing the README:
    uv run --with markdown python scripts/curseforge-html.py
Then paste .github/curseforge.html into the description editor's HTML source view.
"""

import re
from pathlib import Path

import markdown

ROOT = Path(__file__).resolve().parent.parent
RAW = "https://raw.githubusercontent.com/Yukisando/B.O.L.T/main/"

text = (ROOT / "README.md").read_text(encoding="utf-8")
# HTML comments in the README are notes for screenshots still to take.
text = re.sub(r"<!--.*?-->\n?", "", text, flags=re.S)

html = markdown.markdown(text, extensions=["tables", "sane_lists"], output_format="html")
html = re.sub(r'(src|href)="(\.github/[^"]+)"', lambda m: f'{m.group(1)}="{RAW}{m.group(2)}"', html)

out = ROOT / ".github" / "curseforge.html"
out.write_text(html + "\n", encoding="utf-8", newline="\n")
print(f"Wrote {out.relative_to(ROOT)} ({len(html)} characters)")
