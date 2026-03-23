# arXiv Paper Curator

A production-grade RAG (Retrieval-Augmented Generation) system that automatically ingests academic papers from arXiv, indexes them with hybrid keyword + semantic search, and answers research questions using a locally hosted LLM — grounded in the actual papers, with source citations.

---

## The Problem

Hundreds of new papers land on arXiv every single day. Staying on top of relevant research is a losing battle:

- **Google Scholar** returns thousands of noisy results.
- **arXiv's search** only matches keywords — it misses semantic relationships.
- **ChatGPT** hallucinates citations and has a knowledge cutoff.

This system fixes that by building a private, end-to-end research assistant that fetches papers, understands their content, and gives you grounded answers.

---

## Architecture

```
arXiv API  ──▶  Airflow DAG  ──▶  PDF Parser (Docling)
                                        │
                    ┌───────────────────┤
                    ▼                   ▼
              PostgreSQL          OpenSearch
             (metadata)        (BM25 + vector)
                    │                   │
                    └────────┬──────────┘
                             ▼
                     FastAPI (Hybrid Search)
                             │
                             ▼
                      Ollama (Local LLM)
                             │
                ┌────────────┼────────────┐
                ▼            ▼            ▼
           Gradio UI    Telegram Bot   Langfuse
           (chat)       (mobile)      (tracing)
```

---

## Tech Stack

| Layer | Tool | Purpose |
|-------|------|---------|
| API | FastAPI | Async REST backend with auto-generated docs |
| Database | PostgreSQL 16 | Structured paper metadata with JSONB |
| Search Engine | OpenSearch 2.19 | BM25 keyword + kNN vector hybrid search |
| Orchestration | Apache Airflow 3.0 | Scheduled data ingestion pipelines |
| LLM | Ollama (LLaMA 3.2) | Local inference — private, no API costs |
| Embeddings | Jina AI | Multilingual dense vector embeddings |
| PDF Parsing | Docling | Scientific document structure extraction |
| Observability | Langfuse | Request tracing, latency & token tracking |
| Cache | Redis | Sub-millisecond response caching |
| Agent Framework | LangGraph | Multi-step agentic RAG with state management |
| Frontend | Gradio | Web-based chat interface |
| Mobile | Telegram Bot | Conversational access from any device |
| Containers | Docker Compose | Single-command service orchestration |
| Dev Tooling | UV, Ruff, MyPy, Pytest | Package management, linting, types, tests |

---

## Features

- **Automated Ingestion** — Airflow-scheduled pipeline fetches, parses, and indexes arXiv papers daily.
- **Hybrid Search** — Combines BM25 keyword scoring with dense vector similarity via Reciprocal Rank Fusion.
- **Grounded Answers** — LLM responses cite specific papers and sections; refuses to answer when context is insufficient.
- **Streaming Responses** — Server-Sent Events for real-time token-by-token output.
- **Agentic RAG** — LangGraph workflow with guardrails, document grading, query rewriting, and adaptive retrieval.
- **Production Monitoring** — Langfuse tracing for every query; Redis caching for repeat questions.
- **Mobile Access** — Telegram bot for on-the-go research queries.
- **Fully Local** — Runs entirely on your machine with Docker. No cloud dependencies.

---

## Quick Start

### Prerequisites

- Python 3.12+
- [UV](https://docs.astral.sh/uv/getting-started/installation/) package manager
- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (with Docker Compose)
- 8 GB+ RAM, 20 GB+ free disk space

### Setup

```bash
# Clone
git clone https://github.com/<your-username>/arxiv-paper-curator.git
cd arxiv-paper-curator

# Configure
cp .env.example .env
# Edit .env — defaults work for local dev; add Jina API key for hybrid search

# Install Python dependencies
uv sync

# Start all services
docker compose up --build -d

# Verify
curl http://localhost:8000/health
```

### Services

| Service | URL | Description |
|---------|-----|-------------|
| API Docs (Swagger) | http://localhost:8000/docs | Interactive API explorer |
| Gradio Chat | http://localhost:7861 | Research Q&A interface |
| Airflow | http://localhost:8080 | Pipeline dashboard |
| OpenSearch Dashboards | http://localhost:5601 | Search engine explorer |
| Langfuse | http://localhost:3000 | Observability dashboard |

---

## API Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/health` | GET | Service health check |
| `/api/v1/papers` | GET | List ingested papers |
| `/api/v1/papers/{id}` | GET | Get a specific paper |
| `/api/v1/search` | POST | BM25 keyword search |
| `/api/v1/hybrid-search` | POST | Hybrid keyword + vector search |
| `/api/v1/ask` | POST | RAG question answering |
| `/api/v1/stream` | GET | Streaming RAG responses (SSE) |
| `/api/v1/agentic-ask` | POST | Agentic RAG with reasoning trace |

---

## Project Structure

```
arxiv-paper-curator/
├── src/
│   ├── routers/            # API endpoint definitions
│   ├── services/           # Business logic (search, LLM, agents, cache)
│   ├── models/             # SQLAlchemy database models
│   ├── schemas/            # Pydantic request/response schemas
│   ├── repositories/       # Database access layer
│   └── config.py           # Environment-based configuration
├── airflow/dags/           # Airflow DAG definitions
├── notebooks/              # Exploration and testing notebooks
├── tests/                  # Pytest test suite
├── .env.example            # Environment variable template
├── compose.yml             # Docker Compose service definitions
├── Dockerfile              # Application container
├── pyproject.toml          # Python project metadata & tooling config
├── Makefile                # Developer convenience commands
└── README.md
```

---

## Development

```bash
make help          # Show all available commands
make start         # Start all Docker services
make stop          # Stop all services
make health        # Check service health
make setup         # Install Python deps
make format        # Auto-format code (Ruff)
make lint          # Lint + type check
make test          # Run test suite
make test-cov      # Tests with coverage report
make clean         # Tear down everything
```

---

## License

[MIT](LICENSE)
