# Users and authentication

Initial setup of users on a fresh MongoDB server.

> **Security note**: the passwords below are placeholders. Replace them
> with real values, or use [`passwordPrompt()`][pp] so the password is
> never stored in source.
>
> [pp]: https://www.mongodb.com/docs/manual/reference/method/passwordPrompt/

## Switch to the admin database

```js
use admin;
```

## Create an admin user

Use this user to manage other users across databases.

```js
// create admin user for new mongo server
db.createUser({
  user: "adminUser",
  pwd: "adminPassword", // replace with passwordPrompt() in real use
  roles: [{ role: "userAdminAnyDatabase", db: "admin" }],
});
```

## Create an application user

Scoped to the `test` database with read/write permission.

```js
// create custom user for applications to use
db.createUser({
  user: "myUserAdmin",
  pwd: "myUserAdmin", // replace with passwordPrompt() in real use
  roles: [{ role: "readWrite", db: "test" }],
});
```
