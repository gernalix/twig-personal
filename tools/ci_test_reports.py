#!/usr/bin/env python3
"""Check that each selected Gradle suite ran and summarize synthetic test failures."""
from pathlib import Path
import sys
import xml.etree.ElementTree as ET


def main(suites):
    ok = bool(suites)
    for suite in suites:
        module, _, task = suite.partition(':')
        root = Path(module, 'build/test-results', task)
        reports = root.glob('TEST-*.xml')
        passed = failed = skipped = 0
        printed = set()
        for report in reports:
            for case in ET.parse(report).iter('testcase'):
                problem = case.find('failure')
                if problem is None:
                    problem = case.find('error')
                if problem is not None:
                    failed += 1
                    name = case.get('classname')
                    if name not in printed:
                        # Keep a bounded diagnosis in the run without attaching the reports.
                        print(f"{name}: {problem.get('type')}")
                        for line in (problem.text or '').splitlines()[:12]:
                            print('  | ' + line[:320])
                        printed.add(name)
                elif case.find('skipped') is not None:
                    skipped += 1
                else:
                    passed += 1
        print(f'{suite}: {passed} passed, {failed} failed, {skipped} skipped')
        ok = ok and passed > 0 and failed == 0
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
