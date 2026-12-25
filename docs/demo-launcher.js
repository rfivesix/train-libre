(() => {
  const panel = document.querySelector('#app-demo');
  const device = panel.querySelector('.demo-device');
  const currentTheme = () =>
    document.documentElement.getAttribute('data-theme') === 'light' ? 'light' : 'dark';
  const syncScale = () => {
    if (device.clientWidth > 0) {
      device.style.setProperty('--demo-scale', device.clientWidth / 444);
    }
  };
  const syncFrameTheme = () => {
    const frame = device.querySelector('iframe');
    if (frame && frame.contentWindow) {
      const targetOrigin = location.origin === 'null' ? '*' : location.origin;
      frame.contentWindow.postMessage(
        { type: 'trainlibre-theme', theme: currentTheme() },
        targetOrigin
      );
    }
  };
  const launch = () => {
    const frame = document.createElement('iframe');
    const language = (document.documentElement.lang || 'en').split('-')[0];
    const isFramed = window.matchMedia('(min-width: 601px)').matches;
    frame.title = 'Train Libre · Demo';
    frame.allow = 'camera none; microphone none; geolocation none';
    frame.addEventListener('load', syncFrameTheme);
    frame.src = './demo/?lang=' + encodeURIComponent(language) + '&theme=' + currentTheme() + (isFramed ? '&frame=ios' : '') + '&v=20261224-5';
    device.replaceChildren(frame);
    syncScale();
  };
  document.querySelector('#try-app').addEventListener('click', () => {
    if (!panel.open) panel.showModal();
    launch();
  });
  panel.querySelector('[data-reset]').addEventListener('click', launch);
  panel.querySelector('[data-close]').addEventListener('click', () => panel.close());
  panel.addEventListener('close', () => device.replaceChildren());
  panel.addEventListener('click', event => {
    if (event.target === panel) panel.close();
  });
  // Keep the live demo's theme synchronized when toggled from the demo bar or site header.
  new MutationObserver(syncFrameTheme).observe(document.documentElement, {
    attributes: true,
    attributeFilter: ['data-theme'],
  });
  // Keep the Flutter viewport phone-sized even in a short desktop window.
  new ResizeObserver(syncScale).observe(device);
})();
