// Assemble une page autonome pour les apps Mac et Android : dist/index.html, avec le moteur de l'emploi du temps inclus.
// Usage : node apps/assembler.mjs (depuis la racine du dépôt)
import { readFileSync, writeFileSync, mkdirSync } from "node:fs";

const IMPORT = 'import { renderWeek } from "./emploi-du-temps.widget/edt.js";';
const page = readFileSync("index.html", "utf8");
if (!page.includes(IMPORT)) throw new Error("Ligne d'import introuvable dans index.html : mets à jour apps/assembler.mjs.");
const edt = readFileSync("emploi-du-temps.widget/edt.js", "utf8").replace(/^export /gm, "");

mkdirSync("dist", { recursive: true });
writeFileSync("dist/index.html", page.replace(IMPORT, () => `const { renderWeek } = (() => {\n${edt}\nreturn { renderWeek };\n})();`));
console.log("dist/index.html prêt");
