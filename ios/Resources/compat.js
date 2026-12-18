// Injecté par l'app iOS après le chargement de la page. Safari ne gère light-dark() qu'à partir
// d'iOS 17.5 : sur les versions plus anciennes, les variables CSS de la page écrites avec
// light-dark(clair, sombre) sont redéfinies par une règle claire et une règle @media sombre.
(function () {
  var RE = /(--[\w-]+)\s*:\s*light-dark\(\s*([^,()]+?)\s*,\s*([^,()]+?)\s*\)/g;

  function lightDarkFallback(css) {
    var light = [], dark = [], m;
    RE.lastIndex = 0;
    while ((m = RE.exec(css))) {
      light.push(m[1] + ":" + m[2]);
      dark.push(m[1] + ":" + m[3]);
    }
    if (!light.length) return "";
    return ":root{" + light.join(";") + "}@media (prefers-color-scheme: dark){:root{" + dark.join(";") + "}}";
  }

  if (typeof module !== "undefined" && module.exports) {
    module.exports = { lightDarkFallback: lightDarkFallback };
    return;
  }
  if (window.CSS && CSS.supports && CSS.supports("color", "light-dark(#000, #fff)")) return;
  var css = Array.prototype.map.call(document.querySelectorAll("style"), function (s) {
    return lightDarkFallback(s.textContent);
  }).join("");
  if (!css) return;
  var st = document.createElement("style");
  st.textContent = css;
  document.head.appendChild(st);
})();
