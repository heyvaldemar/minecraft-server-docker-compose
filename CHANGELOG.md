# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

_(no unreleased changes yet)_

## [1.9.11] - 2026-12-30

### Changed

- **`itzg/minecraft-server:2026.12.1` moved to `itzg/minecraft-server:2026.12.2`.** The freshness check reported the lag; the deploy job booted the stack on the new image before this landed.

### Fixed

- **`tools/plugins-for-version.sh` asked about a version the server would not run.** With no argument it took Mojang's newest release, while the image installs the newest version Paper has a stable build for. The scheduled check went red for 26.4.1. `LATEST` is now resolved from Paper's stable builds; an explicit version and other server types behave as before, and an unanswered Paper API is exit `2`.

## [1.9.10] - 2026-12-26

### Changed

- **`itzg/mc-backup:2026.12.3` moved to `itzg/mc-backup:2026.12.4`.** The freshness check reported the lag; the deploy job booted the stack on the new image before this landed.

## [1.9.9] - 2026-12-23

### Changed

- **`itzg/minecraft-server:2026.12.0` moved to `itzg/minecraft-server:2026.12.1`.** The freshness check reported the lag; the deploy job booted the stack on the new image before this landed.

## [1.9.8] - 2026-12-17

### Changed

- **`itzg/mc-backup:2026.12.2` moved to `itzg/mc-backup:2026.12.3`.** The freshness check reported the lag; the deploy job booted the stack on the new image before this landed.

## [1.9.7] - 2026-12-11

### Changed

- **`itzg/mc-backup:2026.12.1` moved to `itzg/mc-backup:2026.12.2`.** The freshness check reported the lag; the deploy job booted the stack on the new image before this landed.

## [1.9.6] - 2026-12-08

### Changed

- **`itzg/minecraft-server:2026.11.1` moved to `itzg/minecraft-server:2026.12.0`.** The freshness check reported the lag; the deploy job booted the stack on the new image before this landed.

## [1.9.5] - 2026-12-07

### Changed

- **`itzg/mc-backup:2026.12.0` moved to `itzg/mc-backup:2026.12.1`.** The freshness check reported the lag; the deploy job booted the stack on the new image before this landed.

## [1.9.4] - 2026-12-03

### Changed

- **`itzg/mc-backup:2026.11.2` moved to `itzg/mc-backup:2026.12.0`.** The freshness check reported the lag; the deploy job booted the stack on the new image before this landed.

## [1.9.3] - 2026-11-24

### Changed

- **`itzg/mc-backup:2026.11.1` moved to `itzg/mc-backup:2026.11.2`.** The freshness check reported the lag; the deploy job booted the stack on the new image before this landed.

## [1.9.2] - 2026-11-24

### Changed

- **`itzg/minecraft-server:2026.11.0` moved to `itzg/minecraft-server:2026.11.1`.** The freshness check reported the lag; the deploy job booted the stack on the new image before this landed.

### Fixed

- **The secret probe no longer counts a place of blank lines as read.** `collect()` checked that each place (compose logs, command lines, the host's `ps`) was not empty with `-s`, which a file of nothing but line ends passes: a process with an empty command line still ends its line. It now needs one line with something in it, or the probe fails, naming the place. CI only; nothing a deployment runs changes.
- **The secret probe no longer fails when a process ends while it reads the container.** `tests/secret-probe.sh` read each process's command line in a loop that ended on the status of its last test, so a short-lived process last in glob order and gone by the read failed the whole container as unreadable, while an unreadable process anywhere else passed. Now a process gone by the read is not counted, every process still there must be read, and a container that cannot be entered or has nothing to read still fails. Found on the HumanitZ template, where it turned a digest refresh red; against a container starting processes in a loop the old loop failed 170 of 200 reads there and the new one none ([heyvaldemar/humanitz-server-docker-compose#3](https://github.com/heyvaldemar/humanitz-server-docker-compose/pull/3)). CI only; nothing a deployment runs changes.

## [1.9.1] - 2026-11-19

### Changed

- **`itzg/mc-backup:2026.11.0` moved to `itzg/mc-backup:2026.11.1`.** The freshness check reported the lag; the deploy job booted the stack on the new image before this landed.

## [1.9.0] - 2026-11-14

### Added

- **CI looks for the RCON password everywhere it could leak to.** `tests/secret-probe.sh` gives it a value of its own and fails on it in `docker compose logs` of the server and the backup sidecar, the server's `logs/latest.log`, any command line in either container or the host's `ps`, after the first start, for the whole first backup (the sidecar asks the server over RCON to flush before it archives) and after a restart; it names the place, never the value. It found nothing ([run 43621196349](https://github.com/heyvaldemar/minecraft-server-docker-compose/actions/runs/43621196349)). The CI step that wrote the password into `.env` no longer computes it inline.
- **A stop is measured.** `tests/clean-stop.sh` stops the server and needs its last save line: in under a second, exit 0, no SIGKILL, and Paper's "Saved … in world 'minecraft:the_end'".

### Fixed

- **A stop is given the time the server's own runner waits for its save.** On SIGTERM, `mc-server-runner` sends `stop` over RCON and waits up to 60 seconds for the worlds to be written (`--stop-duration 60s` on its command line), but the compose file set no grace period, and Docker's default is 10 seconds, after which it kills the server with SIGKILL, mid-save on a world that takes longer. `stop_grace_period` is now 60 seconds, `MINECRAFT_SERVER_STOP_GRACE_PERIOD` in `.env` to change it.

- **An index pushed again over the same build is no longer reported as drift.** The daily pin check compared each pin with the digest the tag's index has now and failed on any difference, so a publisher re-pushing the index over the very same images (a platform added, an attestation rewritten) turned it red for an image nobody rebuilt, and no pin would ever move to turn it green. It now also compares the linux/amd64 build under both digests, the one CI runs and proves: the same build passes with a notice naming both digests, a new build fails as drift exactly as before, and a build that cannot be read still fails.

## [1.8.1] - 2026-11-09

### Changed

- **`itzg/minecraft-server:2026.10.1` moved to `itzg/minecraft-server:2026.11.0`.** The freshness check reported the lag; the deploy job booted the stack on the new image before this landed.

## [1.8.0] - 2026-11-09

### Changed

- **The health check is written out, and proven against a frozen server.** The stack relied on the image's built-in `mc-health`. The compose file now carries its own: `mc-monitor status` from inside the container, a Server List Ping that is healthy only on the server's status reply, 5-second timeout inside Docker's 10, every 30 seconds, three misses allowed, and a start period of `MINECRAFT_SERVER_START_PERIOD` (default 5m) for the first download and world generation. It skips the `mc-health` wrapper, which reads `/data/.mc-health.env` from the world directory and reports a stopped JVM healthy whenever `ENABLE_AUTOPAUSE` is on. Deployment Verification now starts the server alone and requires the shipped check red before the JVM listens, and at the end stops every process that owns TCP 25565 with SIGSTOP (`tests/fixtures/port-owner.sh`, by the socket, never by a name): the JVM stays in the process table, the check must fail within its timeout, and after SIGCONT it must pass again. It asks from inside the container: it does not prove the port is published on the host or open in a firewall; the README says so.
## [1.7.8] - 2026-11-06

### Changed

- **`itzg/mc-backup:2026.10.3` moved to `itzg/mc-backup:2026.11.0`.** The freshness check reported the lag; the deploy job booted the stack on the new image before this landed.
- **What to do when a plugin's download host is down**, in the README. On 2026-10-30 `download.geysermc.org` served an untrusted certificate and, on the server this template comes from, every world restarted in a loop for about seven minutes. Deleting the URL from `MINECRAFT_SERVER_PLUGINS` also deletes the jar it installed; listing a local copy by container path is what held.

## [1.7.7] - 2026-10-31

### Changed

- **`itzg/mc-backup:2026.10.2` moved to `itzg/mc-backup:2026.10.3`.** The freshness check reported the lag; the deploy job booted the stack on the new image before this landed.

## [1.7.6] - 2026-10-27

### Changed

- **The README says to size the heap to how much the world is played.** The image passes `MINECRAFT_SERVER_MEMORY` as both `-Xms` and `-Xmx`, so the whole heap is committed at start and never given back, and with Aikar's flags every page of it is touched before the first tick. On the server this template comes from, four worlds nobody had entered in three months went from 2G to 1G and their containers from 2.7 to 1.5 GiB, still at 20.0 ticks per second; the lobby has always run on 1G. Documentation only: no default changes.

## [1.7.5] - 2026-10-27

### Fixed

- **The server's memory limit was the size of its heap.** Since 1.2.0 `MINECRAFT_SERVER_MEMORY_LIMIT` defaulted to 2g, and `MINECRAFT_SERVER_MEMORY` gives the JVM a 2G heap (the image sets both `-Xms` and `-Xmx` from it). The JVM keeps memory outside its heap, the kernel counts all of it, and the image's documentation asks for a quarter more on the container than the heap; a busy server filling its heap would be OOM-killed, which stops it without a save. CI did not see it: an empty world never fills a 2G heap. The limit now defaults to 2560m. If you change the heap in `.env`, change the limit with it; a limit you already set there is untouched.

### Changed

- **`itzg/mc-backup:2026.10.1` moved to `itzg/mc-backup:2026.10.2`.** The freshness check reported the lag; the deploy job booted the stack on the new image before this landed.

## [1.7.4] - 2026-10-26

### Changed

- **`itzg/minecraft-server:2026.10.0` moved to `itzg/minecraft-server:2026.10.1`.** The freshness check reported the lag; the deploy job booted the stack on the new image before this landed.

## [1.7.3] - 2026-10-17

### Changed

- **`itzg/mc-backup:2026.10.0` moved to `itzg/mc-backup:2026.10.1`.** The freshness check reported the lag; the deploy job booted the stack on the new image before this landed.

## [1.7.2] - 2026-10-13

### Changed

- **`itzg/mc-backup:2026.9.3` moved to `itzg/mc-backup:2026.10.0`.** The freshness check reported the lag; the deploy job booted the stack on the new image before this landed.

## [1.7.1] - 2026-10-11

### Added

- **CI fails on an anonymous volume.** A `VOLUME` an image declares and no mount covers becomes an anonymous volume: never backed up, and replaced by an empty one on `down`/`up`. The deployment verification now inspects every container it starts and fails on one, unless `.github/anonymous-volumes` lists it with the reason. GLPI's data lived in exactly such a volume from 2026-08-31 to 2026-10-11.

### Changed

- **`itzg/minecraft-server:2026.9.2` moved to `itzg/minecraft-server:2026.10.0`.** The freshness check reported the lag; the deploy job booted the stack on the new image before this landed.

## [1.7.0] - 2026-10-05

### Added

- **Backups can run on the clock.** `CRON_SCHEDULE` in `.env` (for example `0 4 * * *`, read in `MINECRAFT_SERVER_SERVER_TIMEZONE`)
  pins the backup window; without it the interval counts from the sidecar's start, so the window lands wherever the last restart put
  it. The variable is passed through only when set, because mc-backup switches to cron on it merely existing. CI runs a second
  sidecar from the shipped service definition on `* * * * *` and requires an archive with the world in it. Its first run caught the
  sidecar running every job and writing nothing: busybox crond sets a job's groups before running it, so the backups service now
  keeps `SETGID` alongside `CHOWN`, `DAC_OVERRIDE` and `FOWNER`.

### Fixed

- **`update.sh` no longer stops without a word when a release adds a variable and no compose file requires one.** The search for `${VAR:?}` came back empty, and under `pipefail` that empty result ended the script with status 1 right after it listed the new variables.
- **`update.sh` stops on a `.env` it cannot read, before the checkout.** It used to fall through: every new required variable read as "not set", or, with none, the tree moved to the new tag and `docker compose up` failed on the permission. Now it names the file, its owner and mode, and changes nothing.

## [1.6.2] - 2026-10-01

### Changed

- **`itzg/mc-backup:2026.9.2` moved to `itzg/mc-backup:2026.9.3`.** The freshness check reported the lag; the deploy job booted the stack on the new image before this landed.

## [1.6.1] - 2026-09-26

### Changed

- **`itzg/minecraft-server:2026.9.1` moved to `itzg/minecraft-server:2026.9.2`.** The freshness check reported the lag; the deploy job booted the stack on the new image before this landed.
- **The freshness check has its own workflow, Pin Freshness.** It ran inside Deployment Verification, whose badge is the one at the top of this README. Across the fleet, nine red runs in ten were a pin one version behind - which the fleet's triage moves within the day - and a reader cannot tell that from a stack that does not boot. The badge now says whether the stack boots. The job itself is unchanged.
- **`itzg/mc-backup:2026.9.1` moved to `itzg/mc-backup:2026.9.2`.** The freshness check reported the lag; the deploy job booted the stack on the new image before this landed.

## [1.6.0] - 2026-09-22

### Added

- **`tools/plugins-for-version.sh`: ask whether the plugins exist before a world is converted.** A Minecraft release always outpaces its plugin ecosystem, and `VERSION` defaults to `LATEST` — so the server takes the new one the moment it appears, fails to resolve plugins that have no build for it yet, and exits during resolution in a loop, with its version already bumped and its backup already taken. The check reads the project list out of the compose file so it cannot drift from what the server would download, and the daily verification runs it. A question Modrinth could not answer exits `2` rather than condemning the plugins: that is not a no. Shown both answers in `tests/plugins-for-version.sh`.

## [1.5.5] - 2026-09-14

### Fixed

- **The restore test proved the archive was a world, not that a restore puts
  it where the server looks.** It unpacked into a throwaway directory and
  accepted a `level.dat` found anywhere underneath. The README's procedure is
  to extract an archive over `./minecraft-server-data`, and an archive whose
  world sits one directory deeper than that leaves the server with an empty
  data directory — which it does not complain about. It generates a fresh
  world over the one being restored. On a sibling stack that exact difference
  kept a quarterly drill green for months.
- The assertion now takes the running server's own `level.dat` path as the
  reference and requires the archive to unpack to the same relative path, so a
  layout change makes this fail instead of blessing the old shape. The failure
  message names both paths and says what a restore would actually produce.
  Proven in three directions against synthetic archives: the right layout, one
  directory too deep, and no world at all.

## [1.5.4] - 2026-09-13

### Changed

- **`itzg/minecraft-server:2026.9.0` moved to `itzg/minecraft-server:2026.9.1`.** The freshness check reported the lag; the deploy job booted the stack on the new image before this landed.

## [1.5.3] - 2026-09-09

### Changed

- **`itzg/mc-backup:2026.9.0` moved to `itzg/mc-backup:2026.9.1`.** The freshness check reported the lag; the deploy job booted the stack on the new image before this landed.

## [1.5.2] - 2026-09-07

### Changed

- **`update.sh` names any new required variable before it moves.** An update can add a required variable; `docker compose up` used to stop on it after the checkout, with the tree already on the new tag. The script now lists the variables that appeared in `.env.example` since your version and refuses, before anything has moved, when a required one is not in your `.env`. Names only, never values.


  compose file boots and the backup cycle is exercised against the new image
  before this lands.

### Fixed

- **`.env.example` named image versions the compose file no longer pins.** It
  still showed `2026.8.2` for the backup image while the compose default was
  `2026.9.0`, so anyone copying the commented line as a starting point pinned
  something older than the tested combination.

## [1.5.0] - 2026-09-05

### Added

- **Backup and restore tested end to end.** Nine scenarios against the live
  stack: an archive is produced, it is readable, it contains a `level.dat`
  rather than an empty directory tree, a file written after the last archive
  reaches the next one, the archive unpacks into a world, and pruning is
  configured rather than merely intended.
- **The world is proved to have been flushed before it was read.** Before each
  archive the sidecar tells the server over RCON to stop writing and flush.
  What happens when that fails was measured, not assumed, against a sidecar
  given a deliberately wrong password: `itzg/mc-backup` retries five times,
  never archives without a successful flush, and exits 2 — which under
  `restart: unless-stopped` becomes a restart loop producing no backups at all,
  while everything in `docker compose ps` looks ordinary. Nobody watches a
  restart count, so the test reads the sidecar's own log for the flush having
  run and for the absence of RCON errors. Both assertions were confirmed to
  fire against the broken sidecar before being trusted.
- **Every content assertion names an archive whose cycle BEGAN after the state
  it is asserting about**, and no assertion pipes into an early-exiting `grep`.
  Which of the two settled the flake is not established: the run carrying only
  the first still failed and the run carrying both passed, but a synthetic
  reproduction of the SIGPIPE case never triggered it. The test prints the
  archive's contents on failure now, so the next occurrence is diagnosed from
  data rather than from a third guess. "The newest completed archive" is not the same
  thing: the cycle that finishes next may have started before the change, and
  it is entirely correct for it not to contain it. That ordering trap produced
  three separate CI failures before it was written down as one helper used
  everywhere.
- **A cold start can archive before there is a world, and the test says so
  rather than working around it.** The sidecar waits for the server's
  healthcheck, and that passes when the server answers — which on a slow
  machine is before the world directory has been written. The first archive
  then legitimately contains the server's files and no world. Never an issue at
  the shipped 23 hour interval; real for anyone who shortens it or restarts
  often.
- **The archive under test is chosen from the sidecar's log, not by
  modification time.** The newest file on disk is very often the one being
  written, and a half-written gzip is readable by `tar` for as far as it goes.
  Picking by mtime reported a world with no `level.dat` and an archive that
  would not unpack — both true of the file it was handed, and neither anything
  to do with the backups. An archive named by a log line that has a `save-on`
  after it is complete by definition.

## [1.4.0] - 2026-09-03

### Added

- **Per-image version overrides.** Every pin in the `x-images` block is
  now `${<PREFIX>_IMAGE_TAG:-repo:${<PREFIX>_IMAGE_VERSION:-tag@sha256:digest}}`.
  Set `<PREFIX>_IMAGE_VERSION` in `.env` to run a different version of one
  image while every other pin stays as tested (Compose pulls that tag
  without a digest), or `<PREFIX>_IMAGE_TAG` to replace the whole
  reference as before. A deployment that sets neither is unchanged. The
  freshness job, the Trivy matrix and the fleet digest automation resolve
  the nested default before reading a pin. Needs Docker Compose v2.5 or
  newer (2022): v2.0 to v2.4 leave the inner `${...}` unexpanded and
  `docker compose up` fails with an invalid reference instead of
  deploying something unexpected.

### Changed

- `itzg/mc-backup` 2026.8.2 to 2026.9.0.

## [1.3.0] - 2026-09-02

### Security

- **Container hardening.** Every service runs with
  `security_opt: no-new-privileges:true` (no privilege escalation via
  setuid binaries even if a process escapes its initial capability
  set). Infrastructure containers (the reverse proxy, databases,
  caches, backups) drop every Linux capability and add back only what
  their entrypoints need (bind :80/:443, chown a data directory, drop to
  the service user). Application containers keep the default capability
  set: upstream images assume it, and a wrong guess there is a boot loop
  in production, not a hardening win. CI boots the stack under these
  settings on every push.

## [1.2.0] - 2026-09-02

### Added

- **Resource limits on every service, as `.env`-overridable defaults.**
  Each service now carries memory and CPU limits plus reservations
  (`<SERVICE>_MEMORY_LIMIT`, `_CPU_LIMIT`, `_MEMORY_RESERVATION`,
  `_CPU_RESERVATION`, defaults listed in `.env.example`). Set any of
  them in `.env` and the override survives every `git pull`. The
  defaults are what CI boots the stack under, so they are known to be
  enough for a fresh install; raise a limit if a service is OOM-killed
  under your real load (`docker inspect` shows `OOMKilled=true`).

## [1.1.0] - 2026-09-02

### Added

- **`update.sh`**: unattended updates to the newest tagged release,
  and nothing else: a tag is cut only after CI has booted the pinned
  images and passed the smoke tests, so "update to the latest tag" means
  "update to a combination a machine has already run". It refuses to
  cross a major version on its own (`--allow-major` after reading the
  notes), refuses a checkout with local modifications, and supports
  `--dry-run`. Put it on a cron timer for hands-off minor/patch updates.

## [1.0.0] - 2026-08-31

First semver release. Brings this template to the fleet standard established
in [keycloak-traefik-letsencrypt-docker-compose](https://github.com/heyvaldemar/keycloak-traefik-letsencrypt-docker-compose)
v1.2.0.

### Security

- **Images pinned by `tag@sha256:digest`**: `itzg/minecraft-server` and
  `itzg/mc-backup` move from floating `latest` to the 2026.8.2 releases:
  a `latest` pin made deployments unreproducible and updates invisible.
- **RCON password untracked from git.** The tracked `.env` carried a
  generated-looking RCON password published on GitHub; rotate it if your
  deployment reused it. `.env` is now gitignored and compose fails fast
  when the password is unset.

### Changed

- **Image pins live in the compose file as interpolation defaults**
  (`x-images` block): `git pull` alone delivers the tested version
  combination; `.env` carries only the RCON password and deliberate
  overrides. Every game setting now has a compose-level default.
- README rebuilt to the fleet evaluator-first structure.

### Added

- **Deployment Verification workflow**: actionlint; Trivy scans of both
  pinned images; weekly `check-pin-freshness` (digest drift + release lag
  against both itzg upstreams); deploy-and-test that boots the server with
  ephemeral credentials, waits for the built-in healthcheck, proves RCON
  answers `list`, and requires a backup archive to appear.

[Unreleased]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.9.11...HEAD
[1.9.11]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.9.10...v1.9.11
[1.9.10]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.9.9...v1.9.10
[1.9.9]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.9.8...v1.9.9
[1.9.8]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.9.7...v1.9.8
[1.9.7]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.9.6...v1.9.7
[1.9.6]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.9.5...v1.9.6
[1.9.5]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.9.4...v1.9.5
[1.9.4]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.9.3...v1.9.4
[1.9.3]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.9.2...v1.9.3
[1.9.2]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.9.1...v1.9.2
[1.9.1]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.9.0...v1.9.1
[1.9.0]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.8.1...v1.9.0
[1.8.1]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.8.0...v1.8.1
[1.8.0]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.7.8...v1.8.0
[1.7.8]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.7.7...v1.7.8
[1.7.7]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.7.6...v1.7.7
[1.7.6]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.7.5...v1.7.6
[1.7.5]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.7.4...v1.7.5
[1.7.4]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.7.3...v1.7.4
[1.7.3]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.7.2...v1.7.3
[1.7.2]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.7.1...v1.7.2
[1.7.1]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.7.0...v1.7.1
[1.7.0]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.6.2...v1.7.0
[1.6.2]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.6.1...v1.6.2
[1.6.1]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.6.0...v1.6.1
[1.6.0]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.5.5...v1.6.0
[1.5.5]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.5.4...v1.5.5
[1.5.4]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.5.3...v1.5.4
[1.5.3]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.5.2...v1.5.3
[1.5.2]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.5.1...v1.5.2
[1.5.1]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.5.0...v1.5.1
[1.5.0]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.4.0...v1.5.0
[1.4.0]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.3.0...v1.4.0
[1.3.0]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.2.0...v1.3.0
[1.2.0]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/heyvaldemar/minecraft-server-docker-compose/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/heyvaldemar/minecraft-server-docker-compose/releases/tag/v1.0.0
