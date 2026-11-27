# Advanced Agentic Coding

One Docker image combining:

- **OpenChamber** — agentic development workspace (UI, session goals, multi-run, review flows)
- **OpenCode** — the agent engine OpenChamber runs on (bundled) + a standalone `opencode` CLI
- **Superpowers** — agentic skills framework (brainstorming, TDD, plans, subagent-driven development, ...)

## Quick start

```bash
cd ~/Documents/Advanced-Agentic-Coding
sudo docker compose up -d --build
```

The UI password is stored in `.env` (created on setup; `sudo cat .env` to view it).
Open `http://localhost:3000`, log in with that password, create a session
and ask: *"Tell me about your superpowers"*. Skills such as `brainstorming` should
trigger automatically.

CLI check:

```bash
docker compose exec openchamber opencode run "use skill tool to list skills"
```

## How the pieces connect

- Every OpenChamber session runs on its bundled OpenCode server (v2.x).
- `opencode.json` registers the Superpowers plugin from `/opt/superpowers`, so the
  skills are available in both OpenChamber sessions and the standalone CLI
  (same config dir: `/home/openchamber/.config/opencode`).
- The standalone `opencode` CLI is installed to `/home/openchamber/.npm-global/bin`.
- Data lives in host dirs (`./data`, `./workspaces`) and survives container rebuilds.

## Updates

Two levels, both network-dependent:

1. **Every container start** (`entrypoint.sh`):
   - `git pull` in `/opt/superpowers` → latest Superpowers skills
   - `opencode upgrade` → latest standalone CLI
2. **Daily image rebuild** (optional host cron):

   ```bash
   ./install-cron.sh   # runs daily at 03:00: build --pull + up -d --force-recreate
   ```

   Or manually: `docker compose build --pull && docker compose up -d --force-recreate`

Disable in-container updates with `OPENCHAMBER_DISABLE_AUTOUPDATE=1`.

## Rollback / pinning

Pin the OpenChamber base image:

```bash
docker compose build --build-arg OPENCHAMBER_TAG=2.8.0
```

Update failures are non-fatal: the entrypoint logs a warning and continues with
the version baked into the image.

## Volumes

| Host path                      | Container path                                |
| ------------------------------ | --------------------------------------------- |
| `./data/openchamber`           | `/home/openchamber/.config/openchamber`       |
| `./data/opencode/share`        | `/home/openchamber/.local/share/opencode`     |
| `./data/opencode/state`        | `/home/openchamber/.local/state/opencode`     |
| `./data/opencode/config`       | `/home/openchamber/.config/opencode`          |
| `./opencode.json` (file)       | `.../opencode/opencode.json`                  |
| `./data/ssh`                   | `/home/openchamber/.ssh`                      |
| `./workspaces`                 | `/home/openchamber/workspaces`                |
