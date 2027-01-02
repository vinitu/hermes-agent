# Hermes Agent — Custom Image

Pre-baked Docker image for [Hermes Agent](https://github.com/NousResearch/hermes-agent) with all tools built-in, so Kubernetes pods start instantly instead of spending minutes installing packages at runtime.

## What's included (on top of base hermes-agent)

| Tool | Purpose |
|------|---------|
| `curl`, `jq` | HTTP calls & JSON parsing |
| `git`, `gh` | Git and GitHub CLI workflows |
| `vim`, `nano` | Quick edits inside pod |
| `htop`, `net-tools`, `iputils-ping` | Debugging |
| `kubectl` (v1.32.3) | Kubernetes management |
| `himalaya` (v1.2.0) | Email CLI |
| `shellcheck` (v0.10.0) | Shell script linter |
| `bats` | Bash testing framework |
| `nodejs` + `npm` | JavaScript runtime & package manager. On a `main` base, `node` and `npm` on `PATH` are upstream's (Node 26, npm 12); the Debian packages sit shadowed in `/usr/bin` |
| `chromium` + `agent-browser` (v0.27.0) | Local browser automation for Hermes |
| `pi-coding-agent` (v0.74.0) | Coding agent profile ([pi.dev](https://pi.dev)) |
| `/usr/bin/python3` + pip, venv, requests, yaml, pytest, dotenv | Debian Python for scripts. On a `main` base, `python3` on `PATH` is the Hermes venv (3.14): it has requests and dotenv but **no PyYAML** — call `/usr/bin/python3` for anything that imports `yaml` |

The image exports `AGENT_BROWSER_EXECUTABLE_PATH=/usr/bin/chromium` so Hermes can use the system Chromium with `agent-browser` without downloading a separate Chrome bundle at runtime.

## Usage

```yaml
image: ghcr.io/vinitu/hermes-agent:<release-tag>
```

## CI/CD

Push to `main` → GitHub Actions reads the upstream Hermes Agent tag from `Dockerfile` → creates the git tag and the release. It builds no image.

The image is built only on the developer's Mac. After the release exists, run `git fetch --tags` and `make image` on the same commit: it builds the `arm64` image, checks that every baked-in tool is there, and pushes the release tag and `latest` to GHCR. **A git tag alone does not mean that the image exists.**

If the upstream tag already exists in this repository, CI appends a build suffix:

```text
v2026.5.7
v2026.5.7-build.1
v2026.5.7-build.2
```

To build on the upstream `main` branch instead of a release, pin it by the multi-arch index digest:

```dockerfile
FROM nousresearch/hermes-agent:main@sha256:<index digest>
```

CI then names the image after the upstream commit in the base image's
`org.opencontainers.image.revision` label, for example `main-b23b8bcf7`. An unpinned `main` fails
the build: the tag would not say which upstream commit is inside. Get the digest with
`docker buildx imagetools inspect nousresearch/hermes-agent:main`.

## Build locally

```bash
make build-arm64    # a local test image (ARM64), no push
make image          # the image of a released commit: build, check, push to GHCR
```
