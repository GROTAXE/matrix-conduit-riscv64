# Upgrade and Rollback

Production database migration and downgrade compatibility have not been validated.

Before considering an upgrade, preserve the current executable, configuration and a consistent database backup.

Verify that recovery from the backup is possible.

Review upstream migration requirements.

A copy of an actively modified database directory may not be a consistent backup.

Test new versions in a separate environment.

Never point two server versions at the same writable database.

An executable rollback alone may be insufficient following a database schema migration.

Recovery may require restoration of a compatible database backup.

The current candidate is intended for isolated evaluation and does not provide an automatic production upgrade procedure.
