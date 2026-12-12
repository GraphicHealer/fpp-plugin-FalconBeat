#!/bin/bash

# fpp-plugin-FalconBeat uninstall script.
# This runs BEFORE the plugin directory is deleted — stop the daemon and
# clean up everything we created outside the plugin directory.

. ${FPPDIR}/scripts/common

DATADIR="${MEDIADIR}/plugindata/fpp-plugin-FalconBeat"

# Stop the daemon if it is running — unconditional: a reinstall must not
# leave the OLD code running either. Reads the pidfile inside DATADIR
# before the guarded deletion below decides whether DATADIR goes away.
if [ -f "${DATADIR}/falconbeatd.pid" ]; then
    kill "$(cat "${DATADIR}/falconbeatd.pid")" 2>/dev/null || true
fi

# FPP runs uninstall+install on plugin reinstalls AND fpp core upgrades,
# exporting FPP_PLUGIN_REINSTALL=1 for the uninstall half. Deleting user
# state in that path wipes settings + the stored credential on every FPP
# update — only remove them on a true uninstall.
if [ "${FPP_PLUGIN_REINSTALL:-0}" != "1" ]; then
    # Socket, pidfile, status.json, secrets file — all ours
    rm -rf "${DATADIR}"

    # Our settings file under config/
    rm -f "${MEDIADIR}/config/plugin.fpp-plugin-FalconBeat"
else
    # Reinstall: drop only runtime state so the fresh daemon starts clean;
    # settings + secrets survive (audio/ extractions too — re-transcoding
    # is the expensive part of a rebuild) and the plugin comes back
    # configured.
    rm -f "${DATADIR}/falconbeatd.sock" "${DATADIR}/falconbeatd.port" \
          "${DATADIR}/falconbeatd.pid" "${DATADIR}/falconbeatd.lock" \
          "${DATADIR}/falconbeatd.spawn" "${DATADIR}/status.json" \
          2>/dev/null || true
fi

# The single plugin log is left for FPP to rotate/purge as usual.
