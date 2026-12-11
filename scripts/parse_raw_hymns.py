"""Parse an untagged hymnbook text file into the app's JSON format.

Use this for books typed as plain text (like "lee den.txt", Bomu) instead of
the [Title]/[Verse]/[Refrain] format that parse_hymns.py expects:

  * An optional table of contents at the top is skipped.
  * A hymn starts on a line "N. TITLE" (also "N .TITLE", "N TITLE"), where N
    is the next hymn number and TITLE is in capitals. Text in brackets, like
    "(C.L. 230)" or "(air bobo)", may be lower case.
  * Stanzas are separated by blank lines.
  * A capitalised line inside a hymn starts a new titled part of that hymn.
  * A hymn titled "( Suite )" continues the previous one and gets its title.
  * Refrains are not marked in the source. A stanza is tagged as a refrain
    only when it is the 2nd stanza, the hymn has 4+ stanzas, every other
    stanza has the same number of lines and this one doesn't. Everything else
    is a verse; fix refrains by hand in the JSON if needed.

Usage: python3 scripts/parse_raw_hymns.py "assets/json_books/lee den.txt"
"""
import json
import os
import re
import sys

TITLE_RE = re.compile(r'^\s*(\d+)\s*\.?\s*(.+?)\s*$')
PAREN_RE = re.compile(r'\([^)]*\)?')
VERSE_NUM_RE = re.compile(r'^\d+\s*[\.\)]\s*')


def is_caps(text):
    """True if text has letters and none of them (outside brackets) is lower case."""
    bare = PAREN_RE.sub('', text)
    # ɲ and ŋ are often typed lower case inside capitalised titles.
    letters = [c for c in bare if c.isalpha() and c not in 'ɲŋ']
    return not any(c.islower() for c in letters) and (letters or '(' in text)


def title_match(line, expected):
    m = TITLE_RE.match(line)
    if not m or int(m.group(1)) != expected:
        return None
    rest = m.group(2).lstrip('. ').strip()
    if not is_caps(rest):
        return None
    return rest


def clean_title(t):
    t = re.sub(r'\s+', ' ', t).strip()
    t = re.sub(r'\(\s*', '(', t)
    t = re.sub(r'\s*\)', ')', t)
    return t


def split_stanzas(lines):
    stanzas, cur = [], []
    for line in lines:
        if line.strip():
            cur.append(VERSE_NUM_RE.sub('', line.strip()) if not cur else line.strip())
        elif cur:
            stanzas.append(cur)
            cur = []
    if cur:
        stanzas.append(cur)
    return stanzas


def body_start(lines):
    """Index of the first hymn in the body, skipping a table of contents."""
    first = [i for i, l in enumerate(lines) if title_match(l, 1)]
    return first[1] if len(first) > 1 else first[0]


def parse(path):
    with open(path, encoding='utf-8') as f:
        lines = [l.rstrip('\n').replace('\t', ' ') for l in f]

    start = body_start(lines)
    hymns, cur, expected = [], None, 1
    for line in lines[start:]:
        t = title_match(line, expected)
        if t is not None:
            cur = {'number': expected, 'title': clean_title(t), 'lines': []}
            hymns.append(cur)
            expected += 1
        else:
            cur['lines'].append(line)

    out = []
    for i, h in enumerate(hymns):
        title = h['title']
        if re.fullmatch(r'\(\s*suite\s*\)', title, re.I) and i > 0:
            title = f"{out[-1]['content'][0]['titre']} (Suite)"

        # Split the body into parts at capitalised heading lines.
        parts, buf, heading = [], [], None
        for line in h['lines']:
            s = line.strip()
            if s and len(s) > 3 and is_caps(s) and not s.startswith('('):
                parts.append((heading, buf))
                buf, heading = [], clean_title(s)
            else:
                buf.append(line)
        parts.append((heading, buf))

        content = [{'titre': title}]
        for heading, body in parts:
            stanzas = split_stanzas(body)
            if heading:
                content.append({'titre': heading})
            refrain_idx = None
            if len(stanzas) >= 4:
                others = {len(s) for j, s in enumerate(stanzas) if j != 1}
                if len(others) == 1 and len(stanzas[1]) not in others:
                    refrain_idx = 1
            for j, s in enumerate(stanzas):
                key = 'refrain' if j == refrain_idx else 'couple'
                content.append({key: '\n'.join(s)})
        out.append({'hymn_number': h['number'], 'content': content})
    return out


def main():
    src = sys.argv[1] if len(sys.argv) > 1 else 'assets/json_books/lee den.txt'
    hymns = parse(src)
    out_path = os.path.join(os.path.dirname(src),
                            os.path.basename(src).lower().replace(' ', '_').replace('.txt', '.json'))
    with open(out_path, 'w', encoding='utf-8') as f:
        json.dump(hymns, f, ensure_ascii=False, indent=2)
    refrains = sum(1 for h in hymns if any('refrain' in c for c in h['content']))
    print(f'Saved {len(hymns)} hymns ({refrains} with a refrain) to {out_path}')


if __name__ == '__main__':
    main()
