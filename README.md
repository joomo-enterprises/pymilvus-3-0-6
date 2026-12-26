# PyMilvus — 3.0.6 credential stealer via the release pipeline (Dec 2026)

**Three-part watch story: a commit from the project's automation account put a credential stealer into PyMilvus 3.0.6, published through PyPI Trusted Publishing and removed about thirty-two minutes later. The malware's own bug prevented exfiltration; the pipeline trust question remains.**

| Part | Title | Slug | Hero |
|---|---|---|---|
| 1 | The Pipeline Was the Door | `pymilvus-part-01-the-pipeline-was-the-door` | `part1-hero.jpg` |
| 2 | When import Is the Payload | `pymilvus-part-02-when-import-is-the-payload` | `part2-hero.jpg` |
| 3 | Pin, Rebuild, Rotate | `pymilvus-part-03-pin-rebuild-rotate` | `part3-hero.jpg` |

Arc: what shipped and how it was published → the import-time stealer, Trusted Publishing and the Open Interpreter parallel → inventory, pinning, rotation and the corpus bridge.

## Companion corpus

- Data-messaging lane: Redis series (`redis-part-01…10`, supply-chain release), Postfix (`postfix-part-01…10`, upstream one-line fix).
- Book: *Staying Online with Artificial Intelligence* — the identity/trust argument.
- Related watch stories: `adoptium/` (CI secrets), `anacron/` (commit-level trust).

## Facts and figures used

- PyMilvus 3.0.6 live on PyPI about 32 minutes on 22 December 2026; 3.0.5 is the last pre-incident release, 3.0.7 current; 3.1.0rc122 still listed on TestPyPI.
- Commit `89eb3cd11a3fa2ce9c0319c8b5fe64204f0e86be` by `sre-ci-robot` to `pymilvus/__init__.py`, +163 lines, "module initialization update".
- Published via the repository's existing release workflow and PyPI Trusted Publishing.
- Stealer runs on `import pymilvus`; targets cloud credentials, SCM tokens, environment variables, and AI tool auth (Claude Code, Gemini CLI, OpenCode, OpenClaw); exfil design to `131.162.125[.]176:8080` over HTTP.
- SafeDep: crash in the collection routine prevented sending; published build should not leak data.
- Open Interpreter parallel: 22 secrets named, five workflow runs under 25 minutes, hex-printed logs, branches deleted; one run reached production release environment.
- Researchers: Aikido, Endor Labs, JFrog, OX Security, SafeDep, Socket, StepSecurity.

## Sources (retrieved 2026-12-26)

- The Hacker News: <https://thehackernews.com/2026/12/hackers-abuse-pymilvus-release-pipeline.html>
- SafeDep: <https://safedep.io/blog/pymilvus-pypi-compromise>
- Socket: <https://socket.dev/blog/pymilvus-compromise>
- JFrog: <https://research.jfrog.com/post/pymilvus-pypi-compromise/>
- Endor Labs: <https://www.endorlabs.com/learn/pymilvus-3-0-6-a-credential-stealer-reached-pypi-through-the-projects-own-merge-bot-and-release-workflow>

Status: draft; three heroes and a cover banner rendered; artefact bundle built and checksummed.
