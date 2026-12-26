import os, json, urllib.request
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
app=FastAPI(title="LexiAI Agent")
class Req(BaseModel): message:str
TOOLS=[{"name":"search_documents","description":"Search uploaded PDF passages for relevant text","input_schema":{"type":"object","properties":{"query":{"type":"string"}},"required":["query"]}}]
def search_documents(query:str): return {"query":query,"note":"Wire to existing LexiAI retrieval; returns passages with citations"}
@app.post("/api/agent/v2/chat")
def chat(req:Req):
    if os.getenv("AGENT_V2_ENABLED")!="true": raise HTTPException(404,"disabled")
    key=os.getenv("ANTHROPIC_API_KEY")
    if not key: raise HTTPException(503,"not configured")
    msgs=[{"role":"user","content":req.message}]
    for _ in range(6):
        body=json.dumps({"model":os.getenv("CLAUDE_MODEL","claude-sonnet-4-5"),"max_tokens":1024,"tools":TOOLS,"messages":msgs}).encode()
        r=urllib.request.Request("https://api.anthropic.com/v1/messages",data=body,headers={"x-api-key":key,"anthropic-version":"2023-06-01","content-type":"application/json"})
        resp=json.load(urllib.request.urlopen(r,timeout=30))
        if resp.get("stop_reason")!="tool_use":
            return {"answer":"".join(b.get("text","") for b in resp.get("content",[])),"tools_used":[]}
        msgs.append({"role":"assistant","content":resp["content"]})
        results=[]
        for b in resp["content"]:
            if b.get("type")=="tool_use":
                out=search_documents(**b["input"])
                results.append({"type":"tool_result","tool_use_id":b["id"],"content":json.dumps(out)})
        msgs.append({"role":"user","content":results})
    return {"answer":"Iteration limit reached","tools_used":["search_documents"]}
