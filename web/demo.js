// The clock belongs to this demo frame. Preserve elapsed time for workouts.
const initialTheme =
  new URLSearchParams(location.search).get('theme') === 'light' ? 'light' : 'dark';
globalThis.__trainLibreTheme = initialTheme;
if (initialTheme === 'light') {
  document.documentElement.setAttribute('data-theme', 'light');
}
const applyDemoTheme = (theme) => {
  const normalized = theme === 'light' ? 'light' : 'dark';
  globalThis.__trainLibreTheme = normalized;
  document.documentElement.setAttribute('data-theme', normalized);
  if (typeof globalThis.__trainLibreSetTheme === 'function') {
    globalThis.__trainLibreSetTheme(normalized);
  }
};
window.addEventListener('message', (event) => {
  if (event.origin !== location.origin) return;
  if (event.data && event.data.type === 'trainlibre-theme') {
    applyDemoTheme(event.data.theme);
  }
});
const epoch = new Date(2026, 5, 1, 20, 15).getTime();
const start = performance.now();
Date.now = () => Math.floor(epoch + (performance.now() - start) % 13500000);
