<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/resonant-banner-dark.png" />
  <source media="(prefers-color-scheme: light)" srcset="assets/resonant-banner-light.png" />
  <img src="assets/resonant-banner-dark.png" alt="Resonant: bit-perfect audio" width="100%" />
</picture>

### Your streams and your lossless library, in one player that shows its work.

<br/>

[![Download for Android, TV and Linux](https://img.shields.io/badge/Download-Android%20%C2%B7%20TV%20%C2%B7%20Linux-f5a623?style=for-the-badge&labelColor=0d1117)](https://github.com/JayJJJPatel/resonant-releases/releases/latest)
[![License: GPL-3.0-or-later](https://img.shields.io/badge/license-GPL--3.0--or--later-f5a623?style=for-the-badge&labelColor=0d1117)](#free-software)
[![No telemetry](https://img.shields.io/badge/telemetry-none-f5a623?style=for-the-badge&labelColor=0d1117)](#privacy)

</div>

> [!NOTE]
> **The first public release is on its way.** Until it appears under
> [Releases](https://github.com/JayJJJPatel/resonant-releases/releases), there is nothing to download here yet.

---

## What is Resonant?

A music player for Android phones, Android TV and Linux that puts YouTube Music, Spotify, your own
music files, your Navidrome or Jellyfin server and free lossless music from the Internet Archive in
**one app**.

When a song is lossless, Resonant can send it to your USB DAC **exactly as it was recorded**: no EQ,
no volume processing, no resampling. You don't have to take that on trust: the **signal path** shows
the codec, sample rate, bit depth, output device and every processing step, live.

- 🎧 **Bit-perfect** output to USB DACs, at each track's own sample rate and bit depth
- 🎛️ **Parametric EQ** with AutoEq and Equalizer APO import, crossfeed, ReplayGain and a loudness scanner
- 🎉 **Listen Together**: a party with friends, joined with just a nickname
- ✨ Synced lyrics, karaoke mode, AutoMix transitions and four player styles
- 📶 **Low data mode** for mobile data
- 🔒 No telemetry, no trackers, no ads

---

## Install

Every file is on the [latest release](https://github.com/JayJJJPatel/resonant-releases/releases/latest),
each with a `.sha256` file next to it, so you can check the download.

| Device | File | How |
|---|---|---|
| 📱 Android phone (8.0 or newer) | `Resonant-<version>.apk` | Open it on the phone. Android asks once to allow "Install unknown apps" for your browser or Files app: allow it, then tap **Install**. |
| 📺 Android TV (8.0 or newer) | `Resonant-TV-<version>.apk` | Easiest with [Obtainium](https://github.com/ImranR98/Obtainium) on the TV (see Updates), or copy the APK over and open it with a file manager. |
| 🐧 Linux (Ubuntu 24.04 or newer) | `Resonant-Linux-<version>-amd64.deb` | `sudo apt install ./Resonant-Linux-<version>-amd64.deb`. It brings libmpv2, which plays the audio. |

## Updates

You only install once. On the phone and on Linux, Resonant looks for a new version once a day and
tells you when one is out. You can turn that check off in **Settings › About › Updates**.

**Phone:** a notification appears. Tap **Download**, and it downloads in the background, even with the
app closed. Then tap **Install**.

**Linux:** a card appears in the Resonant window. Tap **Download**: the new `.deb` goes to your
Downloads folder and is checked. Then tap **Install** and enter your password. You can also install a
new `.deb` by hand, the same way as the first time; it replaces the old version and keeps your settings.

Every phone and Linux update is checked before it installs:

- The update file is signed with Resonant's own update key, and the app ignores anything else.
- The download must match that signed file exactly. On the phone, the APK must also carry the same
  signing key as the app you have.

**TV:** in Obtainium, add `https://github.com/JayJJJPatel/resonant-releases` (no account or token needed)
and set the APK filter to `Resonant-TV-[0-9].*\.apk$`. Obtainium then offers each new version.

---

## <a id="privacy"></a>Privacy

- No analytics, crash reporters or ad SDKs.
- The update check sends no version, device or account: every copy sends the same request to this page.
- Sign-ins for streaming services stay on your device, encrypted.

## <a id="free-software"></a>Free software

Resonant is free software under the **GNU General Public License, version 3 or later**, built on
[BitChord](https://github.com/kushagrasinghx/BitChord) by Kushagra Singh. This repository holds release
files only. You are entitled to the exact source code of any release you received: the address to
write to is in the app, under **Settings › About › Licence**.

---

<sub>Resonant is an independent project. It is not affiliated with, endorsed by or connected to YouTube,
Google, Spotify, Apple or JioSaavn. YouTube Music and Spotify access is unofficial and can stop working
at any time; Resonant says so clearly when it does. Resonant never bypasses DRM or copy protection.</sub>
