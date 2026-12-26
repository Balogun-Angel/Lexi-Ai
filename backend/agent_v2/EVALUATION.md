# Evaluation

Angel built and tested a Claude API tool-use agent for LexiAI document question answering. She removed the API key previously because she was paying for usage herself, then reconnected it and tested the agent live again locally on December 26, 2026: the endpoint answered normally and used its document-search tool when asked about document content.

`agent_v2` is isolated from the main LexiAI application in `backend/app/`, whose retrieval pipeline (all-MiniLM-L6-v2 embeddings, PostgreSQL, pgvector) searches uploaded PDFs and returns citation-grounded answers.

The 30-question harness in `evaluate.py` covers grounding, tool choice, refusal, prompt injection, and edge cases. Unit tests in `test_agent.py` pass locally.
