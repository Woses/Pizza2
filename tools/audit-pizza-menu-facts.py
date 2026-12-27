#!/usr/bin/env python3
"""Audit extracted restaurant menu facts. Writes no catalog or app files.

Input: JSON files with offers and optional observations (format in catalog/README.md).
Output: validated price candidates, conflicts and exact-name ingredient evidence.
The output still requires editorial approval: the script cannot verify web pages.
"""
import argparse
import collections
from datetime import datetime
import json
from pathlib import Path
import re
import unicodedata
from urllib.parse import urlparse


def folded(value):
    value = unicodedata.normalize('NFKD', value.casefold())
    return ' '.join(re.findall(r'[a-z0-9]+', ''.join(c for c in value if not unicodedata.combining(c))))


def name_key(value):
    value = re.sub(r'^pizza ', '', folded(value), count=1)
    aliases = {'margarita': 'margherita', 'funghi': 'funghi', 'diavolo': 'diavola',
               'quattro formaggio': 'quattro formaggi'}
    return aliases.get(value, value)


def ingredient_key(value):
    value = folded(value)
    aliases = {
        'sugo': 'tomatensauce', 'tomatensosse': 'tomatensauce', 'tomaten sauce': 'tomatensauce',
        'champingnons': 'champignons', 'champignon': 'champignons', 'champignon pilze': 'champignons',
        'zwiebel': 'zwiebeln', 'schwarze oliven': 'oliven', 'sardelle': 'sardellen',
        'frischer basilikum': 'basilikum', 'frische champignons': 'champignons',
        'puten salami': 'putensalami', 'gekochter schinken': 'kochschinken',
        'gouda kase': 'gouda', 'edamer kase': 'edamer', 'mozzarella kase': 'mozzarella'
    }
    return aliases.get(value, value)


def label(row, key):
    val = row.get(key)
    if not isinstance(val, str) or not val.strip() or len(val.strip()) > 120 or any(ord(c) < 32 for c in val):
        raise ValueError(f'Invalid {key}')
    return val.strip()


def facts(row):
    if not isinstance(row, dict):
        raise ValueError('Expected object')
    cleaned = {k: label(row, k) for k in ('operator', 'city', 'variety')}
    source = row.get('source')
    if not isinstance(source, str) or len(source) > 2048:
        raise ValueError('Invalid source')
    url = urlparse(source)
    if url.scheme != 'https' or not url.hostname or '.' not in url.hostname or url.username or url.password:
        raise ValueError('Expected public HTTPS source')
    cleaned['source'] = source
    items = row.get('ingredients') or []
    if not isinstance(items, list) or len(items) > 32 or any(not isinstance(x, str) or not x.strip() or len(x) > 80 or any(ord(c) < 32 for c in x) for x in items):
        raise ValueError('Invalid ingredient list')
    cleaned['ingredients'] = list(dict.fromkeys(x.strip() for x in items))
    return cleaned


def offer(row):
    cleaned = facts(row)
    cleaned.update({k: label(row, k) for k in ('shop', 'branch')})
    cleaned['shape'] = row.get('shape')
    if cleaned['shape'] not in {'round', 'rectangle'}:
        raise ValueError('Invalid shape')
    for key in ('widthCM', 'heightCM'):
        v = row.get(key)
        if type(v) not in (float, int) or not (0 <= v <= 1000):
            raise ValueError(f'Invalid {key}')
        cleaned[key] = v
    if not 0.1 <= cleaned['widthCM'] or (cleaned['shape'] == 'round' and cleaned['heightCM'] != 0) or (cleaned['shape'] == 'rectangle' and cleaned['heightCM'] < 0.1):
        raise ValueError('Missing dimensions')
    price = row.get('priceCents')
    if type(price) is not int or not (1 <= price <= 10_000_000):
        raise ValueError('Invalid cents')
    cleaned['priceCents'] = price
    observed = label(row, 'observedOn')
    if not re.fullmatch(r'\d{4}-\d{2}-\d{2}', observed):
        raise ValueError('Expected observation date YYYY-MM-DD')
    datetime.fromisoformat(observed)
    cleaned['observedOn'] = observed
    expires = row.get('expiresAt')
    if expires is not None:
        if not isinstance(expires, str) or 'T' not in expires:
            raise ValueError('Action expiry requires timestamp and timezone')
        moment = datetime.fromisoformat(expires.replace('Z', '+00:00'))
        if moment.tzinfo is None or moment.date().isoformat() < observed:
            raise ValueError('Invalid expiry timezone or date')
    cleaned['expiresAt'] = expires
    return cleaned


def identity(row):
    sides = (row['widthCM'],) if row['shape'] == 'round' else tuple(sorted((row['widthCM'], row['heightCM'])))
    return (folded(row['city']), folded(row['operator']), folded(row['branch']), name_key(row['variety']), sides, row['expiresAt'] is not None)


def audit(files):
    prices = collections.defaultdict(list)
    groups = collections.defaultdict(dict)
    rejected = []
    for file in files:
        root = json.loads(file.read_text())
        for field in ('offers', 'observations'):
            for i, row in enumerate(root.get(field, []), 1):
                try:
                    clean = offer(row) if field == 'offers' else facts(row)
                    if field == 'offers':
                        prices[identity(clean)].append(clean)
                    signature = tuple(sorted(set(ingredient_key(x) for x in clean['ingredients'])))
                    if signature:
                        groups[(name_key(clean['variety']), signature)].setdefault(folded(clean['operator']), clean)
                except (ValueError, TypeError) as error:
                    rejected.append({'file': file.name, 'field': field, 'row': i, 'error': str(error)})
    accepted = []
    conflicts = []
    for ident, rows in sorted(prices.items()):
        if len({(row['priceCents'], row['expiresAt']) for row in rows}) > 1:
            conflicts.append({'key': ident, 'rows': rows})
        else:
            accepted.append(max(rows, key=lambda row: (len(row['ingredients']), row['observedOn'])))
    evidence = [{'name': key[0], 'signature': key[1], 'count': len(rows), 'sources': list(rows.values())}
                for key, rows in groups.items()]
    evidence.sort(key=lambda row: (-row['count'], row['name'], row['signature']))
    return {'priceCandidates': accepted, 'conflicts': conflicts, 'standardCandidates': [x for x in evidence if x['count'] >= 6],
            'otherEvidence': [x for x in evidence if x['count'] < 6], 'rejected': rejected}


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('inputs', nargs='+', type=Path)
    args = parser.parse_args()
    print(json.dumps(audit(args.inputs), ensure_ascii=False, indent=2))
