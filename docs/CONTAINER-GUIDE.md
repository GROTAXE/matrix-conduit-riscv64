# Container Guide

The original linux/riscv64 OCI candidate passed local runtime validation.

The validated image predates the removal of its general
Apache-2.0 image-level license annotation.

The current Dockerfile omits that annotation.

The existing validated image was not rebuilt after this
metadata-only source change.

Public distribution of that image remains deferred pending security and corresponding-source compliance.

## Local Image Creation

Use an approved and verified native release archive.

From the repository root:

```bash
RELEASE_ARCHIVE=/path/to/verified/matrix-conduit-0.10.17-linux-riscv64.tar.gz

CONTEXT="$(mktemp -d)"
EXTRACT="$(mktemp -d)"

tar -xzf "$RELEASE_ARCHIVE" -C "$EXTRACT"

EXTRACTED="$EXTRACT/matrix-conduit-0.10.17-linux-riscv64"

printf '%s  %s\n' \
    '46b142791c2ba9ce400ae3a0a525cdbc7df4e825f7aaa234c3d213f05175b65d' "$EXTRACTED/bin/conduit" | sha256sum -c -

(
    cd "$EXTRACTED/compliance"
    sha256sum -c SHA256SUMS
)

install -m 0755 "$EXTRACTED/bin/conduit" "$CONTEXT/conduit"

cp -a "$EXTRACTED/compliance" "$CONTEXT/compliance"

install -m 0644 packaging/oci/Dockerfile "$CONTEXT/Dockerfile"

docker build \
    --platform linux/riscv64 \
    --build-arg "BASE_IMAGE=$(cat packaging/oci/BASE_IMAGE)" \
    -t matrix-conduit-riscv64:local-preview \
    "$CONTEXT"
```

The base image is pinned, but individual Debian runtime package versions are not all pinned.

A later image build may have a different package inventory.

## Isolated Evaluation

```sh
docker run --rm \
    --name conduit-rv64-preview \
    --pull=never \
    --platform linux/riscv64 \
    --network none \
    --read-only \
    --cap-drop ALL \
    --security-opt no-new-privileges \
    --memory 1g \
    --cpus 2 \
    --pids-limit 256 \
    --tmpfs /tmp:rw,nosuid,nodev,size=512m,mode=1777 \
    --mount "type=bind,source=$(realpath config/conduit.example.toml),target=/etc/conduit/conduit.toml,readonly" \
    matrix-conduit-riscv64:local-preview
```

No host ports are published.

The test database is temporary.

The image runs as UID/GID 65534.

From another terminal:

```sh
docker exec conduit-rv64-preview id

docker exec conduit-rv64-preview \
    test -f /tmp/conduit-db/CURRENT

docker stop -t 30 conduit-rv64-preview
```

Persistent volume operation was not exercised in the original runtime smoke test.

Redistribution requires separate security and license compliance review.
