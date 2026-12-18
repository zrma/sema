# Repository Retirement

## Decision

Sema was retired on 2026-08-23 after the planned P0–P32 program, stable contract closure and reference release evidence were completed. The repository is preserved as a read-only historical reference; it is not an active product or maintained dependency.

This decision supersedes maintenance-mode wording and all ongoing support, deprecation and release commitments in earlier documents. Those documents, tags and release assets remain evidence of what was built and verified at their publication time.

A one-time archive maintenance pass refreshed AI-first to v1.10.7 and isolated disposable PostgreSQL rehearsal data. The original retirement date, support boundary and release freeze remain in effect.

## Current Support Boundary

- Supported versions: none.
- Security updates and advisories: not provided.
- Dependency and toolchain updates: not provided.
- Bug, conformance and compatibility fixes: not provided.
- New releases, tags and compatibility matrices: not planned.
- Production deployment, traffic migration and operator support: never provided by this repository and still out of scope.

Users who run or fork the code assume responsibility for security review, dependency updates, compatibility, deployment and operations.

## Preserved Evidence

Source, history, tags, releases, documentation, tests and reproducible reference commands remain unchanged except for the retirement notices and gates needed to make this lifecycle explicit. Stable-wire and compatibility documents describe historical release contracts; they do not imply current support.

## Reopening

Work may resume only after all of the following are explicit:

1. the GitHub repository is unarchived;
2. the owner approves a new product or maintenance direction;
3. a new bounded milestone and acceptance criteria are created; and
4. current support, security and release policies replace this retirement boundary.
