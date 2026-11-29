ARG BASE_IMAGE=debian@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0
FROM ${BASE_IMAGE}

LABEL org.opencontainers.image.title="Matrix Conduit RISC-V Port by GROTAXE"
LABEL org.opencontainers.image.version="0.10.17-rv64.1"
LABEL org.opencontainers.image.description="Independent Matrix Conduit distribution for RISC-V GNU/Linux"
LABEL org.opencontainers.image.source="https://github.com/GROTAXE/matrix-conduit-riscv64"

RUN apt-get update &&     apt-get install -y --no-install-recommends         ca-certificates libstdc++6 libgcc-s1 &&     rm -rf /var/lib/apt/lists/*

COPY --chown=0:0 --chmod=0755 conduit /usr/local/bin/conduit
COPY --chown=0:0 compliance/ /usr/share/doc/matrix-conduit/compliance/

RUN mkdir -p /var/lib/conduit /etc/conduit &&     chown 65534:65534 /var/lib/conduit

ENV CONDUIT_CONFIG=/etc/conduit/conduit.toml

WORKDIR /var/lib/conduit

EXPOSE 6167

USER 65534:65534

ENTRYPOINT ["/usr/local/bin/conduit"]
