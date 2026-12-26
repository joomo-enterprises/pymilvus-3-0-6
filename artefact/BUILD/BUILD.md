# Build verification — PyMilvus 3.0.6 revert and wheel

Run 2026-12-26 on WSL, Python 3.12.3, network available for build and runtime dependencies.

## What was done

1. Fetched the 3.0.6 tree at malicious commit `89eb3cd11a3fa2ce9c0319c8b5fe64204f0e86be`.
2. Applied `PATCH/pymilvus-3.0.6-revert-89eb3cd.patch`.
3. Built a wheel with hatchling, installed it into a clean venv with the package's
   runtime dependencies, and imported it from a neutral working directory.
4. Downloaded the public 3.0.5 wheel and compared the same file.

## Results (from `wheel.log`)

```
reverted __init__.py sha256: 57e47dae…  (equals the parent commit 2889bd8)
wheel: pymilvus-3.0.6-py3-none-any.whl (467,683 bytes)
wheel __init__.py sha256: 57e47dae…   (wheel carries the reverted file)
import: OK, version 3.0.6, path .../venv/lib/python3.12/site-packages/pymilvus/__init__.py
malicious URL present: False          (no 131.162.125.176/collect)
3.0.5 wheel __init__.py sha256: da39e8c4…  => NOT identical to the parent
```

## Correction carried into this build

An earlier note said the reverted file was "the content shipped in 3.0.5". That is
wrong and is now stated plainly: the revert restores the exact **parent commit**
(pre-incident master), which is 25 diff lines ahead of 3.0.5 — it adds imports such as
`DQLRequest`, `SearchRequest` and the running-request types. The revert removes the
malicious change; it does not reconstruct the 3.0.5 release.

Operators pin `pymilvus==3.0.5`. This build exists so an affected tree can be isolated
and attested, not as a substitute release.

## Limits

- The wheel is versioned 3.0.6 because the tarball has no `.git`; the version string is
  forced for the build and says nothing about release provenance.
- Import proves the module loads; no Milvus server connection or query was exercised.
- `build-reverted.sh` keeps the lighter byte-identity + py_compile path; `build-wheel.sh`
  is the full chain.

Raw output: `wheel.log`; the earlier byte-level transcript is `BUILD.log`.

## Audit fixtures

`AUDIT/scan-pymilvus.sh`, transcript in `AUDIT.log`: a requirements set pinned to
`pymilvus==3.0.6` → exit 1; a clean set pinned to `3.0.5` → `no affected pins in 1
manifest(s)`, exit 0.
