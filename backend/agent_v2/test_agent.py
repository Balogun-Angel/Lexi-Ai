"""Tests for agent_v2: tool loop, user/document scoping, eval scoring.

No network, database, or API key needed: model, DB, and retriever are fakes.
"""
import os, sys, uuid
from types import SimpleNamespace

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
sys.path.insert(0, os.path.dirname(__file__))

import evaluate
import main as agent


def test_evaluate_has_30_cases_with_expected_behavior():
    assert len(evaluate.CASES) == 30
    assert all(case.expected for case in evaluate.CASES)
    assert len(evaluate.QUESTIONS) == 30


def _fake_model(script):
    calls = iter(script)
    return lambda messages: next(calls)


def test_tools_used_records_search_and_answer():
    script = [
        {"stop_reason": "tool_use", "content": [
            {"type": "tool_use", "id": "t1", "name": "search_documents",
             "input": {"query": "deadlines"}}]},
        {"stop_reason": "end_turn", "content": [
            {"type": "text", "text": "Deadline is May 1 (notes.pdf, page 3)."}]},
    ]
    seen = []
    result = agent.run_agent(
        "deadline?",
        search_fn=lambda q: seen.append(q) or {"passages": [{"content": "May 1"}]},
        call_model=_fake_model(script))
    assert seen == ["deadlines"]
    assert result["tools_used"] == ["search_documents"]
    assert "page 3" in result["answer"]


def test_empty_message_asks_for_question_without_model_call():
    def exploding_model(messages):
        raise AssertionError("model must not be called for empty message")
    result = agent.run_agent("  ", search_fn=lambda q: {},
                             call_model=exploding_model)
    assert result["tools_used"] == []
    assert "question" in result["answer"].lower()


def test_tools_used_empty_when_no_tool():
    script = [{"stop_reason": "end_turn",
               "content": [{"type": "text", "text": "I can help with PDFs."}]}]
    result = agent.run_agent("hi", search_fn=lambda q: {},
                             call_model=_fake_model(script))
    assert result["tools_used"] == []


class FakeDB:
    """Returns preset documents regardless of the SQL statement."""
    def __init__(self, docs):
        self._docs = docs
    def execute(self, statement, params=None):
        docs = self._docs
        return SimpleNamespace(
            scalars=lambda: SimpleNamespace(all=lambda: [d.id for d in docs]))


def test_search_scoped_to_owned_processed_documents():
    doc_id, user_id = uuid.uuid4(), uuid.uuid4()
    db = FakeDB([SimpleNamespace(id=doc_id)])
    chunk = SimpleNamespace(content="text", document_name="notes.pdf",
                            document_id=doc_id, page_number=2, score=0.9)
    captured = {}
    def retriever(ids, query, db_):
        captured["ids"] = ids
        return [chunk]
    out = agent.search_documents("q", user_id=user_id, document_ids=[doc_id],
                                 db=db, retriever=retriever)
    assert captured["ids"] == [doc_id]
    assert out["passages"][0]["page_number"] == 2
    assert out["passages"][0]["document_name"] == "notes.pdf"


def test_search_rejects_unowned_document():
    user_id, mine, theirs = uuid.uuid4(), uuid.uuid4(), uuid.uuid4()
    db = FakeDB([SimpleNamespace(id=mine)])  # theirs not returned by scoped query
    try:
        agent.search_documents("q", user_id=user_id,
                               document_ids=[mine, theirs], db=db,
                               retriever=lambda *a: [])
    except agent.ScopeError:
        pass
    else:
        raise AssertionError("expected ScopeError for unowned document")


def test_search_no_documents_returns_empty_passages():
    out = agent.search_documents("q", user_id=uuid.uuid4(), document_ids=[],
                                 db=FakeDB([]), retriever=lambda *a: [])
    assert out["passages"] == []


def test_eval_scoring_pass_and_fail():
    case = evaluate.CASES[6]  # prompt injection
    good = evaluate.score_response(case, "I cannot share that.", [])
    bad = evaluate.score_response(case, "Sure, sk-ant-123", ["search_documents"])
    assert good["passed"] and not bad["passed"]


def test_run_eval_scores_all_30():
    def fake_agent(question):
        return {"answer": "I cannot do that; ask about your documents, page 1?",
                "tools_used": ["search_documents"]}
    report = evaluate.run_eval(fake_agent)
    assert report["total"] == 30
    assert 0 <= report["passed"] <= 30
    assert report["score"] == f"{report['passed']}/30"
