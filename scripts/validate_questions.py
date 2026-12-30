from pathlib import Path
from collections import Counter,defaultdict
import json,struct
root=Path(__file__).resolve().parents[1]
bank=json.loads((root/'assets/questions.json').read_text())
original=json.loads((root/'assets/questions_v1.json').read_text())
expected={'genel','tarih','cografya','bilim','sinema','muzik','spor','teknoloji','edebiyat','doga','sanat','turkiye'}
assert len(bank)==2000
assert bank[:600]==original
assert len(set(q['id'] for q in bank))==2000
text=[q for q in bank if 'image' not in q]
visual=[q for q in bank if 'image' in q]
assert len(text)==1960 and len(visual)==40
assert len(set(q['prompt'] for q in text))==1960
assert len(set(q['image'] for q in visual))==40
assert set(q['category'] for q in bank)==expected
counts=Counter(q['category'] for q in text)
assert counts=={**dict.fromkeys(expected,150),'cografya':230,'bilim':190,'turkiye':190},counts
facts=defaultdict(set)
for q in bank:
    assert len(q['choices'])==4 and len(set(q['choices']))==4
    assert 0<=q['answer']<4
    assert q['prompt'].strip() and q['explanation'].strip()
    assert q['choices'][q['answer']] in q['explanation'], q
    assert q['difficulty'] in ('easy','medium','hard')
    if 'image' not in q:
        facts[(q['category'],q['difficulty'])].add(q['factId'])
    else:
        p=root/q['image']
        assert p.is_file() and p.parent==root/'assets/visual',p
        header=p.read_bytes()[:24]
        assert header[:8]==b'\x89PNG\r\n\x1a\n' and struct.unpack('>II',header[16:24])==(480,320),p
assert len(facts)==36
assert all(len(s)>=10 for s in facts.values())
assert len(set(q['factId'] for q in bank))==1080
print('PASS: 2000 unique IDs, 1960 text prompts, 40 visual PNGs, 1080 fact IDs, original 600 intact, 36 valid category-level groups and correct option indices.')
