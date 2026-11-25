#!/bin/sh
set -eu

mkdir -p /data

# HAOS: mit "map: addon_config:rw" liegt der beschreibbare Ordner unter /config.
DB=/data/evcc.db
if [ -d /config ] && [ -w /config ]; then
    DB=/config/evcc.db
fi

# Optionaler Seed: legt eine vorhandene EEBus-Identitaet beim ersten Start an.
if [ ! -s "$DB" ] && [ -f /etc/evcc.db.seed ]; then
    cp /etc/evcc.db.seed "$DB"
    echo "[run] evcc.db seeded from image"
fi

echo "[run] database: $DB"
exec /usr/local/bin/evcc --config /etc/evcc.yaml --database "$DB" --log info
