#!/bin/bash
# Build the image of the current release on this machine and push it to GHCR.
# GitHub Actions builds no images: it only creates the version and its tag.
# The cluster nodes are ARM64, and so is the developer's Mac.
set -eu
cd "$(git rev-parse --show-toplevel)"
PATH="$HOME/.rd/bin:$PATH"

if [ -n "$(git status --porcelain)" ]; then
  echo "image: commit or stash your changes first; the tag names a commit" >&2
  exit 1
fi
git fetch --quiet --tags origin
version=$(git tag --points-at HEAD | sort -V | tail -1)
if [ -z "$version" ]; then
  echo "image: this commit has no release tag yet; push it and wait for CI" >&2
  exit 1
fi

image="ghcr.io/vinitu/hermes-agent"
# The DNS of Rancher Desktop may fail to resolve the npm registry.
npm=$(dig +short registry.npmjs.org A | grep -E '^[0-9.]+$' | head -1)
docker build --platform linux/arm64 \
  --add-host "registry.npmjs.org:${npm:?no address for registry.npmjs.org}" \
  --label "org.opencontainers.image.version=$version" \
  -t "$image:$version" -t "$image:latest" .

# Every baked-in tool must be on PATH and start.
docker run --rm --platform linux/arm64 --entrypoint bash "$image:$version" -euc '
  for tool in git gh jq kubectl himalaya shellcheck bats chromium node npm agent-browser pi hermes; do
    command -v "$tool" >/dev/null || { echo "image: $tool is missing" >&2; exit 1; }
  done
  pi --version
  agent-browser --version
  /usr/bin/python3 -c "import yaml, requests, dotenv"
'

# A temporary folder keeps the login out of the Docker configuration.
login=$(mktemp -d)
trap 'rm -rf "$login"' EXIT
gh auth token | docker --config "$login" login ghcr.io -u vinitu --password-stdin
docker --config "$login" push "$image:$version"
docker --config "$login" push "$image:latest"
docker image inspect "$image:$version" --format '{{join .RepoDigests "\n"}}'
