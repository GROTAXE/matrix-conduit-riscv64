# Functional and Distribution Test Report

Release: v0.10.17-rv64.1
Binary: Build 003

## Functional regression

The test suite used isolated temporary RocksDB storage,
two test accounts and a private test server identity.

Federation and external network access were disabled.

| ID | Check | Result |
|---|---|---|
| FT-01 | Server startup | PASS |
| FT-02 | RocksDB initialization | PASS |
| FT-03 | Matrix Client API | PASS |
| FT-04 | User registration | PASS |
| FT-05 | Password authentication | PASS |
| FT-06 | Access token validation | PASS |
| FT-07 | Room creation | PASS |
| FT-08 | Invitation | PASS |
| FT-09 | Room join | PASS |
| FT-10 | Message sending | PASS |
| FT-11 | Message retrieval | PASS |
| FT-12 | Matrix Sync API | PASS |
| FT-13 | Server restart | PASS |
| FT-14 | Database persistence | PASS |
| FT-15 | Executable integrity | PASS |

Fourteen functional checks and one integrity check passed.

Two server shutdowns completed with exit code 0.

The Matrix versions endpoint advertised support
through v1.12.

This is not full Matrix protocol certification.

## TAR.GZ

- Archive extraction: PASS.
- Executable SHA256: PASS.
- Version execution: PASS.
- Compliance content: PASS.
- Archive ownership normalization: PASS.

## Debian package

- Installation: PASS.
- Executable integrity: PASS.
- Package registration: PASS.
- Documentation retention with explicit path inclusion: PASS.
- Compliance files: 672 verified.
- Package removal: PASS.

The initial documentation check failed because
the minimal Debian image excluded documentation paths.

The corrected test confirmed that the package itself
contained the expected documentation.

## OCI

- Architecture and image identity: PASS.
- Executable integrity: PASS.
- Runtime UID/GID 65534: PASS.
- RocksDB initialization: PASS.
- Matrix Client API: PASS.
- Graceful shutdown: PASS.
- Test container cleanup: PASS.

## Test limitations

Federation, public TLS operation, end-to-end encryption,
production database migration, SQLite functionality,
load testing and full Matrix protocol compliance
were outside this test suite.

Persistent OCI volume operation was not exercised
by the container startup smoke test.
