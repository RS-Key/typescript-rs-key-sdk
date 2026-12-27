<!-- SPDX-License-Identifier: AGPL-3.0-only -->
<!-- Copyright (C) 2026 RS-Key contributors -->

# Working on RS-Key SDK for TypeScript

The package is `@rs-key/sdk`. Preserve ESM imports and generated declarations for both the core package and `@rs-key/sdk/playwright`. Playwright is an optional peer.

## Find the owner of the change

- `src/index.ts` defines the public exports. `src/emulator.ts` owns launch, attach, library and snapshot lifetimes.
- `src/device.ts` handles typed requests, replies and cancellation. Keep protocol validation at this boundary.
- `src/integrations/playwright.ts` owns per-attempt setup and attachments. Core imports must work without the optional peer.
- `tests/sdk.mjs` exercises the package exports and a local controller. Rebuild before testing to avoid stale JavaScript.

## Working discipline

Read [CONTRIBUTING.md](CONTRIBUTING.md) and the closest test before editing.

- **Define the observable result.** Trace the public entry point to its owner
  and callers. State assumptions that affect the outcome. Resolve ambiguity
  about compatibility, data loss or permissions before changing behavior.
- **Keep the diff surgical.** Check the working tree first. Preserve unrelated
  edits. Separate refactoring from behavior changes. For a shared contract,
  check every reader and writer, including older persisted data.
- **Prove the fix.** Start with the smallest failing case through the affected
  interface. Read the assertion and confirm it fails for the reported reason.
  Keep a regression test that fails if the fix is removed. For a new guard,
  pass a deliberately bad input through the command or CI step that calls it.
- **Report evidence.** Match the relevant CI checks. Give the commands, results
  and untested cases. Distinguish a build from a runtime test. Keep changes
  local unless the maintainer explicitly requests a commit, push or release.

## Code style

- **KISS and YAGNI.** Use the smallest change that covers the whole contract,
  including errors, cancellation and cleanup. Use existing idioms. Add a
  configuration option or abstraction only when a current caller needs it.
- **DRY.** Give each shared rule, limit and status mapping one owner. Use
  domain names and units for constants. Derive expected test values
  from the contract so the same bug cannot change both sides of a test.
- **Model state explicitly.** Use protocol fields and error codes in control
  flow. Keep display text for diagnostics. Test invalid transitions, late
  replies and cancellation.
- **Make effects visible.** Keep parsing, validation and formatting free of
  writes and network calls. Name operations that change state. Preserve the
  cause of an error and test any intentional fallback.
- **Keep modules focused.** Put a new transport or codec beside its
  peers. Explain a constraint or design decision in at most three lines
  per comment. Move longer explanations into the relevant guide.
- **Justify dependencies.** Check the license, build hooks and lockfile impact.
  Preserve attribution and follow nearby SPDX headers for new source files.

## Contracts to protect

- Treat external values as `unknown` until validated. Keep runtime checks,
  exported types and emitted declarations aligned. Exercise cancellation
  through the public package. Check a packed install without Playwright
  before testing the optional integration.
- Keep Control API v1, session identity, attachment generation and request IDs together. Never answer a newer prompt with a previous request's approval.
- A lost reply after a write has an uncertain outcome. Preserve the error code. Do not retry input automatically.
- A borrowed handle must never stop its owner. On cancellation, release only the lease held by this call. Preserve the first failure if cleanup also fails.
- Use one deadline for each operation. Cover the idle and cancelled paths. Test malformed responses and future optional fields.
- Keep the shared fixtures in `contracts/` byte-identical across SDKs. Validate against the recorded revision before changing a schema.

## Run before handoff

From the repository root in the environment described in CONTRIBUTING.md, run

```sh
npm run check
npm pack
```

For a public change, update the README example, tests and [changelog](CHANGELOG.md)
together. Keep the semantic version in `package.json` and the lockfile in sync. Inspect the built package in a fresh directory.
Report the command, version, result and any checks you could not run. Distinguish a
unit test from a live emulator run and from a test on a specific OS.

Use disposable data. Keep PINs, recovery material, machine names, local paths and raw
device reports out of issues, fixtures and logs. A test failure is never permission
to retry a destructive device command. Leave publication, tagging, hardware writes
and release signing to the maintainer.
