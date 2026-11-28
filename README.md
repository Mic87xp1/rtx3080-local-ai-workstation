# RTX 3080 Local AI Workstation & Hybrid Routing Gateway

A reproducible, VRAM-budgeted local AI workstation setup built around an **NVIDIA RTX 3080 (10 GB GDDR6X)**, **Ollama**, **LiteLLM Proxy**, and **Open WebUI**.

Designed for software engineering workflows (Java / Spring Boot / JUnit 5 / shell scripting) and daily multimodal chat, this architecture keeps 12B-parameter reasoning models strictly inside 10 GB of VRAM—avoiding PCIe system-RAM spillover—while automatically falling back to Google Gemini when context limits or timeouts are reached.

## Architecture

```mermaid
flowchart LR
    subgraph Clients
        OW[Open WebUI<br/>Docker :3000]
        IDE[IntelliJ IDEA<br/>Cline / Continue]
    end

    subgraph Workstation["Linux Host (Ryzen 5 3600X · 32GB DDR4 · RTX 3080 10GB)"]
        GW[LiteLLM Proxy<br/>systemd :4000]
        OL[Ollama Runtime<br/>Native :11434]
    end

    Cloud[(Google Gemini API<br/>Hybrid / Fallback)]

    OW -->|OpenAI API /v1| GW
    IDE -->|LAN / VPN :4000/v1| GW
    GW -->|Local Inference| OL
    GW -.->|Timeout / Fallback| Cloud
```

## Hardware & Runtime Environment

| Component | Specification | Design Role |
| :--- | :--- | :--- |
| **GPU** | NVIDIA GeForce RTX 3080 (10 GB VRAM) | Primary inference engine; strict 10 GB VRAM budget |
| **CPU** | AMD Ryzen 5 3600X (6C / 12T) | Host orchestration, Docker & native proxy |
| **RAM / Board** | 32 GB DDR4 · MSI X470 Gaming Plus Max | High-capacity buffer for OS and containers |
| **Inference Engine** | Ollama (native Linux service) | Direct CUDA access on `127.0.0.1:11434` |
| **API Gateway** | LiteLLM Proxy (`systemd` user unit) | Model routing, parameters & fallback on `0.0.0.0:4000` |
| **Web Interface** | Open WebUI (Docker) | Chat UI on `:3000` connected via `host.docker.internal` |

## Model Tiers & VRAM Budgeting

To prevent severe token-per-second degradation caused by offloading KV cache layers to system DDR4 RAM, every local model is sized and context-capped to fit completely inside the RTX 3080's 10 GB VRAM:

| LiteLLM Alias | Underlying Ollama Model | Params / Quant | `num_ctx` | Primary Use Case |
| :--- | :--- | :--- | :--- | :--- |
| `chat-gemma4` | `gemma4:latest` | Multimodal | Default | Daily general chat & image analysis |
| `coding-architect-opus` | `gemma4-12b-agentic` | 12B (`Q4_K_M`, ~7.38 GB) | `12288` | Deep debugging, architecture & agentic IDE tasks |
| `coding-fast` | `junit-fast-1.5b` | 1.5B (`Q4_K_M`) | `8192` | Sub-second JUnit 5 boilerplate & quick snippets |
| `gemini-hybrid` | `gemini/gemini-2.5-flash` | Cloud | Cloud | High-speed cloud routing & automatic fallback |

### Tuning Notes for `coding-architect-opus`
* **Context Cap (`num_ctx: 12288`):** Leaves ~2.6 GB of VRAM headroom on top of the 7.38 GB model weights for CUDA context and KV cache without spilling into system RAM.
* **Repetition Control (`repeat_penalty: 1.1`):** Prevents degenerative token loops during extended `<think>...</think>` reasoning traces.
* **Extended Timeout (`timeout: 90`):** Accommodates multi-step reasoning blocks before triggering the Gemini fallback.

## Setup & Deployment

### 1. Clone Repository & Configure Environment
```bash
git clone https://github.com/Mic87xp1/rtx3080-local-ai-workstation.git
cd rtx3080-local-ai-workstation
cp .env.example .env
# Edit .env with your LITELLM_MASTER_KEY and GEMINI_API_KEY
```

### 2. Provision Local Ollama Models
Ensure native Ollama is installed and running, then execute the provisioning script:
```bash
chmod +x scripts/pull-models.sh
./scripts/pull-models.sh
```

### 3. Install & Start LiteLLM as a `systemd` User Service
```bash
mkdir -p ~/litellm-rtx3080
python3 -m venv ~/litellm-rtx3080/venv
~/litellm-rtx3080/venv/bin/pip install 'litellm[proxy]'

cp litellm/config.yaml ~/litellm-rtx3080/config.yaml
cp .env ~/litellm-rtx3080/.env

mkdir -p ~/.config/systemd/user
cp systemd/litellm-rtx3080.service ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable --now litellm-rtx3080.service
```

Verify the proxy is active and inspect the OpenAPI documentation at `http://localhost:4000/docs`:
```bash
systemctl --user status litellm-rtx3080.service
```

### 4. Launch Open WebUI
```bash
docker compose --env-file .env -f docker/docker-compose.yml up -d
```
Access the web interface at `http://localhost:3000`. All four LiteLLM model aliases will appear automatically in the model selector.

## IDE Integration

See [docs/intellij-integration.md](docs/intellij-integration.md) for instructions on connecting **IntelliJ IDEA** (Cline, Continue, DevoxxGenie) to this workstation over LAN or VPN.

## License

MIT