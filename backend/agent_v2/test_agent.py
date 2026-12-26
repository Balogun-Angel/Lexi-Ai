import os, sys
sys.path.insert(0, os.path.dirname(__file__))
def test_evaluate_has_30():
    import evaluate
    assert len(evaluate.QUESTIONS)==30
def test_main_syntax():
    import ast
    ast.parse(open(os.path.join(os.path.dirname(__file__),"main.py")).read())
