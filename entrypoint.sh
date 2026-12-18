#!/bin/sh
# Run the native ut3-bin from the read-only /gamedata; configs, logs and caches go to $HOME/.ut3 (/ut3).
set -eu
[ -x /gamedata/Binaries/ut3-bin ] || { echo "Mount the UT3 2.1 Linux server tree (Binaries/ut3-bin, UTGame/, Engine/) at /gamedata." >&2; exit 1; }
URL="${MAP}?Game=${GAME}?bIsDedicated=true?bIsLanMatch=false?bUsesStats=false?bShouldAdvertise=${ADVERTISE}?PureServer=1?bAllowJoinInProgress=true?MaxPlayers=${MAXPLAYERS}?MinNetPlayers=${MINPLAYERS}${EXTRA_URL}"
set -- server "$URL" -port="$PORT" -queryport="$QUERYPORT" -unattended
# An OpenSpy profile (created in a patched UT3 client) is needed to be listed on the OpenSpy master.
[ -n "$OPENSPY_LOGIN" ] && set -- "$@" -login="$OPENSPY_LOGIN" -password="$OPENSPY_PASSWORD"
cd /gamedata/Binaries
# PhysX and the Steam stubs ship next to the binary (the stock ut3 launcher script sets this too).
export LD_LIBRARY_PATH=/gamedata/Binaries${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
exec ./ut3-bin "$@" ${EXTRA_ARGS}
