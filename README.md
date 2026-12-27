<!-- SPDX-License-Identifier: AGPL-3.0-only -->
<!-- Copyright (C) 2026 RS-Key contributors -->

# RS-Key SDK for TypeScript

Start a disposable virtual security key, wait for a request or read a recording from
your own tests. The SDK controls the local `rsk-emu` process. Install the
[RS-Key Emulator](https://docs.rskey.dev/emulator/overview.html)
separately and put it on PATH. Use a build with Control API v1 and the `start`,
`status` and `step` commands. The socket-only emulator in firmware tag v0.5.0
predates these commands.

## With Nix

The flake targets Apple silicon and Linux on x86-64 or ARM64.
Build the ES modules and types or create an npm archive.
Use `nix develop` for a shell with Node.js 24.

```sh
nix build
nix build '.#typescript-rs-key-sdk^dist'
nix flake check
```

The default package is also called `typescript-rs-key-sdk`. It installs
`lib/node_modules/@rs-key/sdk`. Use the archive in `result-dist/` for
`npm install` in another project.

## Install

Use Node.js 22 or later. The package exports ES modules and TypeScript declarations.
In a checkout, build the package and run the example from the repository root.

```sh
npm ci
npm run build
```

To use it in another application, run `npm pack` here, then run
`npm install /path/to/rs-key-sdk-0.1.0.tgz` in the application.
Use an `.mjs` file or set `"type": "module"`. Install `@playwright/test` separately
when importing `@rs-key/sdk/playwright`.

## Mark a step without a USB driver

Run `rsk-emu start --help` to check the launcher. This example starts a temporary
Native key, reads its status and inserts a marker. Expect a listening USB/IP
export and a positive event sequence number. The key closes at the end
of the example.

```js
import { Emulator } from "@rs-key/sdk"

const owner = await Emulator.start({ exportOnly: true, offline: true })
try {
  console.log((await owner.device.status()).listening)
  console.log(await owner.device.step())
} finally {
  await owner.close()
}
```

Run [the isolated example](examples/first-key.mjs) with
`node examples/first-key.mjs`. It uses a fresh library. Set the environment variable
`BACKEND=picoem` to run the same check on emulated firmware.

## Connect an application

For a browser test, install the host USB/IP client and omit the export-only option.
Choose a disposable account. When a key is already running, use
`await Emulator.attach({ name: "alice" })`. Closing that handle leaves its owner's key running.
See the [integration guide](https://docs.rskey.dev/emulator/sdk/node.html)
for the complete sign-in and refusal paths.

| Symptom | Check |
| --- | --- |
| Launcher missing | Run `rsk-emu --version` in the same shell or set the SDK's launcher path |
| Listening but no HID path | Export-only waits for an external USB client. Run `rsk-emu doctor` for local attachment |
| Request expired | Read the current status and prompt again. Confirm only a request you recognize |
| Input outcome uncertain | Inspect the application and event stream before initiating another action |

Keep recordings, snapshots and credentials private. Read the
[security policy](SECURITY.md) before sharing a reproducer.

## Development

[Contributing](CONTRIBUTING.md) · [Control fixtures](contracts/README.md) ·
[Changes](CHANGELOG.md) · [AGPL-3.0-only](LICENSE)

## Verify a release

Download the package, `SHA256SUMS` and `provenance.intoto.jsonl` from
[the same release](https://github.com/RS-Key/typescript-rs-key-sdk/releases).
With the GitHub CLI installed, verify the package before installing it.

```sh
gh attestation verify rs-key-sdk-0.1.0.tgz --repo RS-Key/typescript-rs-key-sdk \
  --signer-workflow RS-Key/typescript-rs-key-sdk/.github/workflows/release-build.yml \
  --source-ref refs/tags/v0.1.0 --deny-self-hosted-runners \
  --bundle provenance.intoto.jsonl
```

For a different version, change both the filename and tag.
