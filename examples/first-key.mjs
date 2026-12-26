// SPDX-License-Identifier: AGPL-3.0-only
// Copyright (C) 2026 RS-Key contributors
import { mkdtemp, rm } from "node:fs/promises"
import { tmpdir } from "node:os"
import { join } from "node:path"
import { Emulator } from "@rs-key/sdk"

const home = await mkdtemp(join(tmpdir(), "rs-key-"))
try {
  const owner = await Emulator.start({
    backend: process.env.BACKEND ?? "native",
    home,
    exportOnly: true,
    offline: true,
  })
  try {
    const status = await owner.device.status()
    if (!status.listening || status.usb) throw new Error("Expected an unattached USB/IP export")
    console.log(status.backend, "step", await owner.device.step())
  } finally {
    await owner.close()
  }
} finally {
  await rm(home, { recursive: true, force: true })
}
