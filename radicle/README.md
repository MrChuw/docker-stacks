# radicle

Radicle Heartwood node image (`ghcr.io/mrchuw/radicle`), built from this
directory by the repo's tag workflow.

- `Dockerfile` + `entrypoint.sh` — the image itself.
- `docker-compose.yml` — the compose file, ready to `docker compose up`.

## Run

Set `RAD_PASSPHRASE` in `.env` before the first start. It encrypts
`./data/keys/radicle`; **do not change it later** or the identity becomes
unreadable. The `./data` directory must be writable by uid 1000.

```sh
docker compose up -d
docker compose ps            # healthcheck: rad node status --only nid
docker compose exec radicle rad node status
```

## Add a repository

A repository is identified by its **RID** (Repository ID), e.g.
`rad:z3Tr6bC7ctEg2EHmLvknUr29mEDLH` (also accepted as `rad://z3...`). You can
get one from `rad .` inside a Radicle repo or from an explorer such as
radicle.network.

To make this node store and serve a repository, seed it:

```sh
docker compose exec radicle rad seed rad:z3Tr6bC7ctEg2EHmLvknUr29mEDLH --scope all
docker compose exec radicle rad ls --seeded
```

`--scope all` follows all peers for that repo; use `--scope followed` to follow
only its delegates and nodes you explicitly follow.

## Sync a repository

`rad sync` fetches changes from connected seeds and announces your refs to
them. By default it looks for 3 replicas:

```sh
docker compose exec radicle rad sync rad:z3Tr6bC7ctEg2EHmLvknUr29mEDLH
```

Useful variants:

```sh
docker compose exec radicle rad sync rad:z3Tr6bC7ctEg2EHmLvknUr29mEDLH --replicas 5 --timeout 2min
docker compose exec radicle rad sync rad:z3Tr6bC7ctEg2EHmLvknUr29mEDLH --seed z6Mk...@seed.example.com:8776
docker compose exec radicle rad sync --inventory         # announce the node's inventory
docker compose exec radicle rad sync <rid> status        # sync status for a repo
```

Inspect a repo and stop seeding it:

```sh
docker compose exec radicle rad inspect rad:z3Tr6bC7ctEg2EHmLvknUr29mEDLH --payload
docker compose exec radicle rad unseed rad:z3Tr6bC7ctEg2EHmLvknUr29mEDLH
```
