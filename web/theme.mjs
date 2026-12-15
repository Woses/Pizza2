try {
  const theme = localStorage.getItem('pizza2.web.theme');
  if (['light','dark'].includes(theme)) document.documentElement.dataset.theme = theme;
} catch {}
