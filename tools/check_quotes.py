"""Every quotation in data/quotes.json must appear verbatim in its downloaded source.

Whitespace is ignored (PDF line breaks); every other character must match.
`--fill` writes the PDF page number into quotes.json. Also checks SHA256SUMS.
Exit code 1 on any failure.
"""
import hashlib
import html
import json
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent


def squash(s):
    return re.sub(r"\s+", "", s)


def pages(path):
    if path.suffix == ".pdf":
        out = subprocess.run(["pdftotext", "-enc", "UTF-8", str(path), "-"], capture_output=True, check=True)
        return [squash(p) for p in out.stdout.decode("utf-8", "replace").split("\f")]
    text = path.read_text(encoding="utf-8", errors="replace")
    text = re.sub(r"(?is)<(script|style)[^>]*>.*?</\1>", " ", text)
    return [squash(html.unescape(re.sub(r"<[^>]+>", "", text)))]


def main():
    bad = []
    for line in (ROOT / "sources/SHA256SUMS").read_text(encoding="utf-8").splitlines():
        digest, name = line.split(maxsplit=1)
        if hashlib.sha256((ROOT / name.lstrip("*")).read_bytes()).hexdigest() != digest:
            bad.append(f"hash mismatch: {name}")
    quotes = json.loads((ROOT / "data/quotes.json").read_text(encoding="utf-8"))
    cache = {}
    for q in quotes:
        path = ROOT / q["file"]
        cache.setdefault(path, pages(path))
        hits = [i + 1 for i, p in enumerate(cache[path]) if squash(q["text"]) in p]
        if not hits:
            bad.append(f"{q['id']}: not found in {q['file']}")
        elif "--fill" in sys.argv:
            q["page"] = hits[0] if path.suffix == ".pdf" else None
        elif path.suffix == ".pdf" and q["page"] not in hits:
            bad.append(f"{q['id']}: stated page {q['page']}, found on {hits}")
    if "--fill" in sys.argv:
        (ROOT / "data/quotes.json").write_text(json.dumps(quotes, indent=1, ensure_ascii=False), encoding="utf-8")
    print("\n".join(bad) or f"{len(quotes)} quotations verified")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
