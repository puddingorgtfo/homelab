# AI

Language models that run on my own hardware, a chat page for them, and a search index for notes.

## Services

| Service | Description | Port |
|---------|-------------|------|
| [Ollama](ollama/) | Downloads and runs open models (Llama, Qwen, DeepSeek and others) | 11434, inside Docker |
| [Open WebUI](ollama/) | Chat page for those models, in the same compose stack | 8080, inside Docker |
| [Qdrant](qdrant/) | Vector database: finds text by meaning instead of exact words | 6333 |

## Notes

- Start Ollama before Qdrant: its stack creates a network they share.
- Qdrant needs a `QDRANT_API_KEY` in its `.env` file: any long random string. Programs send it with every request.
- Ollama runs on an Nvidia GPU here. If there is none, remove the GPU block from the compose file and it uses the
  CPU, which is much slower.
- Open WebUI can use several Ollama servers at once. The first is the GPU one in this stack. A second one, on the
  CPU, runs models that are too large for the GPU.
- Qdrant holds the index for a small research assistant. Every 15 minutes an n8n workflow picks up new and changed
  notes from a folder, turns them into embeddings with the `nomic-embed-text` model, and stores them.
- Models are stored on the NAS under `/mnt/nas/ollama/models`. They can be several GB each.
- Get a model with `docker exec -it ollama ollama pull llama3.2`.
- `OLLAMA_KEEP_ALIVE=24h` keeps a loaded model in memory for a day, so the next answer starts quickly.
