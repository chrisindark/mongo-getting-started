# Install MongoDB on macOS

## Prerequisites

- macOS with [Homebrew](https://brew.sh/) installed.
- A shell (`zsh` on modern macOS).

## Install the Community Edition

```bash
brew tap mongodb/brew
brew update
brew install mongodb-community@6.0
```

> The `@6.0` formula pins the 6.0 release line. You can substitute a
> newer LTS (e.g. `@7.0`) if you prefer — every section in these notes
> works on 6.0+.

## Start / stop the server

```bash
# list services and their state
brew services list

# start mongod as a background service
brew services start mongodb-community

# stop it again
brew services stop mongodb-community
```

## Connect with the shell

`mongosh` is the modern MongoDB shell (it replaces the legacy `mongo`):

```bash
# connect to mongod server from shell using mongosh
mongosh
```

## Helper tools

For monitoring, import and export:

```bash
mongotop
mongoimport
mongodump
```

## Default paths (Homebrew install)

```bash
# command to get server config paths from inside mongosh
db.serverCmdLineOpts()
```

```text
# dbpath of the mongo instance installed by brew
/opt/homebrew/var/mongodb

# conf path of the mongo instance installed by brew
/opt/homebrew/etc/mongod.conf
```
