"""Fails if a rebuilt executable imports what the released one does not.

The shell links against whichever Windows SDK the machine has. An older phone
refuses a program that asks for a DLL or function it lacks, so a build with
another SDK is compared with the released executable, which is known to start.

Usage: check-imports.py <released exe> <rebuilt exe>
"""
import importlib.util
import os
import re
import sys

spec = importlib.util.spec_from_file_location(
    'shims', os.path.join(os.path.dirname(os.path.abspath(__file__)),
                          'gen-apiset-shims.py'))
shims = importlib.util.module_from_spec(spec)
spec.loader.exec_module(shims)


def functions(path):
    # The loader takes l1-2-0 for l1-2-1: the last number is not compared.
    return {(re.sub(r'(-l\d+-\d+)-\d+\.dll$', r'\1', dll), name)
            for dll, names in shims.imports(path).items() for name in names}


released, rebuilt = (functions(p) for p in sys.argv[1:3])
new = sorted(rebuilt - released)
for dll, name in new:
    print(f'new import: {dll} {name}')
print(f'{len(rebuilt)} imports, {len(new)} not in the released executable')
sys.exit(1 if new or not rebuilt else 0)
