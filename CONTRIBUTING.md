<!-- SPDX-License-Identifier: AGPL-3.0-only -->
<!-- Copyright (C) 2026 RS-Key contributors -->

# Contributing to RS-Key SDK for TypeScript

Use Node.js 24 for development. The client supports Node.js 22 and later.
No Nix shell, physical key or system USB driver is needed for unit tests.

```sh
npm ci
npm run format:check
npm pack
node --test tests/*.mjs
```

For a quick check without an archive, use `npm run check`. The sequence
above compiles once in `prepack` and tests that build.

Tests use temporary directories and local sockets. On Unix, allow a process to
bind its own Unix socket. Use a short temporary directory if the OS limits socket
names. Keep the tests independent of the installed emulator.

## Check a change

1. Reproduce the behavior with a small test using the local test controller.
   Exercise both success and refusal. For input, cover cancellation after a write.
2. Run the checks above. Inspect the tarball for both JavaScript and declarations at the root and Playwright entry points. Run the core example in an ESM application without Playwright installed.
3. Install the resulting package in a clean project. Copy `examples/first-key.mjs` there and
   run it with each backend. Verify that only owned keys stop. Use the same
   `rsk-emu` build and [contract fixtures](contracts/README.md) across both SDKs.

The emulator defines the Control API. If it changes, preserve unknown response
fields where supported, update both clients and add a compatibility test.
Keep fixture revisions together. Never include a real user’s recordings.

## Versions and review

Keep the semantic version in `package.json` and the lockfile in sync. Record observable changes in
[CHANGELOG.md](CHANGELOG.md). Breaking changes include altered ownership, renamed
imports and new required status fields. Document migration steps and test old
call sites before changing these contracts. Keep refactors separate from behavior
changes. A pull request should describe the failing case, results and limitations.

## Pre-commit checks

Install [Betterleaks 2.0.3](https://github.com/betterleaks/betterleaks/releases/tag/v2.0.3)
on your PATH and enable the [hook](.githooks/pre-commit) once per clone.

```sh
git config --local core.hooksPath .githooks
git hook run pre-commit
```

The hook scans the staged snapshot for secrets, redacts findings and
checks the diff for whitespace errors. Unstaged edits stay out of the checks.

Run `npm ci` once. The hook uses your installed dependencies to run
`npm run check` with Prettier, the TypeScript compiler and Node tests.
The compiled output stays in the temporary directory.
