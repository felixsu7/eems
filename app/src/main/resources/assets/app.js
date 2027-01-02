// TODO somehow remove this on non-dev mode.
let connectedOnce = false;
const es = new EventSource("/__reload");
es.addEventListener("init", () => {
  connectedOnce = true;
});
es.addEventListener("change", () => location.reload());
es.onerror = () => {
  if (connectedOnce && es.readyState === EventSource.CLOSED) {
    setTimeout(() => location.reload(), 1000);
  }
};
