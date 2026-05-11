# Local sharded cluster on macOS

End-to-end notes for running a MongoDB **sharded cluster** locally on
your Mac. In production each component would live on its own host; here
we run them all on `localhost` using different ports.

- [Overview](#overview)
- [Local setup in 4 different terminal sessions](#local-setup-in-4-different-terminal-sessions)
  - [Config servers](#config-servers)
  - [Shard servers](#shard-servers)
  - [`mongos` router](#mongos-router)
- [Initialise the replica sets](#initialise-the-replica-sets)
- [Add the shards to the cluster](#add-the-shards-to-the-cluster)
- [`sh.status()` output](#shstatus-output)
- [Legacy: shardIdentity (not needed in newer MongoDB)](#legacy-shardidentity-not-needed-in-newer-mongodb)
- [Enable sharding for databases and collections](#enable-sharding-for-databases-and-collections)

## Overview

Set up a sharded cluster: begin by setting up a sharded cluster with a
minimum of one shard. You can add more shards later as your data grows.
To start a sharded cluster on your local machine for testing purposes,
you need at least three MongoDB instances: one for the config server,
one for the router (`mongos`), and one for the shard. You can run
multiple shards on the same machine using different ports.

Ubuntu / production example for `mongos`:

```bash
mongos \
  --configdb config1.example.net:27019,config2.example.net:27019,config3.example.net:27019 \
  --bind_ip localhost \
  --port 27017
```

## Local setup in 4 different terminal sessions

> `mongod` is the MongoDB server daemon. It's responsible for managing
> data and handling client requests. When you start `mongod`, you're
> starting an instance of the MongoDB server.

Useful flags:

- `--configsvr` — tells `mongod` that it's going to be part of a
  configuration server replica set. Configuration servers store metadata
  and configuration settings for the sharded cluster.
- `--replSet` — specifies the name of the replica set to which the
  `mongod` instance belongs. Replica sets provide redundancy and high
  availability by maintaining multiple copies of data across different
  servers.
- `--shardsvr` — tells `mongod` that it's going to be a shard server.
  Shard servers store data and are responsible for managing a portion
  of the data in the sharded cluster.
- `--replSet shardX` — each shard should be part of its own replica
  set. Replace `shardX` with a meaningful name (e.g. `shard1`,
  `shard2`).

### Config servers

> Config servers should be **minimum 3 in production**.

```bash
mongod --configsvr --replSet configReplSet \
  --dbpath /opt/homebrew/var/mongodb-sharded-configserver-1 --port 27019
mongod --configsvr --replSet configReplSet \
  --dbpath /opt/homebrew/var/mongodb-sharded-configserver-2 --port 27020
mongod --configsvr --replSet configReplSet \
  --dbpath /opt/homebrew/var/mongodb-sharded-configserver-3 --port 27021
```

### Shard servers

> Shard servers should be **minimum 2 in production**.

```bash
mongod --shardsvr --replSet shard1 \
  --dbpath /opt/homebrew/var/mongodb-sharded-shard-1 --port 27018
# replicas for shard1 can be added as well:
mongod --shardsvr --replSet shard1 \
  --dbpath /opt/homebrew/var/mongodb-sharded-shard-1-replica-1 --port 27015
mongod --shardsvr --replSet shard1 \
  --dbpath /opt/homebrew/var/mongodb-sharded-shard-1-replica-2 --port 27014

mongod --shardsvr --replSet shard2 \
  --dbpath /opt/homebrew/var/mongodb-sharded-shard-2 --port 27016
# replicas for shard2 can be added as well:
mongod --shardsvr --replSet shard2 \
  --dbpath /opt/homebrew/var/mongodb-sharded-shard-2-replica-1 --port 27013
mongod --shardsvr --replSet shard2 \
  --dbpath /opt/homebrew/var/mongodb-sharded-shard-2-replica-2 --port 27012
```

### `mongos` router

> `mongos` is the MongoDB router process for sharded clusters. It's
> responsible for routing queries and write operations to the
> appropriate shard(s) in the sharded cluster.
>
> `--configdb configReplSet/localhost:27019` specifies the configuration
> servers that `mongos` should connect to. `configReplSet` is the name
> of the replica set for the config servers, and `localhost:27019` is
> the address of one of the config servers. If you have multiple config
> servers you would provide a comma-separated list of their addresses.

Generic form:

```bash
mongos --configdb <config-server-addresses> --bind_ip <mongos-ip-address> --port <mongos-port>
```

Local form used in these notes:

```bash
mongos \
  --configdb configReplSet/localhost:27019,localhost:27020,localhost:27021 \
  --port 27017
```

## Initialise the replica sets

Connect to one of the config servers and initialise the config replica
set:

```bash
mongosh --port 27019
```

```js
rs.initiate({
  _id: "configReplSet",
  configsvr: true,
  members: [
    { _id: 0, host: "localhost:27019" },
    // { _id: 1, host: "localhost:27020" },
    // { _id: 2, host: "localhost:27021" },
  ],
});
```

Connect to one of the shard servers and initialise the shard replica
sets:

```bash
mongosh --port 27018
```

```js
rs.initiate({
  _id: "shard1",
  members: [
    { _id: 0, host: "localhost:27018" },
    // { _id: 1, host: "localhost:27015" },
    // { _id: 2, host: "localhost:27014" },
  ],
});

rs.initiate({
  _id: "shard2",
  members: [
    { _id: 0, host: "localhost:27016" },
    // { _id: 1, host: "localhost:27013" },
    // { _id: 2, host: "localhost:27012" },
  ],
});
```

To reconfigure the replica set configuration use:

```js
rs.reconfig({ _id: "shard1", members: [{ _id: 0, host: "localhost:27018" }] });
rs.reconfig({ _id: "shard2", members: [{ _id: 0, host: "localhost:27016" }] });
```

## Add the shards to the cluster

Connect to the `mongos` instance and add the shard servers using
`sh.addShard()`:

```bash
mongosh --port 27017
```

```js
sh.addShard("shard1/localhost:27018");
sh.addShard("shard2/localhost:27016");
// sh.addShard("shard3/localhost:27015");
```

## `sh.status()` output

Example output after the two shards have been added:

```text
shardingVersion
{ _id: 1, clusterId: ObjectId('6615bb9b4ca6b2d974f31927') }
---
shards
[
  {
    _id: 'shard1',
    host: 'shard1/localhost:27018',
    state: 1,
    topologyTime: Timestamp({ t: 1712702743, i: 4 })
  },
  {
    _id: 'shard2',
    host: 'shard2/localhost:27016',
    state: 1,
    topologyTime: Timestamp({ t: 1712703368, i: 4 })
  }
]
---
```

## Legacy: shardIdentity (not needed in newer MongoDB)

> **Not needed in new MongoDB versions** — kept here for historical
> reference only. Direct writes to `db.system.version` are discouraged.

`mongosh` to the primary shard server, switch to the `admin` database,
and add a shard identity for the shard server:

```bash
mongosh --port 27016
```

```js
use admin;
db.system.version.find();

db.system.version.insert({
  _id: "shardIdentity",
  clusterId: ObjectId("6615bb9b4ca6b2d974f31927"),
  shardName: "shard2",
  configsvrConnectionString: "configReplSet/localhost:27019",
});
```

Switch to the other shard server, switch to `admin`, and check if the
identities are generated or not:

```bash
mongosh --port 27018
```

```js
use admin;
db.system.version.find();

db.system.version.insert({
  _id: "shardIdentity",
  clusterId: ObjectId("6615bb9b4ca6b2d974f31927"),
  shardName: "shard1",
  configsvrConnectionString: "configReplSet/localhost:27019",
});
```

## Enable sharding for databases and collections

Finally, enable sharding for databases and collections as needed using
`sh.enableSharding()` and `sh.shardCollection()`.

Enable sharding for a database:

```js
// sh.enableSharding("myDatabase")
sh.enableSharding("test");
```

Shard a collection:

- **Range-based sharding** can use multiple fields as the shard key and
  divides data into contiguous ranges determined by the shard key
  values.
- **Hashed sharding** uses a hashed index of a single field as the
  shard key to partition data across your sharded cluster.

```js
// sh.shardCollection("myDatabase.myCollection", { "shardKey": 1, ... })
sh.shardCollection("test.cats", { _id: "hashed" });
```
