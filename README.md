# mongo-getting-started

A personal cheat sheet and playground for getting started with MongoDB on
macOS, including running a local **sharded cluster** end-to-end.

> All the original notes are preserved — they have just been split into
> topic-specific files under [`docs/`](./docs) and the runnable examples now
> live under [`playgrounds/`](./playgrounds) and [`scripts/`](./scripts).

## Contents

- [`docs/install-macos.md`](./docs/install-macos.md) — install MongoDB
  Community Edition with Homebrew, start the service, and connect with
  `mongosh`; also covers helper tools (`mongotop`, `mongoimport`,
  `mongodump`) and default data/config paths.
- [`docs/users-and-auth.md`](./docs/users-and-auth.md) — create an admin
  user and an application user.
- [`docs/sharded-cluster-local.md`](./docs/sharded-cluster-local.md) —
  spin up a local sharded cluster (config servers + shard replica sets +
  `mongos` router), initialise replica sets, add shards, and enable
  sharding on a collection.
- [`playgrounds/sales-aggregation.mongodb.js`](./playgrounds/sales-aggregation.mongodb.js) —
  VS Code MongoDB playground demonstrating inserts, finds and an
  aggregation pipeline against a `sales` collection.
- [`scripts/start-sharded-cluster.sh`](./scripts/start-sharded-cluster.sh) /
  [`scripts/stop-sharded-cluster.sh`](./scripts/stop-sharded-cluster.sh) —
  convenience wrappers around the manual sharded-cluster bring-up
  documented in [`docs/sharded-cluster-local.md`](./docs/sharded-cluster-local.md).

## Quick start

```bash
# 1. install and start MongoDB Community
brew tap mongodb/brew
brew update
brew install mongodb-community@6.0
brew services start mongodb-community

# 2. connect with the mongo shell
mongosh
```

For everything else — users, sharding, playgrounds — follow the links in
[Contents](#contents).

## Repository layout

```text
mongo-getting-started/
├── README.md                 ← you are here
├── docs/                     ← topic notes
├── playgrounds/              ← VS Code MongoDB playgrounds
├── scripts/                  ← shell helpers (start/stop cluster)
└── .github/                  ← CI workflow and templates
```

## Contributing

See [`CONTRIBUTING.md`](./CONTRIBUTING.md). In short: format with
Prettier, lint Markdown with `markdownlint`, and keep commits scoped.

## License

[MIT](./LICENSE).
