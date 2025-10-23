#!/bin/bash
#
# samsung-940xfg-speaker-init.sh
#
# Description:
#   Audio initialization script for Samsung 940XFG (subsystem ID 0x144dc882)
#   with Realtek ALC298 codec. Initializes speaker amplifiers.
#
# This script was created based on successful testing on 2025-10-22
#

# Safety check (run as root)
if [[ $EUID -ne 0 ]]; then
   echo "❌ Please run this script as root."
   exit 1
fi

# Wait for audio device to be ready
sleep 1

# Test all speaker amp IDs (one of these works for the 940XFG)
for amp_id in 0x38 0x39 0x3a 0x3b 0x3c 0x3d 0x17; do
    # Select the amp
    hda-verb /dev/snd/hwC0D0 0x20 0x500 0x22 > /dev/null 2>&1
    hda-verb /dev/snd/hwC0D0 0x20 0x400 $amp_id > /dev/null 2>&1

    # Enable it
    hda-verb /dev/snd/hwC0D0 0x20 0x500 0x23 > /dev/null 2>&1
    hda-verb /dev/snd/hwC0D0 0x20 0x420 0x3A > /dev/null 2>&1
    hda-verb /dev/snd/hwC0D0 0x20 0x400 0x00 > /dev/null 2>&1
    hda-verb /dev/snd/hwC0D0 0x20 0x400 0x81 > /dev/null 2>&1
    hda-verb /dev/snd/hwC0D0 0x20 0x4B0 0x11 > /dev/null 2>&1

    # Unmute
    hda-verb /dev/snd/hwC0D0 0x20 0x500 0x23 > /dev/null 2>&1
    hda-verb /dev/snd/hwC0D0 0x20 0x423 0xFF > /dev/null 2>&1
    hda-verb /dev/snd/hwC0D0 0x20 0x400 0x00 > /dev/null 2>&1
    hda-verb /dev/snd/hwC0D0 0x20 0x400 0x01 > /dev/null 2>&1
    hda-verb /dev/snd/hwC0D0 0x20 0x4B0 0x11 > /dev/null 2>&1
done

exit 0
