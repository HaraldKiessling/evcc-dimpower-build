# evcc Eigenbau (master) – Home Assistant Add-on

Inoffizieller evcc-Build aus dem **neuesten Upstream-`master`**, mit der
kompletten evcc-Weboberfläche. Enthält u. a. Circuit `template: static`
(#27842), die §14a-Dimmung mit Restleistung je Gerät (#36466) und den
noch nicht gemergten Fix evcc-io/evcc#36961 (EEBus-HEMS startet ohne
Steuerbox mit den Failsafe-Grenzen statt mit FATAL).
**Kein** offizieller evcc-Release, kein evcc-Support.

## Oberfläche

- In der Home-Assistant-Seitenleiste unter **evcc** (Ingress), oder
- direkt unter `http://<homeassistant>:7070`.

## Konfiguration

Zwei Wege, beide funktionieren:

1. **Nur über die Oberfläche:** Keine `evcc.yaml` anlegen. evcc startet leer
   und wird in der Weboberfläche eingerichtet (Zähler, Wallbox/Wärmepumpe,
   Stromkreise inkl. `static`, §14a). Alles landet in der Datenbank.
2. **Mit `evcc.yaml`:** Datei unter `/addon_configs/<slug>/evcc.yaml` ablegen
   (im Add-on als `/config/evcc.yaml` sichtbar; Samba/SSH oder File-Editor).
   Vorlage: `evcc.yaml.example` im Repository.

Optionen:

| Option | Standard | Bedeutung |
| --- | --- | --- |
| `sqlite_file` | `/data/evcc.db` | Datenbank. Für eine bestehende DB (z. B. mit EEBus-Identität) die Datei nach `/addon_configs/<slug>/` kopieren und `/config/evcc.db` eintragen. |
| `config_file` | `/config/evcc.yaml` | Optional; fehlt die Datei, läuft evcc rein über die Oberfläche. |

## Hinweise

- Das Add-on nutzt das Host-Netz (EEBus, mDNS, SMA). Nicht gleichzeitig mit
  dem offiziellen evcc-Add-on starten (gleiche Ports, gleiche EEBus-SKI-Rolle).
- Start beim Booten ist ausgeschaltet (Testanlage). Bei Bedarf in den
  Add-on-Einstellungen „Beim Booten starten" aktivieren.
- Updates: neuer Build über GitHub Actions → in Home Assistant erscheint das
  Update wie bei jedem anderen Add-on.
