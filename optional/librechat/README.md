# Optional Module: LibreChat + Video MCP Servers

This optional module replaces or complements Open WebUI with **LibreChat**, enabling multi-agent workflows, large media file uploads (up to 1 GB per file), and native **Model Context Protocol (MCP)** tool execution over Server-Sent Events (SSE).

## Architecture Overview

```mermaid
flowchart LR
    LC[LibreChat UI<br/>Docker :3080] -->|OpenAI API /v1| GW[LiteLLM Proxy<br/>Host :4000]
    LC <-->|MongoDB :27017| DB[(chat-mongodb)]
    LC <-->|MCP SSE :8090 / :8091| MCP[librechat-video-mcp<br/>Python + FFmpeg]
    GW -->|Local GPU| OL[Ollama<br/>RTX 3080]
    GW -.->|Fallback| Cloud[(Gemini API)]
```

* **LibreChat (`:3080`):** Connects to the host's LiteLLM gateway via `http://host.docker.internal:4000/v1` and exposes all RTX 3080 + Gemini model tiers.
* **MongoDB (`127.0.0.1:27017`):** Stores chat history, presets, and custom Agent Builder definitions.
* **Video MCP Sidecar (`video-mcp`):** A `python:3.11-slim` + `ffmpeg` container exposing two SSE MCP endpoints on the internal Docker bridge network:
  * `video-extractor` (`http://video-mcp:8090/sse`): Full keyframe extraction, metadata inspection, and clip slicing.
  * `video-extractor-simple` (`http://video-mcp:8091/sse`): Lightweight wrapper for quick single-frame or summary extractions.

## Quick Start

1. **Ensure the host LiteLLM service is running** on port `4000` (see root `README.md`).
2. **Start LibreChat and MongoDB** using the `.env` file from the repository root:
   ```bash
   docker compose --env-file ../../.env -f optional/librechat/docker-compose.yml up -d
   ```
3. **Open LibreChat** at `http://localhost:3080`, register your local admin account, and select **RTX 3080** from the endpoint dropdown.

*(Note: If you deploy a custom `video-mcp` container with FFmpeg/Python SSE servers, uncomment the `video-mcp` service in `docker-compose.yml` so LibreChat resolves `http://video-mcp:8090/sse` and `http://video-mcp:8091/sse` automatically).*

## Recommended Agent Builder Presets

Create the following three agents in LibreChat's **Agent Builder** panel to match each model tier's capabilities:

### 1. `Video Frame Extractor` (Multimodal + MCP)
* **Provider / Model:** `LiteLLM RTX 3080` → `chat-gemma4`
* **Why this model:** Uses the base `ollama/gemma4:latest` checkpoint, which preserves the native vision projector (`mmproj`) required to inspect extracted frames (unlike text-only fine-tunes such as `gemma4-12b-agentic`).
* **Attached MCP Tools:** `video-extractor`, `video-extractor-simple`
* **Workflow:** Upload a video file (`.mp4`, `.mov`, `.mkv`, `.webm` up to 1 GB) directly in chat. The agent invokes the MCP SSE tool to extract keyframes via FFmpeg and visually analyzes the resulting frames.

### 2. `Gemini Hybrid Assistant` (Long Context & General Purpose)
* **Provider / Model:** `LiteLLM RTX 3080` → `gemini-hybrid`
* **Role:** High-speed cloud reasoning, long document synthesis, and general queries without consuming RTX 3080 VRAM.

### 3. `Coding Architect` (Deep Reasoning & Refactoring)
* **Provider / Model:** `LiteLLM RTX 3080` → `coding-architect-opus`
* **Role:** Multi-step Java / Spring Boot debugging, architectural planning, and shell scripting within the 12,288-token context window.