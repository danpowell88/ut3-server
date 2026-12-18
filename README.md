# ut3-server

Docker runtime for an Unreal Tournament 3 dedicated server using the native **Linux 2.1 server** (`ut3-bin`, build 3808, e.g. LinuxGSM's `ut3-2.1-openspy-linux-i386` package, which includes the Titan pack and the OpenSpy server patch). The image is `i386/debian:bookworm-slim` with an unprivileged user and an entrypoint.

**Neither the server nor any game content is included.** Mount the server tree (`Binaries/`, `UTGame/`, `Engine/`) read-only at `/gamedata`. Configs, logs and caches go to `~/.Unreal Tournament 3` under `/ut3`, so the game tree is never written to.

- Runs as an unprivileged user and needs no capabilities.
- Since GameSpy shut down, servers are listed through **OpenSpy**. Each server needs its own OpenSpy profile (create it in an OpenSpy-patched UT3 client with "Create Profile") passed as `OPENSPY_LOGIN`/`OPENSPY_PASSWORD`. Without it the server still runs and players can join by IP.
- Preloads the same 64-bit-inode `readdir`/`stat` shim as the CoD images, as a precaution for the 32-bit binary.
- GitHub Actions builds `ghcr.io/danpowell88/ut3-server:latest` on every push and weekly.

```sh
docker run -d --name ut3 -p 7777:7777/udp -p 6500:6500/udp \
  -v /path/to/ut3-server:/gamedata:ro -v /path/to/ut3-data:/ut3 \
  --read-only --tmpfs /tmp --cap-drop=ALL --security-opt=no-new-privileges:true \
  ghcr.io/danpowell88/ut3-server:latest
```

| Variable | Default | Purpose |
|---|---|---|
| `PORT` / `QUERYPORT` | `7777` / `6500` | UDP game and query ports |
| `MAP` | `DM-Deck` | First map |
| `GAME` | `UTGame.UTDeathmatch` | e.g. `UTGame.UTTeamGame`, `UTGameContent.UTVehicleCTFGame_Content`, `UTGameContent.UTOnslaughtGame_Content` |
| `MAXPLAYERS` / `MINPLAYERS` | `16` / `4` | Slots; bots fill up to `MINPLAYERS` |
| `ADVERTISE` | `true` | Advertise to the master server |
| `OPENSPY_LOGIN` / `OPENSPY_PASSWORD` | | OpenSpy profile for the master list |
| `EXTRA_URL` | | Appended to the map URL, e.g. `?Mutator=UTGame.UTMutator_Instagib` |
| `EXTRA_ARGS` | | Extra command-line switches |
