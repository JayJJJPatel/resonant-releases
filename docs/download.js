// Resonant download page. Points the buttons at the newest release and marks the card for this device.
// The page already links the files of a known release, so without the GitHub API (offline, rate limit, no
// JavaScript) every button still works; this only moves them to a newer release when there is one.
"use strict";

const REPO = "JayJJJPatel/resonant-releases";
const LATEST_RELEASE_API = `https://api.github.com/repos/${REPO}/releases/latest`;
const DOWNLOAD_PREFIX = `https://github.com/${REPO}/releases/download/`;
const API_TIMEOUT_MS = 8000;

// Release file names, as scripts/release.sh writes them. The .sha256 files never match.
const FILES = {
  phone: /^Resonant-\d[^/]*\.apk$/,
  tv: /^Resonant-TV-\d[^/]*\.apk$/,
  linux: /^Resonant-Linux-\d[^/]*-amd64\.deb$/,
  appimage: /^Resonant-Linux-\d[^/]*-x86_64\.AppImage$/,
  windows: /^Resonant-Windows-\d[^/]*-x64\.msi$/,
};

function deviceKind() {
  const agent = navigator.userAgent;
  if (/Android/i.test(agent)) return /\bTV\b|AFT|BRAVIA|GoogleTV|SMART-TV/i.test(agent) ? "tv" : "phone";
  if (/Windows/i.test(agent)) return "windows";
  if (/Linux/i.test(agent) && !/CrOS/.test(agent)) return "linux";
  return null;
}

function markThisDevice() {
  const kind = deviceKind();
  const card = kind && document.getElementById(`card-${kind}`);
  if (!card) return;
  card.classList.add("suggested");
  card.querySelector(".for-device").hidden = false;
}

function setText(id, text) {
  const element = document.getElementById(id);
  if (element) element.textContent = text;
}

function megabytes(bytes) {
  return `${Math.round(bytes / 1e6)} MB`;
}

function showFile(kind, asset) {
  document.getElementById(`link-${kind}`).href = asset.browser_download_url;
  setText(`size-${kind}`, megabytes(asset.size));
  const sha = /^sha256:([0-9a-f]{64})$/.exec(asset.digest || "");
  const shaCode = document.getElementById(`sha-${kind}`);
  shaCode.textContent = sha ? sha[1] : "";
  shaCode.closest("details").hidden = !sha;
  if (kind === "linux") setText("file-linux", asset.name);
  if (kind === "appimage") document.getElementById("appimage").hidden = false;
}

function showRelease(release) {
  const tag = String(release.tag_name || "");
  if (!/^v\d+\.\d+\.\d+$/.test(tag)) return;
  const assets = Array.isArray(release.assets) ? release.assets : [];
  let shown = 0;
  for (const [kind, pattern] of Object.entries(FILES)) {
    const asset = assets.find((candidate) => pattern.test(candidate.name));
    if (!asset || asset.browser_download_url !== `${DOWNLOAD_PREFIX}${tag}/${asset.name}`) continue;
    showFile(kind, asset);
    shown += 1;
  }
  if (shown === 0) return;
  setText("version", tag.slice(1));
  const published = new Date(release.published_at);
  if (!Number.isNaN(published.getTime())) {
    setText("date", published.toLocaleDateString("en-GB", { day: "numeric", month: "long", year: "numeric" }));
  }
}

async function loadLatestRelease() {
  const signal = typeof AbortSignal.timeout === "function" ? AbortSignal.timeout(API_TIMEOUT_MS) : undefined;
  const response = await fetch(LATEST_RELEASE_API, { headers: { Accept: "application/vnd.github+json" }, signal });
  if (response.ok) showRelease(await response.json());
}

markThisDevice();
loadLatestRelease().catch(() => {
  // The links already in the page stay; they point at a real release.
});
