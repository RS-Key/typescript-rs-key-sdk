<!-- SPDX-License-Identifier: AGPL-3.0-only -->
<!-- Copyright (C) 2026 RS-Key contributors -->

# Working on RS-Key SDK for TypeScript

The package is `@rs-key/sdk`. Preserve ESM imports and generated declarations for both the core package and `@rs-key/sdk/playwright`. Playwright is an optional peer.

## Find the owner of the change

- `src/index.ts` defines the public exports. `src/emulator.ts` owns launch, attach, library and snapshot lifetimes.
- `src/device.ts` handles typed requests, replies and cancellation. Keep protocol validation at this boundary.
- `src/integrations/playwright.ts` owns per-attempt setup and attachments. Core imports must work without the optional peer.
- `tests/sdk.mjs` exercises the package exports and a local controller. Rebuild before testing to avoid stale JavaScript.

## Before editing

Read [CONTRIBUTING.md](CONTRIBUTING.md) and the closest test. Trace the public call
to its implementation and its callers. Reproduce a defect with the smallest failing
test. Check the actual assertion. A missing dependency or a timeout in setup does
not demonstrate the reported behavior.

Keep the diff focused. Use the existing types for state and errors. Keep presentation
strings out of control flow. Every new dependency needs a reason, a license check
and a review of its install or build hooks. Preserve attribution and SPDX headers.

## Contracts to protect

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
