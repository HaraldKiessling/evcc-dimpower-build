# Test: EEBus-HEMS mit Controlbox-Simulator (ha3)

Ziel: evcc-Fix fuer evcc-io/evcc#32132 pruefen. Ohne Fix bricht evcc ab, wenn die
Steuerbox (Energy Guard) beim Start nicht innerhalb von 90 s erreichbar ist: Fatal-Fehler,
die ganze Anlage laeuft nicht, Neustart-Schleife. Mit Fix (`patches/010-eebus-start-offline.patch`)
startet evcc im Zustand "init" mit dem Failsafe-Limit und uebernimmt spaeter die Limits
der Steuerbox.

## Voraussetzungen

- Add-on-Image mit dem Patch auf ha3 (Version endet auf den neuen Build, im Log steht
  `patches= 010-eebus-start-offline.patch`).
- Eigene Test-Datenbank fuer das Add-on (Option `sqlite_file`), nicht die von ha1.
- Add-on "Advanced SSH & Web Terminal" mit abgeschaltetem Schutzmodus. Der Simulator
  muss im Host-Netz von ha3 laufen, weil evcc die Steuerbox nur per mDNS findet und mDNS
  nicht ueber Tailscale geht.

## 1. Simulator holen und Zertifikat festlegen

```bash
mkdir -p /root/controlbox && cd /root/controlbox
curl -L -o controlbox https://github.com/HaraldKiessling/evcc-dimpower-build/releases/download/controlbox/controlbox-linux-arm64
chmod +x controlbox
```

Ohne Zertifikat erzeugt der Simulator bei jedem Start ein neues und damit eine neue SKI.
Einmal starten (`./controlbox -port 4713`), die ausgegebenen Bloecke
`BEGIN CERTIFICATE` und `BEGIN EC PRIVATE KEY` als `cert.pem` und `key.pem` speichern,
mit Strg+C beenden. SKI des Simulators:

```bash
openssl x509 -in cert.pem -noout -ext subjectKeyIdentifier | tail -1 | tr -d ' :' | tr 'A-F' 'a-f'
```

Die SKI von evcc steht in der evcc-Oberflaeche unter Konfiguration > EEBus.

## 2. evcc konfigurieren (evcc.yaml im Add-on)

```yaml
hems:
  type: eebus
  ski: <SKI des Simulators>
  contractualConsumptionNominalMax: 30000
  failsafeConsumptionActivePowerLimit: 4200
  productionNominalMax: 10000
```

Port 4712 nutzt evcc, der Simulator bekommt 4713.

## 3. Testfaelle

| # | Ablauf | Erwartet mit Fix | Ohne Fix (Vergleich) |
|---|---|---|---|
| A | Simulator aus, evcc starten | nach 90 s Log `energy guard not connected- starting with failsafe limits`, danach `waiting for energy guard- applying failsafe limits`, Anlage laeuft, HEMS gedimmt auf 4200 W | Fatal `failed configuring hems`, Neustart nach Wartezeit |
| B | weiter wie A, 2 Minuten warten | `no limit from energy guard- releasing failsafe limits`, Status autonomous, kein Limit | - |
| C | Simulator starten: `./controlbox -port 4713 -certpath cert.pem -keypath key.pem -remoteski <evcc-SKI>` | Verbindung, nach 5 s schreibt der Simulator 100 W fuer 1 h, evcc meldet `activating consumption limit`, Dimmung aktiv | - |
| D | Simulator laeuft, evcc neu starten | normaler Start ohne Warnung, Limit wie in C | wie mit Fix |
| E | Simulator waehrend C beenden | nach 2 min Heartbeat-Verlust: `missing heartbeat- entering failsafe mode`, 4200 W | wie mit Fix |

Fuer den PR reichen die Logzeilen aus A bis C (Log-Level `eebus: debug`).
