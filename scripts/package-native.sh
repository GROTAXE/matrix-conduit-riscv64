#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 5 ]]; then
    echo "Usage: $0 BINARY COMPLIANCE OUTPUT EPOCH SHA256"
    exit 1
fi

BIN="$(realpath "$1")"
LEGAL="$(realpath "$2")"

mkdir -p "$3"
OUT="$(realpath "$3")"

export SOURCE_DATE_EPOCH="$4"
EXPECTED_HASH="$5"

VERSION=0.10.17
RELEASE=0.10.17-rv64.1
PACKAGE=matrix-conduit-riscv64

TAR_NAME="matrix-conduit-$VERSION-linux-riscv64"
DEB_NAME="${PACKAGE}_${VERSION}-1_riscv64.deb"

echo "========== INPUT VALIDATION =========="

printf '%s  %s\n' "$EXPECTED_HASH" "$BIN" |
    sha256sum -c -

test "$("$BIN" --version)" = "conduit $VERSION"

(
    cd "$LEGAL"
    sha256sum -c SHA256SUMS --quiet
)

for NAME in "$TAR_NAME.tar.gz" "$DEB_NAME" SHA256SUMS; do
    if test -e "$OUT/$NAME"; then
        echo "ERROR: Output already exists: $NAME"
        exit 1
    fi
done

STAGE="$(mktemp -d "$OUT/.package-stage.XXXXXX")"

cleanup() {
    rm -rf -- "$STAGE"
}

trap cleanup EXIT

mkdir -p "$STAGE/output"

echo "========== TAR.GZ PREPARATION =========="

TAR_ROOT="$STAGE/tar/$TAR_NAME"

mkdir -p "$TAR_ROOT/bin"

install -m 0755 "$BIN" "$TAR_ROOT/bin/conduit"

cp -a "$LEGAL" "$TAR_ROOT/compliance"

cat > "$TAR_ROOT/README.md" <<'EOF'
# Matrix Conduit RISC-V Port by GROTAXE

Independent and unofficial distribution of Matrix Conduit.

Release: v0.10.17-rv64.1
Architecture: riscv64
ABI: LP64D

Distribution status: Technical Preview.

Not recommended for production deployment.
Use only in isolated evaluation environments.

## Verify the executable

    ./bin/conduit --version
    sha256sum -c SHA256SUMS

## Runtime requirements

GNU/Linux on compatible 64-bit RISC-V hardware.
Required symbol versions include GLIBC_2.38,
GLIBCXX_3.4.30 and CXXABI_1.3.11.

## Compliance

See the compliance directory for licenses, SBOM,
source availability and security limitations.
EOF

printf '%s  bin/conduit\n' "$EXPECTED_HASH" \
    > "$TAR_ROOT/SHA256SUMS"

find "$TAR_ROOT" -type d -exec chmod 0755 {} +
find "$TAR_ROOT" -type f -exec chmod 0644 {} +
chmod 0755 "$TAR_ROOT/bin/conduit"

echo "========== CREATE TAR.GZ =========="

tar \
    --sort=name \
    --format=gnu \
    --mtime="@$SOURCE_DATE_EPOCH" \
    --owner=0 \
    --group=0 \
    --numeric-owner \
    -C "$STAGE/tar" \
    -cf - "$TAR_NAME" |
    gzip -n -6 > "$STAGE/output/$TAR_NAME.tar.gz"

echo "========== DEB PREPARATION =========="

DEB_ROOT="$STAGE/deb"
DOC="$DEB_ROOT/usr/share/doc/$PACKAGE"

mkdir -p \
    "$DEB_ROOT/DEBIAN" \
    "$DEB_ROOT/usr/bin" \
    "$DOC"

install -m 0755 "$BIN" "$DEB_ROOT/usr/bin/conduit"

cp -a "$LEGAL" "$DOC/compliance"

install -m 0644 "$TAR_ROOT/README.md" "$DOC/README.md"

{
    echo "Upstream-Name: Matrix Conduit"
    echo "Source: https://gitlab.com/famedly/conduit"
    echo
    echo "Independent RISC-V distribution by GROTAXE."
    echo "Original third-party notices and licenses:"
    echo "  compliance/LICENSES/"
    echo
    cat "$LEGAL/LICENSE"
} > "$DOC/copyright"

INSTALLED_SIZE=$(du -sk "$DEB_ROOT/usr" | awk '{print $1}')

cat > "$DEB_ROOT/DEBIAN/control" <<EOF
Package: $PACKAGE
Version: $VERSION-1
Architecture: riscv64
Maintainer: GROTAXE <basssideprojects@gmail.com>
Installed-Size: $INSTALLED_SIZE
Section: net
Priority: optional
Depends: libc6 (>= 2.38), libstdc++6 (>= 12), libgcc-s1
Recommends: ca-certificates
Homepage: https://github.com/GROTAXE/matrix-conduit-riscv64
Description: Matrix Conduit homeserver for RISC-V GNU/Linux
 Independent and unofficial RISC-V distribution of Matrix Conduit.
 Technical Preview intended for isolated evaluation.
 Not recommended for production deployment.
EOF

find "$DEB_ROOT" -type d -exec chmod 0755 {} +
find "$DEB_ROOT" -type f -exec chmod 0644 {} +
chmod 0755 "$DEB_ROOT/usr/bin/conduit"

(
    cd "$DEB_ROOT"

    find usr -type f -print0 |
        LC_ALL=C sort -z |
        xargs -0 md5sum > DEBIAN/md5sums
)

chmod 0644 "$DEB_ROOT/DEBIAN/md5sums"

echo "========== CREATE DEB =========="

dpkg-deb \
    --root-owner-group \
    -Zgzip \
    -z6 \
    --build \
    "$DEB_ROOT" \
    "$STAGE/output/$DEB_NAME"

echo "========== PACKAGE REGRESSION =========="

mkdir -p "$STAGE/verify-tar" "$STAGE/verify-deb"

tar -xzf \
    "$STAGE/output/$TAR_NAME.tar.gz" \
    -C "$STAGE/verify-tar"

dpkg-deb -x \
    "$STAGE/output/$DEB_NAME" \
    "$STAGE/verify-deb"

for ARTIFACT in \
    "$STAGE/verify-tar/$TAR_NAME/bin/conduit" \
    "$STAGE/verify-deb/usr/bin/conduit"
do
    printf '%s  %s\n' "$EXPECTED_HASH" "$ARTIFACT" |
        sha256sum -c -

    test "$("$ARTIFACT" --version)" = \
        "conduit $VERSION"

    "$ARTIFACT" --version
done

echo "========== COMPLIANCE CONTENT REGRESSION =========="

diff -qr \
    "$LEGAL" \
    "$STAGE/verify-tar/$TAR_NAME/compliance"

diff -qr \
    "$LEGAL" \
    "$STAGE/verify-deb/usr/share/doc/$PACKAGE/compliance"

echo "COMPLIANCE CONTENT: PASS"

echo "========== DEB METADATA =========="

dpkg-deb -I "$STAGE/output/$DEB_NAME"

test "$(dpkg-deb -f \
    "$STAGE/output/$DEB_NAME" Architecture)" = riscv64

echo "========== PACKAGE OWNERSHIP CHECK =========="

python3 - "$STAGE/output/$TAR_NAME.tar.gz" \
    "$STAGE/output/$DEB_NAME" <<'PY'
import subprocess
import tarfile
import sys

def verify_members(archive):
    count = 0

    for member in archive:
        assert member.uid == 0, member.name
        assert member.gid == 0, member.name
        assert member.isfile() or member.isdir(), member.name

        assert not member.mode & 0o7000, member.name

        count += 1

    return count

with tarfile.open(sys.argv[1], "r:gz") as archive:
    count = verify_members(archive)

print("TAR.GZ members:", count)
print("TAR.GZ ownership: PASS")

for option in ["--fsys-tarfile", "--ctrl-tarfile"]:
    process = subprocess.Popen(
        ["dpkg-deb", option, sys.argv[2]],
        stdout=subprocess.PIPE
    )

    with tarfile.open(fileobj=process.stdout, mode="r|*") as archive:
        count = verify_members(archive)

    process.stdout.close()
    assert process.wait() == 0

    print(option, "members:", count)
    print(option, "ownership: PASS")
PY

echo "========== FINAL PACKAGE CHECKSUMS =========="

(
    cd "$STAGE/output"

    sha256sum "$TAR_NAME.tar.gz" "$DEB_NAME" \
        > SHA256SUMS

    sha256sum -c SHA256SUMS
)

echo "========== SAVE ACCEPTED PACKAGES =========="

mv \
    "$STAGE/output/$TAR_NAME.tar.gz" \
    "$STAGE/output/$DEB_NAME" \
    "$STAGE/output/SHA256SUMS" \
    "$OUT/"

ls -lh "$OUT"

echo "TAR.GZ PACKAGING: PASS"
echo "DEB PACKAGING: PASS"
echo "========== PACKAGING COMPLETE =========="
