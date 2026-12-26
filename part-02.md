---
title: "When import Is the Payload"
slug: pymilvus-part-02-when-import-is-the-payload
topic: data-messaging
part: 2
status: draft
---

# Part 2 — When import Is the Payload

![The first line of code a project runs, and everything it can reach](images/part2-hero.jpg)

*The stealer executes on import, before any application logic. That placement is the design: every process that loads the SDK runs it, and every credential the process can see becomes reachable.*

## The code path

- The added code sits in `pymilvus/__init__.py`, the module initialisation file. SafeDep's summary is direct: "The stealer starts when Python code runs 'import pymilvus'."
- Targets: cloud credentials, source-control tokens, environment variables, and authentication material for AI developer tools — Claude Code, Gemini CLI, OpenCode and OpenClaw are named in the reporting.
- Exfiltration was designed for an unencrypted HTTP endpoint, `131.162.125[.]176:8080`. The collection routine crashed before reaching the send step, which is why SafeDep assesses the published build as non-leaking.
- The commit came from the project's automation account and was published through the repository's existing release workflow using PyPI Trusted Publishing, so the package's provenance looked exactly like a normal release.

## What Trusted Publishing changes

The mechanism removes long-lived API tokens from the release path: PyPI trusts an identity from the CI provider, and the workflow publishes as that identity. It is a real improvement against stolen tokens. It also means the pipeline is the credential. An attacker who can push a commit to the default branch and trigger the workflow does not need to phish a maintainer; they need the repository's automation to do what it is built to do.

The same week supplied a second example: SafeDep reported that workflows pushed by an account with write access to Open Interpreter dumped CI secrets from three repositories — 22 secrets named, including Apple, Azure and AWS credentials used to release its desktop app. All five runs succeeded in under 25 minutes, and nothing was merged or reviewed, because pushing a branch was enough to start them. One run reached the production release environment. The workflows printed each secret as hex, a form GitHub's log masking does not recognise, and the branches were deleted within minutes.

## The exposure questions

- Which environments resolved `pymilvus==3.0.6` or `3.1.0rc122` between upload and removal?
- What could a process importing PyMilvus reach — cloud roles, registry tokens, AI tool sessions?
- Which CI workflows publish on branch push without review, and what do their identities hold?

**Next: Part 3 — pin, rebuild, rotate: the three-step that follows any package release you did not author.**
