"""Refresh the pending list after editing the placement checklist and comparison blocks."""
import json
import re
import sys
from pathlib import Path

guide = Path(__file__).resolve().parents[1] / 'docs/guide'
gallery = guide / 'illustration-gallery.md'
pages = {p['file']: p for p in json.loads((guide / 'pages.json').read_text())['pages']}
review = (guide / 'illustration-review.md').read_text().split('## Placement checklist\n')[1]
intro = gallery.read_text().split('## Pending illustrations\n')[0]
pending = {}
compared = []
for line in review.splitlines():
    chapter = re.fullmatch(r'\[.+?\]\(([\w-]+\.md)\)', line)
    if chapter:
        file = chapter[1]
        pending.setdefault(file, [])
    item = re.fullmatch(r'- \[([ x])\] (.+)', line)
    if item:
        if item[1] == 'x':
            compared.append(file + ' ' + item[2].split(' — ')[0])
        else:
            pending[file].append(item[2])

# Require a named comparison for each verified placement, including repeated uses.
if sorted(compared) != sorted(re.findall(r'<!-- Compared: (.+?) -->', intro)):
    sys.exit('Match the verified checklist entries with comparison blocks first.')

count = sum(map(len, pending.values()))
blocks = ['## Pending illustrations',
          f'{count} placements still need review. Shared illustrations appear under each chapter that uses them.']
for file, items in pending.items():
    if items:
        page = pages[file]
        label = page['title'] + (' (hidden)' if page.get('hidden') else '')
        blocks.extend([f'<details class="review-list"><summary>{label} · {len(items)}</summary>',
                       f'[Open {page["title"]}]({file})',
                       '\n'.join('- ' + item for item in items), '</details>'])

result = intro + '\n\n'.join(blocks) + '\n'
if '--check' in sys.argv:
    if result != gallery.read_text():
        sys.exit('Run python3 tools/review_gallery.py to refresh pending placements.')
else:
    gallery.write_text(result)
print(f'{len(compared)} compared, {count} pending')
