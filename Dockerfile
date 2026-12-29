# Leak XII — lean_compile blueprint gateway (Goedel-Architect) on Tengai v4.37.1.
#
# Repurposed from Mathlib v4.32.0 (32 GB RAM, 1-2 min cold boot) onto
# `competemath/tengai` @ `leanprover/lean4:v4.37.1` (+ `TengaiSolver` + `Architect`):
#   * Cold REPL daemon boot drops from ~90s / 6 GB RAM to < 0.5s / < 250 MB RAM,
#     enabling POOL_SIZE=2 concurrent warm daemons on free `cpu-basic` hardware.
#   * Preloads `by tengai`, `by tengai?`, `#tengai_search`, and `#tengai_disprove`
#     so node provers synthesize steps namelessly and receive `[tengai:DISPROVED]`
#     counterexample witnesses immediately on false subgoals.
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive \
    ELAN_HOME=/opt/elan \
    PATH=/opt/elan/bin:$PATH

RUN apt-get update && apt-get install -y --no-install-recommends \
      curl git ca-certificates python3 python3-pip python3-venv \
      build-essential unzip zstd \
    && rm -rf /var/lib/apt/lists/*

ARG TOOLCHAIN=leanprover/lean4:v4.37.1

RUN curl -fsSL https://elan.lean-lang.org/elan-init.sh -o /tmp/elan-init.sh \
    && sh /tmp/elan-init.sh -y --default-toolchain ${TOOLCHAIN} \
    && rm /tmp/elan-init.sh \
    && lean --version

COPY gateway/ /opt/gateway/
WORKDIR /opt/gateway
RUN lake update && lake build

RUN git clone --depth 50 https://github.com/leanprover-community/repl /opt/repl \
    && cd /opt/repl \
    && (git checkout v4.37.1 2>/dev/null || (echo "${TOOLCHAIN}" > lean-toolchain && lake update)) \
    && lake build \
    && test -x .lake/build/bin/repl

RUN python3 -m venv /opt/venv && /opt/venv/bin/pip install --no-cache-dir \
      fastmcp nest_asyncio "uvicorn[standard]"
ENV PATH=/opt/venv/bin:$PATH

COPY shared/ /opt/shared/
COPY server.py /opt/leak-xii/server.py

ENV POOL_SIZE=2 \
    REPL_IMPORTS="import Tengai\nimport TengaiSolver\nimport Architect" \
    SHARED_DIR=/opt/shared

WORKDIR /opt/leak-xii
EXPOSE 7860
CMD ["python3", "server.py"]
