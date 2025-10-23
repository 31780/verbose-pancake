# Samsung Galaxy Book3 Pro (940XFG) Speaker Fix for Linux

## Problem

On Samsung Galaxy Book3 Pro laptops (model 940XFG) running Linux, the built-in speakers don't work out of the box. The laptop uses a Realtek ALC298 audio codec with external speaker amplifiers that require manual initialization. Without proper initialization, the amplifiers remain disabled and muted, resulting in no audio output from the speakers.

**Symptoms:**
- Headphones work fine
- System detects the audio hardware correctly
- ALSA/PulseAudio/PipeWire show normal volume levels
- Speakers produce no sound

## Solution Overview

This fix sends low-level HDA (High Definition Audio) verbs to the audio codec to properly initialize and unmute the speaker amplifiers. The solution includes:

1. A speaker initialization script that sends the required commands
2. Automatic execution at boot via systemd
3. Automatic re-initialization after suspend/resume

## Compatibility

**Verified Working On:**
- Samsung Galaxy Book3 Pro 14" (model NP940XFG-KC2US)
- Model code: 940XFG
- Subsystem ID: 0x144dc882
- Audio Codec: Realtek ALC298
- Released: 2023 with 13th Gen Intel

**May Also Work On:**
- Other Samsung Galaxy Book3 Pro variants (15.6", different SKUs)
- Samsung Galaxy Book2 Pro models with ALC298 codec
- Similar Samsung laptops with the same audio hardware

## Installation

### Prerequisites

```bash
# Install hda-verb if not already installed
sudo apt install alsa-tools
```

### Automated Installation

1. **Clone this repository:**

```bash
cd ~
git clone https://github.com/YOUR_USERNAME/samsung-galaxy-book3-pro-audio-fix.git
cd samsung-galaxy-book3-pro-audio-fix
```

2. **Make the installer executable and run it:**

```bash
chmod +x install-speaker-fix.sh
./install-speaker-fix.sh
```

The installer will:
- Check for required dependencies (hda-verb)
- Copy the initialization script to `~/scripts/`
- Install systemd services for boot and suspend/resume
- Optionally configure passwordless sudo for seamless operation
- Start the service immediately

3. **Test your speakers** - they should work immediately!

### Manual Installation

If you prefer to install manually:

1. **Create the initialization script at `~/scripts/samsung-940xfg-speaker-init.sh`**

2. **Create the user systemd service at `~/.config/systemd/user/samsung-speaker-init.service`:**

```ini
[Unit]
Description=Samsung 940XFG Speaker Initialization at Boot
After=sound.target

[Service]
Type=oneshot
ExecStart=/usr/bin/sudo /home/YOUR_USERNAME/scripts/samsung-940xfg-speaker-init.sh
RemainAfterExit=yes

[Install]
WantedBy=default.target
```

3. **Enable and start the service:**

```bash
systemctl --user enable samsung-speaker-init.service
systemctl --user start samsung-speaker-init.service
```

4. **Create the resume service at `/etc/systemd/system/samsung-speaker-resume.service`:**

```ini
[Unit]
Description=Samsung 940XFG Speaker Re-initialization After Resume
After=suspend.target hibernate.target hybrid-sleep.target suspend-then-hibernate.target

[Service]
Type=oneshot
ExecStart=/home/YOUR_USERNAME/scripts/samsung-940xfg-speaker-init.sh

[Install]
WantedBy=suspend.target hibernate.target hybrid-sleep.target suspend-then-hibernate.target
```

5. **Enable the resume service:**

```bash
sudo systemctl enable samsung-speaker-resume.service
```

## How It Works

### Technical Details

The fix works by sending HDA verbs directly to the Realtek ALC298 codec to:

1. **Select the speaker amplifier** - Cycles through possible amplifier IDs (0x38-0x3d, 0x17)
2. **Initialize the amplifier** - Configures power, routing, and operating modes
3. **Unmute and set volume** - Enables output and sets maximum gain (0xFF)

The key HDA verb sequence:

```bash
# Select amp (node 0x20 is the codec command interface)
hda-verb /dev/snd/hwC0D0 0x20 0x500 0x22  # Set coef index
hda-verb /dev/snd/hwC0D0 0x20 0x400 $amp_id  # Select amp ID

# Enable amp
hda-verb /dev/snd/hwC0D0 0x20 0x500 0x23
hda-verb /dev/snd/hwC0D0 0x20 0x420 0x3A
hda-verb /dev/snd/hwC0D0 0x20 0x400 0x00
hda-verb /dev/snd/hwC0D0 0x20 0x400 0x81
hda-verb /dev/snd/hwC0D0 0x20 0x4B0 0x11

# Unmute
hda-verb /dev/snd/hwC0D0 0x20 0x500 0x23
hda-verb /dev/snd/hwC0D0 0x20 0x423 0xFF  # Max volume
hda-verb /dev/snd/hwC0D0 0x20 0x400 0x00
hda-verb /dev/snd/hwC0D0 0x20 0x400 0x01
hda-verb /dev/snd/hwC0D0 0x20 0x4B0 0x11
```

### Why This Is Needed

The Linux kernel's `snd_hda_intel` driver doesn't include the proper initialization sequence for Samsung's specific amplifier configuration. While the driver correctly identifies the codec, it doesn't know about Samsung's custom amp wiring and initialization requirements.

## Usage

### Check Service Status

```bash
# Check boot service
systemctl --user status samsung-speaker-init.service

# Check resume service
sudo systemctl status samsung-speaker-resume.service
```

### Manual Execution

If you need to manually run the fix:

```bash
sudo ~/scripts/samsung-940xfg-speaker-init.sh
```

### Disable the Fix

```bash
# Disable boot service
systemctl --user disable samsung-speaker-init.service

# Disable resume service
sudo systemctl disable samsung-speaker-resume.service
```

## Troubleshooting

### Speakers Still Don't Work

1. **Verify your audio codec:**
   ```bash
   cat /proc/asound/card0/codec#0 | grep "Codec: Realtek"
   ```
   Should show "Codec: Realtek ALC298"

2. **Check subsystem ID:**
   ```bash
   cat /proc/asound/card0/codec#0 | grep "Subsystem Id"
   ```

3. **Run the script manually with verbose output:**
   ```bash
   sudo bash -x ~/scripts/samsung-940xfg-speaker-init.sh
   ```

4. **Check if hda-verb is working:**
   ```bash
   sudo hda-verb /dev/snd/hwC0D0 0x20 0x500 0x22
   ```

### Speakers Stop Working After Suspend

Make sure the resume service is properly enabled:

```bash
sudo systemctl status samsung-speaker-resume.service
```

### Permission Issues

The script needs root access to use `hda-verb`. Ensure your user has sudo privileges or configure passwordless sudo for the script.

## Contributing

If this fix works (or doesn't work) on your Samsung laptop, please share your results! Include:

- Laptop model
- Output of `cat /proc/asound/card0/codec#0 | grep -E "(Codec|Subsystem)"`
- Kernel version: `uname -r`
- Whether the fix worked

## Credits

This solution was developed through experimentation and analysis on 2025-10-22, based on common patterns for Samsung laptop audio fixes in the Linux community.

## License

This fix is provided as-is under the MIT License. Use at your own risk.

---

**Note:** This is a workaround until proper kernel driver support is added. Consider reporting your hardware to the ALSA developers to help get native support in future kernels.
