# evcc-dimpower-build — evcc-Eigenbau (Upstream-master, inoffiziell)

> **Hinweis:** Dieser Eigenbau ist **kein** offizieller evcc-Release und **kein**
> §14a-Konformitätsnachweis. Er wird lokal für Testanlagen (ha1/ha3) gebaut und
> verteilt. Kein Supportfall für evcc.

Öffentliches, unverändertes Binary aus **evcc Upstream-`master`** (Commit
`5f2d082`), gebaut für `linux/arm64` (Raspberry Pi / HAOS aarch64). Der Stand
enthält **beide** benötigten Features:

| Feature | PR | Inhalt |
| --- | --- | --- |
| Circuit `template: static` | [#27842](https://github.com/evcc-io/evcc/pull/27842) | statischer Stromkreis mit `maxcurrent`/`maxpower` (17-kW-Lastbegrenzung) |
| §14a-Dimmung „residual power per device" | [#36466](https://github.com/evcc-io/evcc/pull/36466) | konfigurierbare Restleistung je dimmbarem Gerät (`dimpower`) |

## Download

Release [`v0.321.0-eigenbuild-master-5f2d082`](https://github.com/HaraldKiessling/evcc-dimpower-build/releases/tag/v0.321.0-eigenbuild-master-5f2d082):

| Datei | Inhalt |
| --- | --- |
| `evcc` | Binary, `linux/arm64` |
| `evcc.sha256` | SHA256-Prüfsumme |
| `build-info.txt` | Quelle, Commit, Größe, Bauzeit |
| `LICENSE` | MIT-Lizenztext (evcc.io) |
| `NOTICE.md` | Herkunft und Lizenz |

```bash
curl -LO https://github.com/HaraldKiessling/evcc-dimpower-build/releases/download/v0.321.0-eigenbuild-master-5f2d082/evcc
curl -LO https://github.com/HaraldKiessling/evcc-dimpower-build/releases/download/v0.321.0-eigenbuild-master-5f2d082/evcc.sha256
sha256sum -c evcc.sha256
```

## Provenienz

| Feld | Wert |
| --- | --- |
| Quelle | evcc Upstream `master` (unverändert) |
| Commit | `5f2d082a3f7123ef017e58cf326994cdcfe0a0c0` |
| Enthaltene PRs | #27842 (Circuit `template: static`), #36466 (§14a-Dimmung) |
| Gebaut | GitHub Actions, dieses Repo (siehe `build-info.txt`) |
| Ziel | `linux/arm64` (Raspberry Pi / HAOS aarch64) |
| SHA256 | `35721e863f47cb15644e597115356d4a7c92e45d204d2d4dfb3cf42993d6ae7d` |

Der Build läuft über den Workflow [`.github/workflows/build.yml`](.github/workflows/build.yml)
in diesem Repository: evcc-`master` wird mit der eigenen Docker-Buildkette von evcc
(UI + `make assets` + `patch-asn1` + `go build -tags=release`) für `linux/arm64`
gebaut, **ohne lokale Patches** am Quelltext.

## Was dieser Build kann

- **Circuit `template: static`** für die 17-kW-Lastbegrenzung (`maxpower`/`maxcurrent`)
- **§14a-Dimmung je Gerät** (`dimpower`, Restleistung im gedimmten Zustand)
- Summenprüfung: übersteigt die Summe der Restleistungen das HEMS-Limit, dimmt
  evcc **alle** Geräte auf 0 W (bewusstes Fail-Safe, kein Bug)
- EEBus-LPC über `hems.type: eebus` (inkl. `patch-asn1` für Elli-Zertifikate)

## Was dieser Build nicht ist

- **kein offizieller evcc-Release** (kein evcc-Support)
- **kein Nachweis der §14a-Konformität** (4,2 kW / 7,56 kW, Wallbox, Failsafe)

## Installation (HAOS, lokales Add-on)

1. `addon/` auf das HAOS-Gerät kopieren, z. B. nach `/addons/evcc-dimpower/`
   (SSH-Add-on). Das Binary `evcc` aus dem Release dorthin legen.
2. `addon/evcc.yaml.example` nach `addon/evcc.yaml` kopieren und anpassen.
   Für die 17-kW-Lastbegrenzung einen statischen Stromkreis anlegen:
   ```yaml
   circuits:
     - name: "Hausanschluss"
       type: template
       template: static
       maxpower: 17000
   ```
3. Add-on-Store neu laden, Add-on installieren, starten.
4. Prüfen: `http://<host>:7070/api/state` → `circuits`, `hems.dimmed`,
   `loadpoints[].dimmed`.

## Reproduzieren

```bash
git clone https://github.com/evcc-io/evcc.git
cd evcc
git checkout 5f2d082a3f7123ef017e58cf326994cdcfe0a0c0
docker buildx build --platform linux/arm64 --target builder \
  --output type=local,dest=./out --provenance=false .
sha256sum out/build/evcc
```

Der Workflow `.github/workflows/build.yml` macht genau das und lädt das Binary
als Release-Asset hoch.

## Lizenz

evcc steht unter der **MIT-Lizenz**, Copyright (c) evcc.io (andig, naltatis,
premultiply). Der vollständige Lizenztext liegt als [`LICENSE`](LICENSE) bei und
wird mit jeder Weitergabe des Binaries mitgeliefert. Das Binary ist unverändert
aus dem genannten Commit gebaut; Änderungen an diesem Repository betreffen nur
Dokumentation, Verpackung und den Build-Workflow.

Dieses Repository steht ebenfalls unter der MIT-Lizenz.
