# kukkiri-runpod

Pre-installed [kukkiri](https://github.com/treehog2/kukkiri) Docker image built on top of `runpod/pytorch:1.0.2-cu1281-torch280-ubuntu2404` for Runpod GPU pods.

- **Image:** `ghcr.io/gourab0002/kukkiri-runpod:latest`
- **Install path:** `/opt/kukkiri` (with `/opt/kukkiri/.venv/bin/kukkiri` symlinked to `/usr/local/bin/kukkiri`) so Runpod's `/workspace` mount never hides the installation.
- **Weights:** Downloaded automatically on first run into `/workspace/.cache/kukkiri/weights` (`KUKKIRI_WEIGHTS`) to avoid filling the container disk and to keep the Docker image slim.
- **Usage on any pod:**
  ```bash
  kukkiri restore /workspace/input.mp4 --model kiyo-ltx-v1.2
  ```
