# radicle

Radicle Heartwood node image (`ghcr.io/mrchuw/radicle`), built from this
directory by the repo's tag workflow.

- `Dockerfile` + `entrypoint.sh` — the image itself.
- `docker-compose.yml` — the rendered compose file, ready to `docker compose up`.
- `ANSIBLE-HANDOFF.md` — what was changed and how to publish; give this to the
  agent that manages the Ansible side if it lives in another repo.
