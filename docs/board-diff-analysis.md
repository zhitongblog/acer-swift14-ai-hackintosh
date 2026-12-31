# Board Diff Analysis: `LENOVO/83ED` vs Acer Swift 14 AI (`X1E-78-100`, 32 GB)

This audit is derived directly from reading the upstream [`sqlsec/Snapdragon-Hackintosh`](https://github.com/sqlsec/Snapdragon-Hackintosh) source tree before the Acer unit arrives.

## 1. Likely 1:1 Reusable Components

Because both machines share the exact same **12-core `X1E-78-100` SoC**, **`Adreno X1-85` GPU**, and **32 GB LPDDR5X RAM**, the following layers are strong candidates for direct reuse:

- **CPU cluster layout & DVFS**: `x1e80100-83ed` profile in `tools/stage1-kernel/build_x1e_adt.py:142` (`12 cores in 4+4+4, 8P+4E, 30 GiB high DRAM`).
- **Generic GPU firmware blobs** in `tools/stage1-kc/gpu_fw_blobs.py:15-16`:
  - `qcom/gen70500_gmu.bin`
  - `qcom/gen70500_sqe.fw`
- **Core XNU patches & EFI boot chain**: `patches/xnu-x1e/`, `patches/efi/` (`Insyde UEFI → UniXNU → DarwinBoot → XNU`).
- **NVMe APFS driver & safe-LBA write guard**.

---

## 2. Hardcoded `LENOVO/83ED` Board Assumptions (Must Audit / Change)

| File & Line(s) | Current `LENOVO/83ED` Assumption | Required Action for Acer | First-Boot Priority |
| --- | --- | --- | :---: |
| `tools/stage1-kc/gpu_fw_blobs.py:17` | `qcom/x1e80100/LENOVO/83ED/qcdxkmsuc8380.mbn` | Point to Acer-extracted signed GPU ZAP `.mbn` (or parameterize via env var) | **P0** (for Native Metal) |
| `tools/stage1-kernel/build_x1e_adt.py:373-423` | I2C1 (`0x00B80000`) keyboard `0x3A`, Synaptics touchpad `0x2C` (`06CB:CF00`, TLMM GPIO 3 `0x0F103000`); I2C9 (`0x00A80000`) Goodix touchscreen `0x14` (`27C6:0123`, TLMM GPIO 51 `0x0F133000`) | Replace with exact Acer I2C controller base, slave addr, desc reg, VID:PID, and TLMM GPIO IRQ; omit touchscreen node if non-touch LCD | **P0 / P1** |
| `tools/stage1-kernel/build_x1e_adt.py:430` | `qcom,wcn7850-bt` | Verify whether Acer uses Qualcomm `WCN7850` / FastConnect 7800 | **P1** |
| `tools/stage1-kernel/build_x1e_adt.py:510` | `root_compat = b"lenovo,yoga-slim7x\0" + ...` | Update board compatible string (e.g. `acer,swift-14-ai`) | P2 |
| `tools/stage1-kc/native-display/X1EAdspPas.h:96` | `kDefaultFwDir = "/private/var/firmware/qcom/x1e80100/LENOVO/83ED"` | Update to Acer firmware directory / add boot-arg override | **P0** (for ADSP/battery) |
| `tools/stage1-kc/native-cdsp/X1ECdspPas.h:95`<br>`tools/stage1-kc/native-cdsp/X1ECdspService.cpp:56-58` | `LENOVO/83ED` CDSP firmware path & `fwMode = 1` | Disable CDSP for initial bring-up; test generic vs Acer `.mbn` later | P2 |
| `tools/stage1-kc/native-display/X1EBacklight.h` | Samsung OLED (`ATNA45DC02-0`) backlight control | Acer uses a **14" 2.5K 120 Hz LCD** — backlight path differs | **P1** |
| `tools/stage1-kc/native-display/X1EBattery.h:424` | Adapter manufacturer hardcoded `"Lenovo"` | Change to `"Acer"`; verify ADSP battery reporting | P2 |
| `tools/stage1-kc/native-audio/` (`X1EAudioEngine.h`, `X1EAudioReach.c`, `X1ESoundWireDout.h`, `X1EWsaSupply.h`) | Assumes `X1E80100-LENOVO-Yoga-Slim7x-tplg.bin` & WSA8845 supply | **Disable during early bring-up**; extract Acer topology later | P3 |
| `tools/stage1-kc/native-camera/X1ECameraHw.h` | Assumes `OV02C10` front camera DT | **Disable during early bring-up** | P3 |

---

## 3. Open Questions to Answer on Day 1

1. Exact Wi-Fi/BT silicon (is it `WCN7850` / `QCNCM865`?)
2. Exact LCD panel model and backlight control method (AUX / PWM / EC)
3. Exact keyboard & touchpad I2C bus, address, VID:PID, and interrupt GPIO
4. USB-C retimer chip (e.g., `PS8830`/`PS8831`) and port count/mapping
5. Windows DriverStore paths for Acer-signed `qcdxkmsuc8380.mbn`, `qcadsp8380.mbn`, `qccdsp8380.mbn`
