"""Reproduce report-only arithmetic checks without loading YOLO or networking.

Run: python docs/capstone-reports/evidence/check_ai_algorithms.py
This extracts current application methods via AST; it does not replace the
application's model/integration test suite.
"""
import ast
import hashlib
import json
import logging
from pathlib import Path
import time
from types import SimpleNamespace
import unittest

import numpy as np

ROOT = Path(__file__).resolve().parents[3]
SOURCE = ROOT / 'ai-service/src/core/fish_counter.py'
tree = ast.parse(SOURCE.read_text(encoding='utf-8'))
counter_class = next(n for n in tree.body if isinstance(n, ast.ClassDef) and n.name == 'FishCounter')
methods = [n for n in counter_class.body if isinstance(n, ast.FunctionDef) and n.name in ('stop_counting', 'calculate_biomass')]
module = ast.Module(body=methods, type_ignores=[])
ast.fix_missing_locations(module)
namespace = {'np': np, 'logging': logging}
exec(compile(module, str(SOURCE), 'exec'), namespace)


def counter(counts=(), clean=(), raw=()):
    return SimpleNamespace(
        is_counting=True, cap=None, all_counts=list(counts),
        max_detection_count=max(counts, default=0),
        all_biomass=list(clean), all_biomass_raw=list(raw),
        biomass_params={0: {'a': .0005, 'b': 1.5}, 1: {'a': .0005, 'b': 1.5}},
    )


class AlgorithmChecks(unittest.TestCase):
    def test_percentile_uses_positive_counts(self):
        value = counter([0, 10, 10, 20])
        namespace['stop_counting'](value)
        self.assertEqual(value.final_count, 19)

    def test_empty_counts(self):
        value = counter()
        namespace['stop_counting'](value)
        self.assertEqual(value.final_count, 0)

    def test_all_zero_counts(self):
        value = counter([0, 0])
        namespace['stop_counting'](value)
        self.assertEqual(value.final_count, 0)

    def test_clean_biomass_preferred(self):
        value = counter([10], clean=[10, 20], raw=[100, 200])
        namespace['stop_counting'](value)
        self.assertAlmostEqual(value.final_biomass, 19.5)

    def test_raw_biomass_fallback(self):
        value = counter([10], raw=[10, 20])
        namespace['stop_counting'](value)
        self.assertAlmostEqual(value.final_biomass, 19.5)

    def test_biomass_known_and_unknown_class(self):
        value = counter()
        self.assertAlmostEqual(namespace['calculate_biomass'](value, 100, 0), .5)
        self.assertAlmostEqual(namespace['calculate_biomass'](value, 100, 99), .5)


if __name__ == '__main__':
    started = time.perf_counter()
    suite = unittest.defaultTestLoader.loadTestsFromTestCase(AlgorithmChecks)
    names = [test.id() for test in suite]
    result = unittest.TextTestRunner(verbosity=2).run(suite)
    failed = {test.id(): detail for test, detail in result.failures + result.errors}
    evidence = {
        'checked_date_client': '2026-11-11',
        'scope': 'Isolated current arithmetic methods extracted with AST; no YOLO, video, network or callback integration.',
        'source': str(SOURCE.relative_to(ROOT)),
        'source_sha256': hashlib.sha256(SOURCE.read_bytes()).hexdigest(),
        'numpy_version': np.__version__,
        'tests_run': result.testsRun,
        'failures': len(result.failures),
        'errors': len(result.errors),
        'elapsed_seconds': round(time.perf_counter() - started, 6),
        'checks': [{'name': name, 'status': 'failed' if name in failed else 'passed'} for name in names],
    }
    Path(__file__).with_name('ai-algorithm-checks.json').write_text(
        json.dumps(evidence, ensure_ascii=False, indent=2) + '\n', encoding='utf-8',
    )
    raise SystemExit(0 if result.wasSuccessful() else 1)
