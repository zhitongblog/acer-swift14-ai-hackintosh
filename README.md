# acer-swift14-ai-hackintosh

Experimental **open-source bring-up research** for running bare-metal **macOS 27** on the **Acer Swift 14 AI / 非凡 Pro AI** (Qualcomm Snapdragon X Elite `X1E-78-100`, 32 GB RAM, 1 TB NVMe), building on top of:

- [`sqlsec/Snapdragon-Hackintosh`](https://github.com/sqlsec/Snapdragon-Hackintosh) (reference `LENOVO/83ED` bare-metal port — tracking issue: [`#244`](https://github.com/sqlsec/Snapdragon-Hackintosh/issues/244))
- [`UniXNU/UniXNU`](https://github.com/UniXNU/UniXNU) (`DarwinBoot` & device-tree framework)
- [`Snapintosh/Snapintosh`](https://github.com/Snapintosh/Snapintosh) (EL2 hypervisor reference)

> **Clean-room disclaimer**: This repository contains **zero** Apple macOS images (IPSW), **zero** Qualcomm/Acer proprietary firmware (`.mbn`, `.elf`, `.bin`, `.fw`), and **zero** personal machine identifiers (`serial`, `MLB`, `ECID`, `machine.env`). All research here is for independent educational hardware bring-up.

---

## Target Hardware

| Component | Spec |
| --- | --- |
| Model | Acer Swift 14 AI / 非凡 Pro AI (China SKU, `X1E-78-100`) |
| SoC | Qualcomm Snapdragon X Elite `X1E-78-100` (12-core Oryon, `4+4+4`) |
| GPU | Qualcomm Adreno `X1-85` (same silicon as `LENOVO/83ED`) |
| Memory / Storage | 32 GB LPDDR5X / 1 TB PCIe 4.0 NVMe |
| Display | 14" 2.5K (2560×1600) 120 Hz LCD |
| Host Build Setup | Apple Silicon Mac (M1 16 GB) for macOS toolchain + WSL2 Ubuntu 24.04 for Linux builds |

---

## Status Matrix

| Phase | Status | Notes |
| --- | :---: | --- |
| Source audit vs `LENOVO/83ED` | ✅ Done | See [`docs/board-diff-analysis.md`](./docs/board-diff-analysis.md) |
| Upstream coordination | ✅ Done | Opened [`sqlsec/Snapdragon-Hackintosh#244`](https://github.com/sqlsec/Snapdragon-Hackintosh/issues/244) |
| Read-only Windows & Linux collection scripts | ✅ Done | [`scripts/collect-windows.ps1`](./scripts/collect-windows.ps1), [`scripts/collect-linux.sh`](./scripts/collect-linux.sh) |
| On-device hardware inventory & DT capture | ⏳ Pending | Laptop ordered; will populate `reports/` on arrival |
| Mainline Linux ARM verification | ⏳ Pending | — |
| First `macos-safe` boot (CPU 60 Hz) | ⏳ Pending | MVP Milestone 1 |
| Native `Adreno X1-85` Metal acceleration | ⏳ Pending | MVP Milestone 2 |
| Wi-Fi / BT / LCD Backlight / Touchpad / Battery | ⏳ Pending | — |
| Audio / USB4 / Sleep | ⏳ Pending | — |

---

## Repository Layout

- [`docs/board-diff-analysis.md`](./docs/board-diff-analysis.md) — Exact line-level audit of `LENOVO/83ED` assumptions in `Snapdragon-Hackintosh`
- [`docs/bringup-roadmap.md`](./docs/bringup-roadmap.md) — Safe dual-boot layout & phased MVP bring-up plan
- [`scripts/collect-windows.ps1`](./scripts/collect-windows.ps1) — Read-only Windows 11 ARM hardware & firmware path collector
- [`scripts/collect-linux.sh`](./scripts/collect-linux.sh) — Read-only Linux Live USB `dmesg` / DT / GPT collector
- `reports/` — Anonymized hardware reports (populated once laptop arrives)

## License

MIT — see [LICENSE](./LICENSE).
