#!/usr/bin/env bash
# ============================================================
# build_luxh743.sh
# Local Docker-based build of ArduCopter for LUXH743 (NDAA)
# from the fossuav/smallfastdrone fork.
#
# Requirements:
#   - Docker installed and running
#   - Internet access
#
# Usage:
#   chmod +x build_luxh743.sh
#   ./build_luxh743.sh
#
# Output:
#   ./firmware_out/  — contains .hex, .bin, .apj files
# ============================================================

set -euo pipefail

FORK_URL="https://github.com/fossuav/smallfastdrone.git"
FORK_BRANCH="main"
BOARD="LUXH743"
OUTPUT_DIR="$(pwd)/firmware_out"
BOOTLOADER_URL="https://firmware.ardupilot.org/Tools/Bootloaders/LUXH743-bootloader.hex"

echo "============================================================"
echo " ArduCopter LUXH743 Firmware Builder (fossuav/smallfastdrone)"
echo "============================================================"
echo " Fork:   $FORK_URL"
echo " Branch: $FORK_BRANCH"
echo " Board:  $BOARD"
echo " Output: $OUTPUT_DIR"
echo "============================================================"

mkdir -p "$OUTPUT_DIR"

# Use the official ArduPilot dev Docker image (Ubuntu 22.04 + ARM GCC toolchain)
docker run --rm \
  -v "$OUTPUT_DIR:/firmware_out" \
  ardupilot/ardupilot-dev-base:latest \
  /bin/bash -c "
    set -euo pipefail

    echo '--- Installing extra Python deps ---'
    pip3 install --quiet empy==3.3.4 intelhex lxml pexpect future 2>/dev/null || true

    echo '--- Cloning fossuav/smallfastdrone ---'
    git clone --recurse-submodules --depth 1 \
      --branch ${FORK_BRANCH} \
      ${FORK_URL} /ardupilot
    cd /ardupilot

    echo '--- Configuring waf for ${BOARD} ---'
    python3 waf configure --board ${BOARD}

    echo '--- Building ArduCopter ---'
    python3 waf copter

    echo '--- Collecting firmware files ---'
    find build/${BOARD} -name '*.hex' -o -name '*.bin' -o -name '*.apj' | while read f; do
      cp \"\$f\" /firmware_out/
      echo \"  Copied: \$f\"
    done

    echo '--- Attempting bootloader download and merge ---'
    if curl -fsSL --output /firmware_out/bootloader.hex '${BOOTLOADER_URL}'; then
      python3 << 'PYEOF'
import sys, os
from intelhex import IntelHex

bl_path = '/firmware_out/bootloader.hex'
fw_files = [f for f in os.listdir('/firmware_out')
            if f.endswith('.hex') and 'bootloader' not in f and 'with_bl' not in f]

if not fw_files:
    print('No firmware hex to merge.')
    sys.exit(0)

fw_path = os.path.join('/firmware_out', fw_files[0])
out_path = '/firmware_out/LUXH743-NDAA_arducopter_with_bl.hex'
print(f'Merging {bl_path} + {fw_path} -> {out_path}')
bl = IntelHex(); bl.loadhex(bl_path)
fw = IntelHex(); fw.loadhex(fw_path)
merged = IntelHex()
merged.merge(bl, overlap='replace')
merged.merge(fw, overlap='replace')
merged.write_hex_file(out_path)
print('Done.')
PYEOF
    else
      echo 'Bootloader not available — firmware-only output provided.'
    fi

    echo '--- Final output ---'
    ls -lh /firmware_out/
    echo 'Build complete.'
  "

echo ""
echo "============================================================"
echo " BUILD COMPLETE"
echo " Files are in: $OUTPUT_DIR"
echo "============================================================"
ls -lh "$OUTPUT_DIR"
