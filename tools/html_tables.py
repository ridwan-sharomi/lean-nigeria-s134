"""Print every wikitable-like HTML table in a file as tab-separated rows."""
import sys
from html.parser import HTMLParser


class Tables(HTMLParser):
    def __init__(self):
        super().__init__()
        self.tables, self.stack, self.cell, self.skip = [], [], None, 0

    def handle_starttag(self, tag, attrs):
        if tag == "table":
            self.stack.append([])
        elif tag == "tr" and self.stack:
            self.stack[-1].append([])
        elif tag in ("td", "th") and self.stack and self.stack[-1]:
            self.cell = []
        elif tag in ("style", "sup", "script"):
            self.skip += 1

    def handle_endtag(self, tag):
        if tag == "table" and self.stack:
            self.tables.append(self.stack.pop())
        elif tag in ("td", "th") and self.cell is not None:
            self.stack[-1][-1].append(" ".join("".join(self.cell).split()))
            self.cell = None
        elif tag in ("style", "sup", "script"):
            self.skip -= 1

    def handle_data(self, data):
        if self.cell is not None and not self.skip:
            self.cell.append(data)


def tables(path):
    p = Tables()
    p.feed(open(path, encoding="utf-8", errors="replace").read())
    return p.tables


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    for i, t in enumerate(tables(sys.argv[1])):
        head = " | ".join(c for r in t[:2] for c in r)[:250]
        if len(sys.argv) > 2:
            if i == int(sys.argv[2]):
                print("\n".join("\t".join(r) for r in t))
        else:
            print(i, len(t), head)
