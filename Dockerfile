FROM runpod/pytorch:1.0.2-cu1281-torch280-ubuntu2404

ENV DEBIAN_FRONTEND=noninteractive \
    PIP_NO_CACHE_DIR=1 \
    NVIDIA_DRIVER_CAPABILITIES=all \
    KUKKIRI_WEIGHTS=/workspace/.cache/kukkiri/weights

# System tools + compiler/headers needed by kiyo-ltx (torch.compile) and media transfers
RUN apt-get update && apt-get install -y --no-install-recommends \
        ffmpeg \
        tmux \
        aria2 \
        git \
        curl \
        openssh-client \
        ca-certificates \
        build-essential \
        python3-dev \
        python3-venv \
    && rm -rf /var/lib/apt/lists/*

# Install kukkiri into /opt/kukkiri (NOT /workspace, which Runpod mounts over at pod start)
RUN git clone --depth 1 https://github.com/treehog2/kukkiri.git /opt/kukkiri && \
    python3 -m venv /opt/kukkiri/.venv && \
    /opt/kukkiri/.venv/bin/python -m pip install --no-cache-dir --disable-pip-version-check -q --upgrade pip && \
    /opt/kukkiri/.venv/bin/python -m pip install --no-cache-dir --disable-pip-version-check -r /opt/kukkiri/packaging/linux/requirements-torch.txt && \
    /opt/kukkiri/.venv/bin/python -m pip install --no-cache-dir --disable-pip-version-check -r /opt/kukkiri/packaging/linux/requirements-base.txt && \
    /opt/kukkiri/.venv/bin/python -m pip install --no-cache-dir --disable-pip-version-check --no-deps -r /opt/kukkiri/packaging/linux/requirements-nodeps.txt && \
    /opt/kukkiri/.venv/bin/python -m pip install --no-cache-dir --disable-pip-version-check --no-deps /opt/kukkiri && \
    ln -sf /opt/kukkiri/.venv/bin/kukkiri /usr/local/bin/kukkiri

# Build-time smoke test (CPU-only runner, so check spec for CUDA-driver-linked modules)
RUN kukkiri --help > /dev/null && \
    /opt/kukkiri/.venv/bin/python -c "import importlib.util, torch, torchvision, av, ltx_core, ltx_pipelines, kukkiri; assert all(importlib.util.find_spec(m) for m in ('rfdetr', 'tensorrt', 'torch_tensorrt', 'PyNvVideoCodec', 'torchaudio')); print('Verified kukkiri + torch', torch.__version__)"

WORKDIR /workspace
