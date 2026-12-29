from pathlib import Path
from collections import Counter,defaultdict
import json
bank=json.loads((Path(__file__).resolve().parents[1]/'assets/questions.json').read_text())
expected={'genel','tarih','cografya','bilim','sinema','muzik','spor','teknoloji','edebiyat','doga','sanat','turkiye'}
assert len(bank)==600
assert len(set(q['prompt'] for q in bank))==600
assert len(set(q['id'] for q in bank))==600
assert set(q['category'] for q in bank)==expected
assert Counter(q['category'] for q in bank)==dict.fromkeys(expected,50)
facts=defaultdict(set)
for q in bank:
    assert len(q['choices'])==4 and len(set(q['choices']))==4
    assert 0<=q['answer']<4
    assert q['prompt'].strip() and q['explanation'].strip()
    assert q['choices'][q['answer']] in q['explanation'], q
    facts[(q['category'],q['difficulty'])].add(q['factId'])
assert len(facts)==36
assert all(len(s)==10 for s in facts.values())
assert len(set(q['factId'] for q in bank))==360
print('PASS: 600 unique prompts, 12 × 50 questions, 360 distinct fact IDs, 36 category-level groups containing 10 distinct facts each, unique options and valid answer indices.')
