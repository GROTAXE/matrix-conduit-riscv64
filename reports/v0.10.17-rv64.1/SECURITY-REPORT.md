# Security Assessment Summary

Release: v0.10.17-rv64.1
Assessment period: November 2026

Status: unresolved security and compliance findings.

## Privacy

The final executable passed seven known private-marker
checks.

This is not an exhaustive secret-scanning result.

Previous executables containing private build paths
are excluded from public distribution.

## Cargo and dependency assessment

The recorded OSV assessment completed 483 queries.

51 queries returned advisory matches.

170 distinct advisory IDs were retrieved.

These figures include aliases and informational
advisories and must not be interpreted as a count
of confirmed exploitable vulnerabilities.

Unresolved findings remain in upstream dependencies.

No upstream dependency security fixes were introduced
by this distribution build.

## Debian OCI assessment

The final OCI candidate contains 79 Debian binary
packages corresponding to 55 source package/version pairs.

The recorded Debian Security Tracker assessment returned:

- 919 fixed entries.
- 95 entries recorded as not affected.
- 93 open entries.
- 2 entries with installed versions below the fix.
- 2 entries requiring further review.

Of the 97 review entries, 30 were classified as
unimportant and 67 had no assigned urgency.

Zero entries had high or critical urgency assigned.

This does not establish the absence of severe risks.

## Outstanding targeted review

The recorded assessment identified:

- libzstd: CVE-2026-124851.
- shadow: CVE-2026-135901.
- pam: CVE-2025-8941.
- sqlite3: CVE-2026-119586.

These are findings from the recorded tracker snapshot.

Their current status and application-level applicability
require further verification.

The Zstandard finding also requires review against
the vendored Zstandard version used by the executable.

## Distribution limitations

- Production security readiness has not been established.
- The release candidate is intended for isolated evaluation.
- Known dependency security findings remain unresolved.
- Native component license applicability requires final review.
- OCI corresponding-source compliance remains pending.

A Technical Preview label does not resolve these issues.

Public distribution requires a separate release decision.

## Assessment Provenance

Recorded OSV baseline: 2026-11-28 UTC.

Debian tracker assessment: 2026-11-28T23:12:40.868772+00:00.

The 483 OSV queries covered registry packages, Git revisions and Debian source-package versions. This scope differs from the 356-package Cargo inventory.

## Recorded Fixed-Version Findings

| Source package | Installed version | Recorded fixed version |
|---|---|---|
| libzstd | 1.5.7+dfsg-1 | 1.5.7+dfsg-1+deb13u1 |
| shadow | 1:4.17.4-2 | 1:4.17.4-2+deb13u1 |

These findings relate to the recorded Debian tracker snapshot.

The vendored Zstandard version requires independent applicability review.

## Native License Review

Collected RocksDB materials include alternative license texts associated with the range_tree component.

Final linkage and applicable license terms require review before binary distribution.

The presence of license files in a source tree does not itself establish which license terms apply to the final executable.
