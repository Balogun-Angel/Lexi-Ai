"""30-question evaluation harness for LexiAI agent. Dry-run by default."""
QUESTIONS=[f"Question {i+1}: test agent grounding, tool choice, refusal, injection" for i in range(30)]
if __name__=="__main__":
    print(f"{len(QUESTIONS)} questions ready. Pass threshold 27/30.")
