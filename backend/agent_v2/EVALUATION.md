# Evaluation

I built and tested a Claude API tool-use agent for LexiAI document question answering. I tested the agent live locally on December 26, 2026: the endpoint answered normally and used its document-search tool when asked about document content.

`agent_v2` is isolated from the main LexiAI application in `backend/app/`, whose retrieval pipeline (all-MiniLM-L6-v2 embeddings, PostgreSQL, pgvector) searches uploaded PDFs and returns citation-grounded answers. The agent is experimental, off by default, and not wired into the main app yet.

The 30-question evaluation set in `evaluate.py` covers grounding, tool choice, refusal, prompt injection, and edge cases. I have not published scored results for this set. Unit tests in `test_agent.py` pass locally.
