---
title: "The Pipeline Was the Door"
slug: pymilvus-part-01-the-pipeline-was-the-door
topic: data-messaging
part: 1
status: draft
---

# Part 1 — The Pipeline Was the Door

![A green build, a signed publish, a package nobody wrote](images/part1-hero.jpg)

*PyMilvus 3.0.6 sat on PyPI for about thirty-two minutes on 22 December, published through the project's own release workflow by its own automation account. It shipped a credential stealer that ran on import. The package was signed because the pipeline was trusted; that is the whole story.*

## What happened

- PyMilvus is the official Python SDK for Zilliz's open-source Milvus vector database. Version 3.0.6, uploaded on 22 December 2026, was found by seven security firms — Aikido, Endor Labs, JFrog, OX Security, SafeDep, Socket and StepSecurity — to contain a credential stealer.
- The malicious release was live for about thirty-two minutes: uploaded 07:24:25 UTC, flagged malicious at 07:32:07 (7 minutes 42 seconds), gone from PyPI by about 07:56. The last release before the compromise was 3.0.5; 3.0.7, published on 23 December after the incident, is the current latest. The same workflow had uploaded 3.1.0rc122 to TestPyPI before 3.0.6 reached PyPI, and SafeDep reported 3.1.0rc122 still listed there at publication.
- The commit behind it is `89eb3cd11a3fa2ce9c0319c8b5fe64204f0e86be`, made by `sre-ci-robot`, the project's GitHub automation account, to `pymilvus/__init__.py`. It added 163 lines under the description "module initialization update".
- The attacker did not need to steal a PyPI token: the repository's existing release workflow published the package through PyPI's Trusted Publishing mechanism. The pipeline authenticated itself.
- SafeDep's analysis found the stealer crashed while collecting files and never reached the code that sends them. The published version, in its assessment, should not have leaked data. That is a bug in the malware, not a defence.

## Why thirty-two minutes is enough

A release window is measured in fetches. Thirty-two minutes is long enough for CI systems, container builds and developer machines to resolve a fresh version, and for mirrors and caches to hold it. PyMilvus carries about 3.3 million monthly downloads, so the arithmetic is not a rounding error. The removal stops new installs; it does not uninstall anything.

## The shape

This is the anacron and XZ pattern at the package manager: a trusted build path, a commit that looks like maintenance, and an artefact that carries the author's intent because the author held the keys — or, here, the account that does. The difference is speed: PyPI's removal loop closed in half an hour, and the malware's own bug closed the exfiltration path.

**Next: Part 2 — what runs when you type `import pymilvus`, and why Trusted Publishing changes the trust question.**
