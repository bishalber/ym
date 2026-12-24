# Homelab Claude setup: handoff (state as of 2026-11-23)

This repo is PUBLIC. This file holds only generic state and placeholders.
Host-specific details (real paths, existing apps and ports, container names, what was changed on the
host) go in `HANDOFF.local.md` next to this file on the host: it is gitignored and never pushed.

## Where things are
- Repo: `/workspace/ym` (branch `claude/trusting-knuth-q8ho0v`, PR #2 of the owner's `ym` repo).
  The stack lives in `homelab-claude/`. PLAN.md (Egyptian Arabic) is the full plan.
- Deployed copy on the host: `/opt/homelab-claude` (has `.env`, chmod 600, `docker-compose.override.yml`
  and `HANDOFF.local.md`, none of them in git).
  Host update flow: pull the repo, copy `homelab-claude/.` over `/opt/homelab-claude/`, then
  `cd /opt/homelab-claude && docker compose up -d --build`.
- Host: Debian homelab, tailnet name `<server>.<tailnet>.ts.net`, user uid 1000.

## What runs (all done and working)
- `claude-box` (this container): tmux `main` with `work` + `rc` (Remote Control, shows as
  "workspace · <hostname>" in the Claude app), ttyd :7681, runner :8787. Mem cap 1.5 GB.
- `claude-grafana`, `claude-prometheus`, `claude-otel`, `claude-ntfy`, `claude-nextcloud-ro`: each has a
  memory cap in docker-compose.yml.
- Tailscale serve (tailnet only): :8449 web terminal, :8450 Grafana, :2586 ntfy. Other serve and funnel
  ports on the host belong to other apps: run `tailscale serve status` before adding one
  (`host/setup-tailscale.sh` refuses a port that is already used).
- Tailscale SSH on (check mode). ACL unchanged.
- Read-only folders are mounted under `/data/...` via `docker-compose.override.yml` (see PLAN.md, 2b).
- The host already runs its own n8n; our compose n8n stays behind `--profile n8n` (do not start it).

## Decisions taken
- Read-only everywhere by default. Nextcloud server-side encryption is ON, so Nextcloud is read via
  WebDAV through `nextcloud-ro` (holds the app password; this container never sees it).
  Tool here: `ncfiles ls|find|get|cat`.
- Memory: the host ran out of RAM once. Every claude-* container is capped and swap was enlarged.
  RULE: never run `claude` directly on the host; use this container (the Claude app or `cc`).
- Never mount a folder that contains `/opt/homelab-claude/.env` into this container: it holds the
  Nextcloud app password, which can write and delete.

## Open items (in order)
1. Nextcloud app password: NOT set yet (`ncfiles` returns 401).
   Run ON THE HOST (needs docker): `bash /opt/homelab-claude/host/nextcloud-token.sh`
   It creates app password `claude-ro` for `$NEXTCLOUD_USER` (set in `.env`) without a login password
   (encryption uses the default master key), tests it (expects 207), saves it to `.env`, restarts
   nextcloud-ro and runs `ncfiles ls`. It never prints the token.
   Then verify a real download decrypts: `ncfiles find .pdf` then `ncfiles get <path>` and check it does
   not start with `HBEGIN:oc_encryption`.
   If GET fails while ls works, master key is off: create the app password in the Nextcloud UI instead
   (Settings > Security). After any failed run, delete extra `claude-ro` app passwords there.
2. ntfy: `docker exec -it claude-ntfy ntfy user add --role=admin <name>`, then
   `bash host/ntfy-token.sh <name>` (restarts claude-box), then subscribe the phone app to
   `https://<server>.<tailnet>.ts.net:2586/claude-jobs`.
3. Connect the existing n8n to `claude-net` (add the external network to n8n's own compose), then
   schedule jobs via `http://claude-box:8787/run/<job>`.
4. Home Assistant: set `HA_URL`/`HA_TOKEN` in `.env` if wanted.
5. Backup: `sudo bash host/backup-setup.sh` (restic to /var/backups/claude-restic on this host).
   Order with item 2 does not matter: backups pick up the ntfy token from `.env` at run time.
6. "Homelab" claude.ai connector returns 502: not investigated.
7. An orphan rsync job from an earlier host-side Claude session may still be running: check with
   `pgrep -a rsync` on the host before assuming it is done.

## Limits of this container
- No docker socket and no sudo here: host changes (docker compose, occ, systemctl) must be run on the
  host by the owner (or via Desktop Commander).
- No GitHub credentials here: commits to the repo need pushing from a session that has them.
