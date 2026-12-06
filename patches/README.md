# Zusätzliche Patches

Alle `*.patch`-Dateien in diesem Ordner werden vom Add-on-Workflow in
alphabetischer Reihenfolge per `git am --3way` auf den evcc-Stand angewendet,
bevor gebaut wird. So lassen sich noch **nicht gemergte** Upstream-PRs
mitbauen, z. B.:

```bash
curl -L https://github.com/evcc-io/evcc/pull/<NR>.patch -o patches/010-pr<NR>.patch
```

Aktuell enthalten (Stand 2026-12-07):

| Patch | Upstream-PR | Inhalt |
| --- | --- | --- |
| `010-eebus-start-offline.patch` | [evcc-io/evcc#36961](https://github.com/evcc-io/evcc/pull/36961), Commit `8b9ae4e` | EEBus-HEMS startet mit den Failsafe-Grenzen, wenn der Energy Guard (Steuerbox) beim Start fehlt, statt evcc mit FATAL anzuhalten (Fix für #32132) |
| `011-eebus-start-offline-review.patch` | dieselbe PR, Commit `ca432e2` | Review-Korrekturen: Offline-Start nur mit positivem Failsafe-Verbrauchslimit und laufendem Kontext, tabellengetriebener Test |

Quelle beider Patches ist der Branch `hems-eebus-start-offline` im Fork
`HaraldKiessling/evcc`. Neu erzeugen:

```bash
gh api -H "Accept: application/vnd.github.patch" repos/HaraldKiessling/evcc/commits/<SHA> > patches/0NN-name.patch
```

Wird die PR upstream gemergt, fallen die Patches weg (`git am` würde sonst an
bereits vorhandenem Code scheitern).

#27842 (Circuit `template: static`) und #36466 (§14a-Dimmung je Gerät) sind
bereits in evcc-`master` enthalten. Der Workflow prüft das bei jedem Build und
bricht ab, falls sie im gebauten Stand fehlen.
