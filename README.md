# 📚 LexiAI

LexiAI is an AI-powered PDF question-answering assistant that allows users to upload documents and have natural conversations with them. Using Retrieval-Augmented Generation (RAG), semantic search, and citation-based responses, LexiAI provides accurate answers grounded in the contents of uploaded PDFs.

## ✨ Features

* 🔐 User authentication (Sign Up/Login)
* 📄 PDF upload and management
* 🧠 Retrieval-Augmented Generation (RAG)
* 🔍 Semantic document search using embeddings
* 💬 AI-powered chat interface
* ⚡ Streaming responses with Server-Sent Events (SSE)
* 📌 Citation-based answers linked to relevant PDF pages
* 📚 Conversation history
* 🌙 Modern, responsive dark-mode UI

## 🏗️ Tech Stack

### Frontend

* React
* TypeScript
* Vite
* Tailwind CSS
* React Router

### Backend

* FastAPI
* Python
* Server-Sent Events (SSE)

### Database

* PostgreSQL
* pgvector

### AI & Document Processing

* Groq-hosted Llama 3.1 8B
* Semantic Chunking
* Vector Embeddings
* Retrieval-Augmented Generation (RAG)
* PDF Text Extraction

## Claude Agent (experimental)

`backend/agent_v2` contains an experimental Claude API tool-use agent endpoint that I built and tested live locally in December 2026. Its `search_documents` tool calls the same retrieval pipeline as the main app, scoped to the authenticated user's processed documents. It includes a 30-question evaluation set with expected behavior and a scoring runner covering retrieval, citation, and refusal behavior. The agent is off by default; the production chat path above uses Groq-hosted Llama 3.1 8B. See `backend/agent_v2/EVALUATION.md` for notes.

## 🚀 Getting Started

### Clone the Repository

```bash
git clone https://github.com/Balogun-Angel/lexi-ai.git
cd lexi-ai
```

### Frontend

```bash
cd frontend
npm install
npm run dev
```

### Backend

```bash
cd backend
python -m venv venv

# Windows
venv\Scripts\activate

# macOS/Linux
source venv/bin/activate

pip install -r requirements.txt
```

**Recommended — stable server (use while testing the app):**

```bash
# Git Bash / macOS / Linux
./scripts/dev.sh

# Windows CMD
scripts\dev.bat
```

**Optional — hot reload while editing Python code only:**

```bash
# Git Bash / macOS / Linux
./scripts/dev-reload.sh

# Windows CMD
scripts\dev-reload.bat
```

> **Important:** Do not run `uvicorn app.main:app --reload` without `--reload-dir app`.
> On this project, that watches `venv/` (PyTorch / sentence-transformers) and can cause
> endless reloads — especially on Windows with OneDrive. The scripts above avoid that.

## 📂 Project Structure

```text
lexi-ai/
├── frontend/
├── backend/
├── docs/
│   ├── mockups/
│   ├── architecture.md
│   ├── roadmap.md
│   ├── api-spec.md
│   └── database-schema.md
├── docker/
├── .github/workflows/
├── docker-compose.yml
├── .env.example
└── README.md
```

## 🗺️ Roadmap

* [x] Project initialization
* [ ] Authentication
* [ ] PDF upload and processing
* [ ] Semantic chunking and embeddings
* [ ] Vector search with pgvector
* [ ] AI chat interface
* [ ] Citation-based answers
* [ ] Deployment

## 🎯 Motivation

I built LexiAI because I often work with long lecture notes, research papers, and technical documentation and wanted a way to simply ask questions and get grounded answers instead of manually searching through pages of information. This project allowed me to solve a problem I personally face while exploring modern AI engineering concepts and building a production-ready application from the ground up.

---

Built by **Angel Balogun** 🚀
