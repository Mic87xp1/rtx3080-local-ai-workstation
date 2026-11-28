#!/usr/bin/env bash
set -euo pipefail

echo "[1/3] Pulling multimodal general chat model (gemma4:latest)..."
ollama pull gemma4:latest

echo "[2/3] Pulling Gemma 4 12B Agentic v2 (Q4_K_M) from Hugging Face..."
HF_MODEL="hf.co/yuxinlu1/gemma-4-12B-agentic-fable5-composer2.5-v2-3.5x-tau2-GGUF:Q4_K_M"
ollama pull "${HF_MODEL}"
ollama cp "${HF_MODEL}" gemma4-12b-agentic

echo "[3/3] Creating fast coding alias (junit-fast-1.5b)..."
ollama pull qwen2.5-coder:1.5b
ollama cp qwen2.5-coder:1.5b junit-fast-1.5b

echo "All models provisioned successfully."
ollama list