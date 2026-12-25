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
    frame.title = 'Train Libre · Demo';
    frame.allow = 'camera none; microphone none; geolocation none';
    frame.addEventListener('load', syncFrameTheme);
    frame.src = './demo/?lang=' + encodeURIComponent(language) + '&theme=' + currentTheme() + '&frame=ios' + '&v=20261224-5';
    device.replaceChildren(frame);
    syncScale();
  };
  const openDemo = () => {
    if (panel.open) return;
    panel.showModal();
    launch();
  };
  document.querySelector('#try-app').addEventListener('click', openDemo);
  if (new URLSearchParams(location.search).get('demo') === '1') {
    if (document.readyState === 'loading') {
      document.addEventListener('DOMContentLoaded', openDemo, { once: true });
    } else {
      openDemo();
    }
  }
  panel.querySelector('[data-reset]').addEventListener('click', launch);
  panel.querySelector('[data-close]').addEventListener('click', () => panel.close());
  panel.addEventListener('close', () => {
    device.replaceChildren();
    const url = new URL(location.href);
    if (url.searchParams.get('demo') === '1') {
      url.searchParams.delete('demo');
      history.replaceState(history.state, '', url);
    }
  });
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
