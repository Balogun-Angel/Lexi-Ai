# LexiAI Claude Agent (experimental)

Claude API tool-use agent whose `search_documents` tool calls the main app's
real retrieval pipeline (`app.services.retrieval.retrieve_and_rerank`:
all-MiniLM-L6-v2 embeddings, PostgreSQL/pgvector, keyword/phrase reranking).
Search is scoped to the authenticated user: requested document ids must
belong to that user and be `processed`, matching the main chat API. Responses
include `tools_used` listing every tool actually executed.

Off unless `AGENT_V2_ENABLED=true` and `ANTHROPIC_API_KEY` are set.
Run from `backend/`: `uvicorn agent_v2.main:app --port 8001`
Request: `POST /api/agent/v2/chat` with a LexiAI bearer token and
`{"message": "...", "document_ids": ["<uuid>"]}` (ids optional; defaults to
all of the user's processed documents).

Tests (no network/DB/key needed): `python -m pytest agent_v2/test_agent.py`
Evaluation: `python -m agent_v2.evaluate` lists the 30 cases with expected
behavior; add `--url http://localhost:8001` with `LEXIAI_ACCESS_TOKEN` (and
optional `LEXIAI_DOCUMENT_IDS`) for a live scored run.
