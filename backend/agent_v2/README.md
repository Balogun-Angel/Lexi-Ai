# LexiAI Claude Agent (isolated)
Separate Claude API tool-use agent. Does not modify existing code. Off unless AGENT_V2_ENABLED=true and ANTHROPIC_API_KEY set.
Run: uvicorn agent_v2.main:app --port 8001
Delete: remove backend/agent_v2 folder.
