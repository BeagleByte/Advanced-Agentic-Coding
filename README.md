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

## Models & Ollama Cloud

OpenChamber shows a model picker when you create a session (and in session
settings) — it lists the OpenCode catalog, and you can switch models at any time.

**Ollama Cloud** (hosted API at `ollama.com`) is a built-in OpenCode provider
(`ollama-cloud`). Enable it:

1. Put your key in `.env` (get one at <https://ollama.com/settings/keys>):

   ```bash
   OLLAMA_API_KEY=your-ollama-cloud-key
   ```

2. Recreate the container: `sudo docker compose up -d`

Models like `ollama-cloud/deepseek-v4-pro`, `ollama-cloud/kimi-k3`, and
`ollama-cloud/glm-5.3` then appear in the OpenChamber model picker and in the
CLI (`docker compose exec openchamber opencode models`).

Alternative: `docker compose exec openchamber opencode auth login` → choose
**Ollama Cloud** and paste the key (stored in the mounted `./data/opencode/share`).

Other catalog providers (OpenAI, Anthropic, OpenRouter, local Ollama at
`host.docker.internal:11434`, ...) work the same way — connect once, then pick
the model per session.

## Mounting host projects

The container sees your host project at `/home/openchamber/project`. Set the
host path in `.env`:

```bash
PROJECT_DIR=/home/argonaut/PycharmProjects
```

Recreate: `sudo docker compose up -d`, then in OpenChamber pick the folder
`/home/openchamber/project` when creating a session. Without `PROJECT_DIR`,
an empty `./project` dir in this repo is mounted instead.

Add more projects by appending bind mounts to `docker-compose.yml`, e.g.:

```yaml
- /home/argonaut/Documents/OtherRepo:/home/openchamber/otherrepo
```

Notes:

- The container runs as uid 1000, so host files owned by your user work
  directly; root-owned projects need `sudo chown -R $USER:` first.
- Symlinks into `./workspaces` do not work across the bind mount — add a real
  bind mount for each project instead.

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
