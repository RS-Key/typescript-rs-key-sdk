<!-- SPDX-License-Identifier: AGPL-3.0-only -->
<!-- Copyright (C) 2026 RS-Key contributors -->

# Security policy

Report vulnerabilities in RS-Key SDK for TypeScript through the
[RS-Key private reporting channel](https://github.com/TheMaxMur/RS-Key/security/advisories/new).
Name the affected package and version, OS, expected boundary and observed result.
Include a minimal reproducer using synthetic data when possible. Keep reports
private until a fix and disclosure date are agreed.

Report unexpected actions, stale approvals, cross-session reads and unsafe cleanup of files. A recording may reveal test names or account metadata even when protocol fields are masked.

Never attach real PINs, keys, credential IDs, snapshots, stores, memory dumps or
unsanitized USB traces. Describe which fields matter and replace their contents with
test values. Use the public issue template for ordinary defects.
