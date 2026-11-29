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


## Final Targeted Review - 2026-11-29

### RocksDB

The native RocksDB archive contained 327 object members.

No object names matching the examined range_tree source
files were found. No matching range-tree ELF symbols were
reported by the targeted symbol review.

These findings reduce the evidence for inclusion of that
component in the executable. They do not constitute an
exhaustive linkage analysis or independent legal opinion.

The distribution retains collected third-party license
materials and source-availability information.

### MPL Source Archives

Both retained MPL source archives passed the defined
private-marker checks, including archived file contents
and member metadata.

### Embedded Zstandard

Zstandard decompression symbols are present in the executable.

The recorded vendored version is 1.5.6.

CVE-2026-124851 affects Zstandard versions 1.5.1 through 1.5.7.

Reference:
https://access.redhat.com/security/cve/cve-2026-124851

The targeted application source search found no direct
matching Zstandard calls. This does not exclude invocation
through RocksDB or other transitive dependencies.

Application-level exploitability remains undetermined.

### Distribution Decision

The native packages are eligible for a limited Technical
Preview release only upon the maintainer's explicit
acceptance of the remaining risk and licensing assessment.

The release is not security-certified or production-ready.

OCI image distribution remains deferred.

No upstream security patches or new application
compilations were introduced during final documentation.
