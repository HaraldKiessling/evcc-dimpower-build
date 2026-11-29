# evcc-dimpower-build — §14a/LPC-Testbuild (inoffiziell)

> ⚠️ **DEPRECATED (2026-11-29):** Die §14a-Dimmung („configurable residual power per device“, PR [#36466](https://github.com/evcc-io/evcc/pull/36466)) wurde am 29.11.2026 in evcc ‘master’ gemergt. Dieser Eigenbau ist obsolet, sobald der erste offizielle evcc-Release mit dem Feature erscheint. Bis dahin nur als Übergang für ha1; keine Weiterentwicklung.

Öffentliches, unverändertes Binary eines **offenen evcc-Pull-Requests** für die
§14a-Dimmung mit konfigurierbarer Restleistung je Gerät. Kein offizieller
evcc-Release, kein Supportfall für evcc, kein Produktiv-Nachweis.

## Download

Release [`pr36466-592d178`](https://github.com/HaraldKiessling/evcc-dimpower-build/releases/tag/pr36466-592d178):

| Datei | Inhalt |
| --- | --- |
| `evcc` | Binary, `linux/arm64`, 82.706.592 Bytes |
| `evcc.sha256` | SHA256-Prüfsumme |
| `build-info.txt` | PR-Nummer, Commit, Bauzeit |
| `LICENSE` | MIT-Lizenztext (evcc.io) |

```bash
curl -LO https://github.com/HaraldKiessling/evcc-dimpower-build/releases/download/pr36466-592d178/evcc
curl -LO https://github.com/HaraldKiessling/evcc-dimpower-build/releases/download/pr36466-592d178/evcc.sha256
sha256sum -c evcc.sha256
```

## Provenienz

| Feld | Wert |
| --- | --- |
| Quelle | evcc Pull Request [#36466](https://github.com/evcc-io/evcc/pull/36466), Head-Commit |
| Commit | `592d178790f822f258f5271e98a8c4068775dba5` („Dimming: address review feedback") |
| Gebaut | 2026-11-22T23:13:25Z |
| Ziel | `linux/arm64` (Raspberry Pi / HAOS aarch64) |
| SHA256 | `42ee8a37fa5c8d164a5a45c14a4ceb5e0b302805201faf27f7dd50213c377ca3` |

Der Build lief aus dem PR-Head **ohne lokale Patches** über die
GitHub-Actions-Pipeline des privaten `home-assistant-agent`-Repos
(Workflow „28 - evcc PR-Build (arm64)"). `build-info.txt` ist der Original-Beleg
aus diesem Lauf.

## Was dieser Build kann

- EEBus-LPC-Wert als **Zahl** statt Bool (`Dim(bool, float64)`)
- `dimpower` je dimmbarem Gerät (Restleistung im gedimmten Zustand)
- Summenprüfung: übersteigt die Summe der Restleistungen das HEMS-Limit,
  dimmt evcc **alle** Geräte auf 0 W (bewusstes Fail-Safe, kein Bug)
- Belegt: 1000-W-Limit an einer Vaillant-WP über VR 940f, kein 0-W-Absturz
  (Lauf 45534951224 im privaten Repo)

## Was dieser Build nicht ist

- **kein offizieller evcc-Release**
- **kein Nachweis der §14a-Konformität** (4,2 kW / 7,56 kW, Wallbox, Failsafe)
- nicht identisch mit dem aktuellen PR-Head (`4825a43`, 2026-11-24) — dieser
  Build ist der Stand, mit dem die Messungen belegt wurden

## Installation (HAOS, lokales Add-on)

1. `addon/` auf das HAOS-Gerät kopieren, z. B. nach `/addons/evcc-dimpower/`
   (SSH-Add-on). Die Binary `evcc` dorthin legen.
2. `addon/evcc.yaml.example` nach `addon/evcc.yaml` kopieren und anpassen:
   `network`, `site`, `meters`, `chargers`, `loadpoints`, `hems`. Für EEBus
   `hems.type: eebus` mit der SKI der Steuerbox bzw. des Simulators; auf der
   WP-Seite einen `eebus-ohpcf-wolfvaillant`-Charger mit `dimpower` anlegen.
3. Add-on-Store neu laden, Add-on installieren, starten.
4. Prüfen: `http://<host>:7070/api/state` → `eebus.status`, `hems.dimmed`,
   `loadpoints[].dimmed`.
5. Erfolgszeile im Log: `[lp-1] INFO §14a dim: true (1000W)`.

## Reproduzieren

```bash
git clone https://github.com/evcc-io/evcc.git
cd evcc
git fetch origin 592d178790f822f258f5271e98a8c4068775dba5
git checkout 592d178790f822f258f5271e98a8c4068775dba5
docker buildx build --platform linux/arm64 --target builder \
  --output type=local,dest=./out --provenance=false .
sha256sum out/build/evcc   # muss 42ee8a37… ergeben
```

## Lizenz

evcc steht unter der **MIT-Lizenz**, Copyright (c) evcc.io (andig, naltatis,
premultiply). Der vollständige Lizenztext liegt als [`LICENSE`](LICENSE) bei und
wird mit jeder Weitergabe des Binaries mitgeliefert. Das Binary ist unverändert
aus dem genannten Commit gebaut; Änderungen an diesem Repository betreffen nur
Dokumentation und Verpackung.

Dieses Repository steht ebenfalls unter der MIT-Lizenz.
