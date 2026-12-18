// Tests de Resources/compat.js : node --test ios/Tests/
const test = require("node:test");
const assert = require("node:assert/strict");
const { lightDarkFallback } = require("../Resources/compat.js");

test("une variable light-dark donne une valeur claire et une valeur sombre", () => {
  const css = ":root{color-scheme:light dark;--bg:light-dark(#ffffff,#15100c);--amber:#e39a2d}";
  assert.equal(lightDarkFallback(css),
    ":root{--bg:#ffffff}@media (prefers-color-scheme: dark){:root{--bg:#15100c}}");
});

test("plusieurs variables, espaces tolérés", () => {
  const css = ":root{--ink: light-dark( #1d1612 , #f3ece2 );--line:light-dark(#ddd5ca,#3a2f26)}";
  assert.equal(lightDarkFallback(css),
    ":root{--ink:#1d1612;--line:#ddd5ca}@media (prefers-color-scheme: dark){:root{--ink:#f3ece2;--line:#3a2f26}}");
});

test("sans light-dark, rien à ajouter", () => {
  assert.equal(lightDarkFallback("body{margin:0}"), "");
});

test("la page Carbo a bien ses 8 couleurs converties", () => {
  const fs = require("node:fs");
  const page = fs.readFileSync(require("node:path").join(__dirname, "../../app/src/main/assets/index.html"), "utf8");
  const out = lightDarkFallback(page);
  assert.equal((out.match(/--[\w-]+:/g) || []).length, 16);
  assert.ok(!out.includes("light-dark"));
});
