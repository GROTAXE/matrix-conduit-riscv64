# Installation and Removal

Use only approved artifacts in an isolated evaluation environment.

Do not replace an existing production homeserver.

Checksums verify integrity but do not independently authenticate the publisher.

### Verify downloads

Download the desired native package and SHA256SUMS
from the same GitHub release into one directory.

Confirm that the selected package is reported as OK.
Do not proceed after a verification failure.

```sh
sha256sum -c --ignore-missing SHA256SUMS
```

### TAR.GZ

Run from the directory containing the downloaded archive.

```sh
mkdir -p "$HOME/conduit-preview"

tar -xzf matrix-conduit-0.10.17-linux-riscv64.tar.gz \
    -C "$HOME/conduit-preview" && \
cd "$HOME/conduit-preview/matrix-conduit-0.10.17-linux-riscv64" && \
printf '%s  %s\n' '46b142791c2ba9ce400ae3a0a525cdbc7df4e825f7aaa234c3d213f05175b65d' ./bin/conduit | sha256sum -c - && \
./bin/conduit --version
```

### Debian package

Use a compatible disposable Debian or Ubuntu environment.
Check for an existing Conduit installation first.

```sh
dpkg-deb -I matrix-conduit-riscv64_0.10.17-1_riscv64.deb
command -v conduit || true
dpkg-query -S /usr/bin/conduit 2>/dev/null || true
```

Do not proceed if an existing installation would be affected.

```sh
sudo apt install ./matrix-conduit-riscv64_0.10.17-1_riscv64.deb
/usr/bin/conduit --version
```

Expected version:

    conduit 0.10.17

Package installation does not automatically configure
or start a homeserver.

## Documentation on Minimal Debian Images

Some minimal images exclude documentation during dpkg installation.

The following method was validated with required dependencies already installed:

```sh
sudo dpkg \
    --path-include='/usr/share/doc/matrix-conduit-riscv64' \
    --path-include='/usr/share/doc/matrix-conduit-riscv64/*' \
    -i matrix-conduit-riscv64_0.10.17-1_riscv64.deb
```

Verify documentation integrity:

```sh
cd /usr/share/doc/matrix-conduit-riscv64/compliance
sha256sum -c SHA256SUMS
```

## Removal

For TAR.GZ, remove the extracted application files when no longer required.

For DEB:

```sh
sudo apt remove matrix-conduit-riscv64
```

Full package removal was also validated using dpkg --purge.

Database and configuration cleanup are separate operations.

No systemd service is installed automatically.

See [Upgrade and Rollback](UPGRADE-ROLLBACK.md).
