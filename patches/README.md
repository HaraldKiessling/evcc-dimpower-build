# Zusätzliche Patches

Alle `*.patch`-Dateien in diesem Ordner werden vom Add-on-Workflow in
alphabetischer Reihenfolge per `git am --3way` auf den evcc-Stand angewendet,
bevor gebaut wird. So lassen sich noch **nicht gemergte** Upstream-PRs
mitbauen, z. B.:

```bash
curl -L https://github.com/evcc-io/evcc/pull/<NR>.patch -o patches/010-pr<NR>.patch
```

Aktuell leer: #27842 (Circuit `template: static`) und #36466
(§14a-Dimmung je Gerät) sind bereits in evcc-`master` enthalten. Der Workflow
prüft das bei jedem Build und bricht ab, falls sie im gebauten Stand fehlen.
