# Bring-Up Roadmap (Single-Variable MVP Strategy)

## Disk Layout (Keeping Stock Windows 11 ARM Safe)

On the 1 TB NVMe (~953 GiB usable), **no permanent 3rd Linux partition is required** on the Acer itself — Linux builds run on the WSL2 host, and ESP deployment uses an Ubuntu ARM Live USB:

| Partition | Size | Role |
| --- | --- | --- |
| Stock Windows 11 ARM | ~450–480 GB | Daily fallback & firmware source; preserves resale path |
| macOS 27 APFS | ~450–500 GB | Experimental macOS partition |
| `iSC` (`69646961-6700-11AA-AA11-00306543ECAC`) | `501 MiB` | Immediately adjacent after APFS (500 MiB iBootSystemContainer + 1 MiB log ring) |

> Booting uses one-shot `BootNext` only — UEFI `BootOrder` is never permanently overwritten.

---

## Milestones

### M0 — Baseline & Non-Destructive Capture (Day 1)
- [ ] Run `scripts/collect-windows.ps1` on stock Windows 11 ARM; save anonymized reports to `reports/`
- [ ] Make stock Windows 11 ARM recovery USB & back up local firmware offline (never commit binaries)
- [ ] Boot Ubuntu ARM Live USB and run `scripts/collect-linux.sh`
- [ ] Record Geekbench 6 / Cinebench 2024 baseline on stock Win11 ARM

### M1 — First `macos-safe` Boot (CPU Rendering, 60 Hz)
- [ ] Build disk image on Apple Silicon Mac (`tart` + `mk-macvm-disk.sh`)
- [ ] Generate unique local identity (`gen-identity.py`) & disk layout (`detect-disk-layout.py`)
- [ ] Disable Wi-Fi, BT, audio, camera, CDSP, DP, and USB4 in initial boot args
- [ ] Reach macOS 27 desktop or verbose console via `macos-safe`

### M2 — Native `Adreno X1-85` Metal Acceleration
- [ ] Point `gpu_fw_blobs.py` to locally extracted Acer `qcdxkmsuc8380.mbn`
- [ ] Validate `NativeAdrenoMetalV2`, pixel format, stride, and color range

### M3 — Input, Display & Wireless
- [ ] Adapt I2C keyboard & touchpad entries in `build_x1e_adt.py`
- [ ] Adapt LCD backlight in `X1EBacklight.h`
- [ ] Verify Wi-Fi / BT (if `WCN7850`)

### M4 — Battery, Audio, External Display, USB4 & Sleep
- [ ] Verify ADSP firmware & battery reporting (`pmset -g batt`)
- [ ] Audit audio topology, USB-C DP retimer, USB4, and S2idle sleep
