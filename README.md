<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/resonant-banner-dark.png" />
  <source media="(prefers-color-scheme: light)" srcset="assets/resonant-banner-light.png" />
  <img src="assets/resonant-banner-dark.png" alt="Resonant: bit-perfect audio" width="100%" />
</picture>

### Your streams and your lossless library, in one player that shows its work.

<br/>

[![Download for Android](https://img.shields.io/badge/Download-Android-f5a623?style=for-the-badge&labelColor=0d1117&logo=android&logoColor=white)](https://github.com/JayJJJPatel/resonant-releases/releases/latest)
[![License: GPL-3.0-or-later](https://img.shields.io/badge/license-GPL--3.0--or--later-f5a623?style=for-the-badge&labelColor=0d1117)](#free-software)
[![No telemetry](https://img.shields.io/badge/telemetry-none-f5a623?style=for-the-badge&labelColor=0d1117)](#privacy)

</div>

> [!NOTE]
> **The first public release is on its way.** Until it appears under
> [Releases](https://github.com/JayJJJPatel/resonant-releases/releases), there is nothing to download here yet.

---

## What is Resonant?

A music player for Android that puts YouTube Music, Spotify, your own music files, your Navidrome or
Jellyfin server and free lossless music from the Internet Archive in **one app**.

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

1. Open the [latest release](https://github.com/JayJJJPatel/resonant-releases/releases/latest) and
   download `Resonant-<version>.apk`.
2. Open it on your phone. Android asks once to allow "Install unknown apps" for your browser or
   Files app: allow it, then tap **Install**.
3. Optional: check the download. The release lists the APK's SHA-256 in `Resonant-<version>.apk.sha256`.

Needs Android 8.0 or newer.

## Updates

You only install once. When a new version is out, Resonant shows a notification: tap **Download**, and
it downloads in the background, even with the app closed. Then tap **Install**. Every update is checked
twice before it installs:

- The update file is signed with Resonant's own update key, and the app ignores anything else.
- The APK must carry the same signing key as the app you have.

You can turn the automatic check off in **Settings › About › Updates**.

---

## <a id="privacy"></a>Privacy

- No analytics, crash reporters or ad SDKs.
- The update check sends no version, device or account: every copy sends the same request to this page.
- Sign-ins for streaming services stay on your phone, encrypted.

## <a id="free-software"></a>Free software

Resonant is free software under the **GNU General Public License, version 3 or later**, built on
[BitChord](https://github.com/kushagrasinghx/BitChord) by Kushagra Singh. This repository holds release
files only. You are entitled to the exact source code of any release you received: the address to
write to is in the app, under **Settings › About › Licence**.

---

<sub>Resonant is an independent project. It is not affiliated with, endorsed by or connected to YouTube,
Google, Spotify, Apple or JioSaavn. YouTube Music and Spotify access is unofficial and can stop working
at any time; Resonant says so clearly when it does. Resonant never bypasses DRM or copy protection.</sub>
