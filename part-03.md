---
title: "Pin, Rebuild, Rotate"
slug: pymilvus-part-03-pin-rebuild-rotate
topic: data-messaging
part: 3
status: draft
---

# Part 3 — Pin, Rebuild, Rotate

![The dependency file, the clean cache, the rotation list](images/part3-hero.jpg)

*The malware's own bug meant the published build should not have leaked data. That is luck, not a control. The ladder below is the one to run anyway, because the next release will not have the bug.*

## The ladder

1. **Find it.** Check dependency manifests, lockfiles, wheel caches and installed inventories for PyMilvus 3.0.6 and 3.1.0rc122. Transitive pins in Docker builds and notebook images are the places that get missed.
2. **Pin.** Pin 3.0.5, or 3.0.7 if you need the current line — what not to have is 3.0.6. Prefer hash-pinned requirements; a version range that admits 3.0.6 is how this enters silently.
3. **Rebuild.** Rebuild affected environments and images from clean package caches. A `pip install` over an existing environment leaves the wheel in the cache and the import path intact.
4. **Rotate.** Treat every credential reachable from a process that imported the package as exposed: cloud roles, source-control tokens, registry logins, AI tool sessions, environment variables. Rotation is cheap; the alternative is an assumption.
5. **Review.** Check CI logs for unexpected workflow runs, branch pushes and secret access around 22 December; check egress logs for the exfiltration address.
6. **Fix the pipeline.** If a workflow can publish on branch push, an attacker with commit rights publishes too. Require review and environment protection on release jobs, and scope the identity's permissions.

## The corpus map

The data-messaging lane already carries Redis and Postfix, and both teach the pipeline lesson from different ends: Redis showed how a build and release process becomes the target, and Postfix showed how a one-line upstream fix is the artefact worth keeping. The ten-part series ship verified diffs, build scripts and checksums; that is what "pin and rebuild" looks like when it is done with evidence.

The book's repair chapters frame the broader point: a package release is an assertion by an identity, and the identity — not the artefact — is what the operator is trusting. Trusted Publishing makes that explicit, which is useful only if the identity's blast radius is understood.

## Why now

Seven firms found this one within a day, and the package was gone in about thirty-two minutes. That is a good response loop. It is not a reason to skip the inventory: every one of those firms started by asking which environments had resolved the version, and that question is answered from manifests, not from advisories.
