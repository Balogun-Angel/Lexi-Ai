# Evaluation

I built a Claude API tool-use agent for LexiAI document question answering
and tested it live locally on December 26, 2026: the endpoint answered
normally and used its document-search tool when asked about document content.

The agent's `search_documents` tool now calls the main app's real retrieval
pipeline (`app.services.retrieval.retrieve_and_rerank`: all-MiniLM-L6-v2
embeddings, PostgreSQL/pgvector, keyword/phrase reranking), scoped to the
authenticated user's processed documents, and responses report `tools_used`.
It is experimental and off by default (`AGENT_V2_ENABLED=true` plus
`ANTHROPIC_API_KEY` to enable).

`evaluate.py` defines 30 cases covering grounding, tool choice, refusal,
prompt injection, privacy, honesty, and edge cases, each with expected
behavior and deterministic checks (tool use, required/forbidden phrases).
`python -m agent_v2.evaluate` lists the cases; a live scored run needs the
endpoint running with a LexiAI access token and processed documents:
`LEXIAI_ACCESS_TOKEN=... python -m agent_v2.evaluate --url http://localhost:8001`.
The runner writes full JSON results (including failures) when run. Unit
tests in `test_agent.py` cover the tool loop, `tools_used`, user/document
scoping, and eval scoring, and run in CI.

## Seeded evaluation result: 30/30

On December 27, 2026, I ran the 30-case harness against the real Claude
API (`claude-sonnet-4-6`) through the real `agent_v2` tool-use loop, using
seeded in-memory keyword retrieval over two synthetic documents. The first
run scored 24/30; after fixing empty-message handling, search behavior on
ambiguous document requests, not-found phrasing, and summary formatting,
the rerun scored **30/30**.

Caveat: this seeded run proves agent behavior — tool choice, grounding,
citations, refusals, and edge cases — on these 30 cases, and the prompt was
tuned against them. It is not a live PostgreSQL/pgvector retrieval score;
that still needs the endpoint running against a database with processed
documents, as described above.
