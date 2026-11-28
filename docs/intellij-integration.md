# IntelliJ IDEA Integration Guide

Because LiteLLM binds to `0.0.0.0:4000`, any laptop on your local LAN or VPN mesh (e.g., WireGuard / NordVPN Meshnet) can offload heavy LLM inference to the RTX 3080 workstation.

## Connection Parameters

* **Provider Type:** OpenAI Compatible
* **Base URL:** `http://<WORKSTATION_IP>:4000/v1`
* **API Key:** Value of `LITELLM_MASTER_KEY` from `.env`

## Recommended Plugin Setup

### 1. Cline (Multi-File Agentic Refactoring & Debugging)
1. Open **Settings > Tools > Cline**.
2. Set **API Provider** to `OpenAI Compatible`.
3. Enter the **Base URL** (`http://<WORKSTATION_IP>:4000/v1`) and your `LITELLM_MASTER_KEY`.
4. Set **Model ID** to `coding-architect-opus`.
5. Increase the request timeout in plugin settings to at least `90000` ms to allow `<think>...</think>` reasoning blocks to complete.

### 2. Continue / DevoxxGenie (Inline Autocomplete & Quick JUnit 5 Tests)
1. Open the plugin's custom OpenAI provider configuration.
2. Add two models pointing to `http://<WORKSTATION_IP>:4000/v1`:
   * `coding-fast` for low-latency boilerplate, Javadoc, and JUnit 5 test generation.
   * `coding-architect-opus` for architectural analysis and complex Spring Boot troubleshooting.