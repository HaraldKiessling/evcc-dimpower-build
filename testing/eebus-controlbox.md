# Test: EEBus-HEMS-Start ohne Steuerbox (evcc-io/evcc#32132)

Ohne Fix bricht evcc ab, wenn die Steuerbox (Energy Guard) beim Start nicht innerhalb
von 90 s erreichbar ist: Fatal-Fehler, die ganze Anlage laeuft nicht, Neustart-Schleife.
Mit Fix (`patches/010-eebus-start-offline.patch`) startet evcc im Zustand "init" mit dem
Failsafe-Limit und uebernimmt spaeter die Limits der Steuerbox.

Der Test laeuft auf ha3 (preprod) ueber die vorhandenen Wege in
`HaraldKiessling/home-assistant-agent`, kein eigener Simulator-Build hier:

- Steuerbox-Simulator: Workflows 26 (Build) und 27 (Steuern, Modi `status`, `fehlt`,
  `release`, `evcc-logs`, `evcc-state`)
- evcc-Variante auf ha3: Workflow 20 (`evcc_variant: eigenbau`, Quelle `config/evcc/variants.yaml`)

| # | Ablauf | Erwartet mit Fix | Ohne Fix |
|---|---|---|---|
| A | Simulator gestoppt, evcc neu starten | nach 90 s `energy guard not connected- starting with failsafe limits`, danach `waiting for energy guard- applying failsafe limits`, Anlage laeuft | Fatal `failed configuring hems`, Neustart-Schleife |
| B | weiter wie A, 2 Minuten warten | `no limit from energy guard- releasing failsafe limits` | - |
| C | Simulator starten | Verbindung, Limit des Simulators wird uebernommen | - |
| D | Simulator laeuft, evcc neu starten | normaler Start ohne Warnung | wie mit Fix |
