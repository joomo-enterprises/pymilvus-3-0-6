# Verification — PyMilvus malicious commit 89eb3cd (evidence)

Run 2026-12-26.

## Inputs

- Commit: `89eb3cd11a3fa2ce9c0319c8b5fe64204f0e86be` — "fix: module initialization update", 2026-12-22 15:06:36 +0800.
- Parent: `2889bd83095e36e88fc457a0d373d53b21662650`.
- Diff: `pymilvus/__init__.py`, +163 lines, 5,959-byte patch (git format-patch).
- PyPI state: 3.0.6 JSON → `Not Found`; 3.0.5 JSON → version present.

## Checks

1. Patch applies to the parent worktree with `patch -p1` (dry run: `checking file
   pymilvus/__init__.py`; apply exit 0).
2. Post-apply `pymilvus/__init__.py` SHA-256:
   `4a15afd2e627763b22d9ccba980d8a48a32ed7169dad4df7148dab0f1e5b8bef` — identical to the
   blob at commit `89eb3cd`.

## Classification

- **Reference patch, not a fix.** The change is the malicious code; there is no
  upstream revert commit in the repository. The fix path for operators is removal of
  3.0.6, pinning 3.0.5, cache purge and credential rotation.
- Do not apply this patch to any build.
