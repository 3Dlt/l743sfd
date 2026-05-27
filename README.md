# LUXH743 ArduCopter Firmware — fossuav/smallfastdrone Build

Builds ArduCopter firmware for the **Lumenier LUX H743 (NDAA)** flight controller
from the [fossuav/smallfastdrone](https://github.com/fossuav/smallfastdrone) fork,
producing a combined bootloader + firmware `.hex` file matching the original
`v4_6_3_LUXH743-NDAA_arducopter_with_bl.hex` format.

---

## Option A — GitHub Actions (recommended, no local tools needed)

### One-time setup

1. **Create a free GitHub account** at https://github.com if you don't have one.

2. **Create a new repository** (can be private):
   - Click **+** → **New repository**
   - Name it anything, e.g. `luxh743-build`
   - Initialize with a README

3. **Upload these files** into your new repo, preserving the folder structure:
   ```
   .github/
     workflows/
       build-luxh743.yml   ← the workflow file
   build_luxh743.sh        ← optional local script
   README.md
   ```
   You can drag-and-drop files directly in the GitHub web UI.

### Running the build

4. Go to your repo → **Actions** tab.

5. Click **"Build LUXH743 ArduCopter Firmware (smallfastdrone)"** in the left sidebar.

6. Click **"Run workflow"** → **"Run workflow"** (green button).

7. Wait ~15–25 minutes for the build to complete.

8. Click the finished run → scroll to **Artifacts** at the bottom →
   download **`LUXH743-arducopter-smallfastdrone.zip`**.

9. Unzip — you'll find:
   - `LUXH743-NDAA_arducopter_with_bl.hex` — combined bootloader + firmware (flash this)
   - `arducopter.hex` — firmware only
   - `arducopter.bin` / `arducopter.apj` — alternate formats

### Flashing

Flash with **STM32CubeProgrammer** or **Mission Planner** (Initial Setup → Install Firmware → Load custom firmware).

---

## Option B — Local Docker build (Linux / WSL2 / macOS)

### Requirements
- Docker Desktop or Docker Engine installed and running
- Internet connection

### Steps

```bash
# 1. Make the script executable
chmod +x build_luxh743.sh

# 2. Run it (pulls ~2GB Docker image on first run)
./build_luxh743.sh

# 3. Find your firmware in ./firmware_out/
ls -lh firmware_out/
```

The combined `LUXH743-NDAA_arducopter_with_bl.hex` will be in `firmware_out/`.

---

## Changing the branch

By default the build targets the `main` branch of `fossuav/smallfastdrone`.

- **GitHub Actions:** When triggering manually, type a different branch name in the input box.
- **Docker script:** Edit `FORK_BRANCH="main"` near the top of `build_luxh743.sh`.

---

## What this builds

| Item | Value |
|------|-------|
| Source fork | `fossuav/smallfastdrone` (ArduPilot fork by Andy Piper / FOSS UAV) |
| Board target | `LUXH743` (Lumenier LUX H743 NDAA) |
| Vehicle | ArduCopter (quadcopter + multirotors) |
| Output | Intel HEX with bootloader prepended |
| Toolchain | `arm-none-eabi-gcc` via `ardupilot/ardupilot-dev-base` Docker image |

---

## Troubleshooting

**Build fails with "board not found"**
The fossuav fork may use a slightly different board name. Check the fork's
`libraries/AP_HAL_ChibiOS/hwdef/` directory for the exact folder name and
update `--board <name>` in the workflow accordingly.

**Bootloader merge skipped**
If the bootloader hex isn't available on firmware.ardupilot.org for this board,
the workflow still produces `arducopter.hex` (firmware only). You can flash that
over an existing bootloader using the "No Reset" option in STM32CubeProgrammer.

**"Submodule" errors on clone**
GitHub Actions retries this automatically. If running locally, run:
```bash
git submodule update --init --recursive
```
inside the cloned `ardupilot/` directory.
