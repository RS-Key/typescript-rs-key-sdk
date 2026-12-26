<!-- SPDX-License-Identifier: AGPL-3.0-only -->
<!-- Copyright (C) 2026 RS-Key contributors -->

# Codex and RS-Key SDK for TypeScript

Read [AGENTS.md](AGENTS.md) at the repository root for the project rules and test
commands. Check the working tree before changing it. Keep unrelated local edits intact.

Inspect both package exports and the packed declarations. Run the built code in a clean ESM project to verify module resolution.

If a test fails in a restricted environment, record the failing operation and run the
smallest permitted check that isolates it. Include the failing and passing assertions
in the handoff. Do not copy environment variables or raw command traces into reports.
