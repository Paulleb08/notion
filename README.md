# Carnet

App de notes (devoirs, évals, courses, projets pro/perso) avec emploi du temps : **Carnet.dmg** pour le Mac, **Carnet.apk** pour Android, plus un widget Übersicht pour le bureau du Mac.

Ce dépôt est **public** et ne contient aucune donnée : les notes (`notes.json`) et l'emploi du temps (`edt.json`) vivent dans le dépôt privé `Paulleb08/notes-prive`, lus et écrits avec un jeton GitHub gardé dans l'app. Mac et téléphone partagent donc les mêmes notes.

## Télécharger

- Mac : https://github.com/Paulleb08/notion/releases/download/carnet/Carnet.dmg
- Android : https://github.com/Paulleb08/notion/releases/download/carnet/Carnet.apk

Les deux sont recompilés à chaque push par `.github/workflows/apps.yml`.

## Mise en route

1. Crée le dépôt privé `notes-prive` (coche « Add a README »), puis dépose-y `edt.json` (Add file → Upload files).
2. Crée un jeton *fine-grained* : Settings → Developer settings → Fine-grained tokens. Accès : uniquement `notes-prive`. Permission : **Contents : Read and write**.
3. Ouvre l'app et colle le jeton (une fois par appareil).

## Widget pour le bureau du Mac

Installe [Übersicht](https://tracesof.net/uebersicht/), copie ton jeton, puis :

```bash
mkdir -p ~/.config && pbpaste > ~/.config/edt-token && chmod 600 ~/.config/edt-token
```

```bash
d="$HOME/Library/Application Support/Übersicht/widgets/emploi-du-temps.widget" && u=https://raw.githubusercontent.com/Paulleb08/notion/refs/heads/claude/admiring-allen-9k3egq/emploi-du-temps.widget && mkdir -p "$d" && curl -fsSL -o "$d/index.jsx" "$u/index.jsx" && curl -fsSL -o "$d/edt.js" "$u/edt.js"
```

Le widget affiche la semaine en cours (le week-end, la suivante) et un trait à l'heure du Mac, rafraîchis chaque minute.

## Code

- `index.html` : l'interface (aussi utilisable comme site).
- `emploi-du-temps.widget/edt.js` : rendu de l'emploi du temps, partagé par l'interface et le widget.
- `apps/assembler.mjs` : produit `dist/index.html`, la page autonome embarquée dans les apps.
- `apps/mac/` : app Swift (WKWebView). `apps/android/` : app Java (WebView), compilée sans Gradle.

## Format des données

- `notes.json` : `[{ "id", "text", "cat": "devoir|eval|courses|pro|perso|", "due": "AAAA-MM-JJ"|null, "done", "created" }]`
- `edt.json` : `[["AAAA-MM-JJ", "HH:MM", "HH:MM", "MATIERE", "TD|TP|Projet|Test", "salle"]]`

Test du rendu : `node emploi-du-temps.widget/edt.test.mjs`
