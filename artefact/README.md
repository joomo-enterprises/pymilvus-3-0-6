# PyMilvus — artefact set (3.0.6 supply-chain compromise)

This is a **reference and repair** set, not a vendor patch: the fix was removal of the
malicious release. PyPI 3.0.6 now returns 404; 3.0.5 is the latest safe version. The
bundle also carries a revert of the malicious commit and a wheel built from the reverted
tree, both verified byte-for-byte against the parent commit.

## Contents

| Path | What it is |
|---|---|
| `REFERENCE/pymilvus-3.0.6-malicious-commit-89eb3cd.patch` | The malicious commit `89eb3cd` (+163 lines in `pymilvus/__init__.py`), kept as evidence of exactly what was added. **Do not apply.** |
| `REFERENCE/VERIFY.md` | Parent commit, apply check, byte comparison, PyPI state at retrieval. |
| `PATCH/pymilvus-3.0.6-revert-89eb3cd.patch` | Revert of the malicious commit: turns a 3.0.6 tree into the parent content. Repair aid, not a vendor release. |
| `BUILD/build-reverted.sh` | Fetches 3.0.6, applies the revert, checks byte-identity and compiles the module. |
| `BUILD/build-wheel.sh` | Full chain: revert, wheel build, install with dependencies, import test, 3.0.5 comparison. |
| `BUILD/BUILD.md` / `BUILD.log` | Byte-level and wheel evidence, including the 3.0.5 correction. |
| `BUILD/wheel.log` | Output of the wheel build, install and import run. |
| `AUDIT/scan-pymilvus.sh` | Manifest and installed-metadata scan for 3.0.6 / 3.1.0rc122, plus optional pip-cache check. |

## Use

1. Run `bash AUDIT/scan-pymilvus.sh <project-or-venv paths…>`. It flags requirements,
   lockfiles and `*.dist-info` entries for the affected versions.
2. Pin to 3.0.5, rebuild environments from clean caches, and rotate credentials that
   were reachable from a process that imported the package.
3. The patch is labelled reference only: applying it would install the malware source.

## Provenance and limits

- Commit: `89eb3cd11a3fa2ce9c0319c8b5fe64204f0e86be`, parent `2889bd83095e36e88fc457a0d373d53b21662650`, 2026-12-22.
- PyPI: `https://pypi.org/pypi/pymilvus/3.0.6/json` → 404; 3.0.5 present (retrieved 2026-12-26).
- The stealer's collection routine crashed before exfiltration per SafeDep; this set
  makes no claim that no data left any environment.
