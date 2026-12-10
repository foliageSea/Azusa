const menu = document.querySelector('.menu-toggle');
const nav = document.querySelector('#primary-nav');
const sectionLinks = [...nav.querySelectorAll('a')];

function closeMenu() {
  menu.setAttribute('aria-expanded', 'false');
}

menu.hidden = false;
menu.addEventListener('click', () => {
  menu.setAttribute('aria-expanded', String(menu.getAttribute('aria-expanded') !== 'true'));
});
nav.addEventListener('click', (event) => {
  const link = event.target.closest('a');
  if (!link || menu.getAttribute('aria-expanded') !== 'true') return;
  closeMenu();
  document.querySelector(link.hash)?.querySelector('h2')?.focus({ preventScroll: true });
});
document.addEventListener('keydown', (event) => {
  if (event.key !== 'Escape' || menu.getAttribute('aria-expanded') !== 'true') return;
  closeMenu();
  menu.focus();
});
document.addEventListener('click', (event) => {
  if (!nav.contains(event.target) && !menu.contains(event.target)) closeMenu();
});
matchMedia('(max-width: 560px)').addEventListener('change', closeMenu);

function updateLocation() {
  for (const link of sectionLinks) {
    if (link.hash === location.hash) link.setAttribute('aria-current', 'location');
    else link.removeAttribute('aria-current');
  }
}
window.addEventListener('hashchange', updateLocation);
updateLocation();

const releaseApp = 'https://github.com/foliageSea/Azusa/releases/download/';
const assets = {
  android: 'android-arm64-v8a.apk',
  macos: 'macos-arm64.dmg',
  windows: 'windows-x64-setup.exe',
  linux: 'linux-amd64.deb',
};

async function refreshDownloads() {
  try {
    const response = await fetch('https://api.github.com/repos/foliageSea/Azusa/releases/latest', {
      signal: AbortSignal.timeout(5000),
    });
    if (!response.ok) return;
    const release = await response.json();
    const version = /^v?(\d+\.\d+\.\d+)$/.exec(release.tag_name)?.[1];
    if (!version || !Array.isArray(release.assets)) return;

    const links = Object.entries(assets).map(([platform, suffix]) => {
      const name = 'Azusa-' + version + '-' + suffix;
      const url = releaseApp + release.tag_name + '/' + name;
      const matched = release.assets.some((asset) => asset.name === name && asset.browser_download_url === url);
      return matched ? [platform, url] : null;
    });
    // Keep the bundled version intact if this release is missing an installer.
    if (links.some((link) => link === null)) return;
    for (const [platform, url] of links) document.querySelector('[data-platform="' + platform + '"]').href = url;
    document.querySelector('#release-tag').textContent = release.tag_name;
  } catch {
    // The bundled links still work if the API is unavailable or rate-limited.
  }
}

refreshDownloads();
