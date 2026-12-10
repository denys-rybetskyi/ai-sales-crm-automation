#!/usr/bin/env python3
"""Offline template checks; no network calls and no runtime execution."""
import json
from pathlib import Path
root = Path(__file__).resolve().parents[1]
files = sorted((root / 'workflows').glob('*.json'))
assert len(files) == 7, 'Expected seven workflows'
total = 0
for f in files:
    d = json.loads(f.read_text())
    names = {n['name'] for n in d['nodes']}
    assert len(names) == len(d['nodes']), f'{f.name}: duplicate node names'
    assert d.get('active') is False and not d.get('pinData'), f'{f.name}: active or pinned data'
    assert not any(k in d for k in ('id','versionId','meta')), f'{f.name}: export metadata'
    assert 'errorWorkflow' not in d.get('settings', {}), f'{f.name}: instance-specific error workflow'
    for n in d['nodes']:
        assert 'credentials' not in n, f'{f.name}: credential binding'
        if n['type'].endswith('.executeWorkflow'):
            assert n['parameters']['workflowId']['value'].startswith('REPLACE_WITH_WORKFLOW_')
    for src, types in d['connections'].items():
        assert src in names
        for outputs in types.values():
            for branch in outputs:
                for target in branch:
                    assert target['node'] in names, f'{f.name}: missing target'
    total += len(names)
    print(f'{f.name}: OK ({len(names)} nodes)')
assert total == 86, 'Unexpected node count'
print(f'PASS: {len(files)} workflow templates, {total} nodes. Runtime not tested.')
