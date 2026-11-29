# Native Compilation Benchmark

## Compilation duration

| Build | Cargo duration | Wall time | User CPU time | System CPU time |
|---|---|---|---|---|
| Engineering run 1 | 192m34s | 192m35.112s | 708m35.384s | 17m0.395s |
| Engineering run 2 | 185m04s | 185m5.349s | 679m30.055s | 16m37.273s |
| Final release build | 186m43s | 186m44.321s | 686m27.045s | 16m51.235s |

## Compilation Summary

| Metric | Duration |
|---|---|
| Final release compilation | 3h 06m 43s |
| Minimum observed duration | 3h 05m 04s |
| Maximum observed duration | 3h 12m 34s |
| Mean observed duration | 3h 08m 07s |
| Observed duration range | 7m 30s |

These runs used different path-normalization configurations.
They are not a controlled comparison under identical conditions.

## Resource policy

- Cargo jobs: 4.
- CPU quota: 600 percent.
- MemoryHigh: 3584 MiB.
- MemoryMax: 4608 MiB.
- MemorySwapMax: 1536 MiB.
- Nice: 5.

## Build 001 telemetry

Samples: 762.

| Metric | Result |
|---|---:|
| Cluster 0 minimum | 40 C |
| Cluster 0 average | 64.72 C |
| Cluster 0 maximum | 77 C |
| Cluster 1 minimum | 39 C |
| Cluster 1 average | 65.52 C |
| Cluster 1 maximum | 78 C |
| Peak cgroup memory | 3758686208 bytes |
| Minimum available system memory | 2304 MiB |
| OOM kills | 0 |
| CPU quota throttling events | 0 |

## Build 002 telemetry

Peak cgroup memory: 3758620672 bytes.
OOM kills: 0.
CPU quota throttling events: 0.

## Interpretation

The physical RISC-V reference platform completed
three native release compilations.

These measurements describe compilation performance,
not Matrix homeserver throughput.

Observed CPU frequency samples do not establish the
absence of thermal throttling between measurements.

CPU quota throttling is distinct from thermal throttling.

Complete Build 003 thermal aggregates are not included
in this report.

The builds used different path-normalization settings.
They are not a controlled bit-for-bit reproducibility test.
