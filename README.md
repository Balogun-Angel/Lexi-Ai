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
* 📱 Native iOS prototype (Swift / SwiftUI) with offline demo documents

## 🔄 How It Works

1. **Upload** — a PDF is uploaded and its text is extracted page by page.
2. **Chunk & embed** — the text is split into semantic chunks and embedded with all-MiniLM-L6-v2.
3. **Store** — chunks and vectors are saved in PostgreSQL with pgvector, scoped to the user.
4. **Search** — a question is embedded and matched against the document's chunks.
5. **Answer** — the model answers from the retrieved chunks only, with citations to the exact pages. If the document does not contain the answer, LexiAI says so instead of guessing.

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

### Mobile

* Swift
* SwiftUI

### AI & Document Processing

* Groq-hosted Llama 3.1 8B
* Semantic Chunking
* Vector Embeddings
* Retrieval-Augmented Generation (RAG)
* PDF Text Extraction

## Claude Agent (experimental)

`backend/agent_v2` contains an experimental Claude API tool-use agent endpoint that I built and tested live locally in December 2026. Its `search_documents` tool calls the same retrieval pipeline as the main app, scoped to the authenticated user's processed documents. It includes a 30-question evaluation set with expected behavior and a scoring runner covering retrieval, citation, and refusal behavior. The agent is off by default; the production chat path above uses Groq-hosted Llama 3.1 8B. See `backend/agent_v2/EVALUATION.md` for notes.

## 📱 iOS Prototype

`ios/` contains a native iOS prototype built with Swift and SwiftUI: a documents list and a chat screen styled to match the web app. Three demo documents carry real text chunks stored in the app, so questions are answered on-device by keyword retrieval with citation cards, and the app refuses when nothing matches. An API client matching the FastAPI `POST /chat` contract is included for connecting to the backend. See `ios/README.md` for how to run it in Swift Playgrounds or Xcode.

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
├── ios/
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

## 🧩 A Hard Problem: Grounded Answers

The hardest part was not generating answers, it was stopping the model from inventing them. I scoped retrieval to the authenticated user's own processed documents, required citations on every answer, and built a 30-question evaluation covering grounding, citation, and refusal behavior to check that LexiAI declines when the document does not contain the answer.

## 🗺️ Roadmap

* [x] Project initialization
* [x] Authentication
* [x] PDF upload and processing
* [x] Semantic chunking and embeddings
* [x] Vector search with pgvector
* [x] AI chat interface
* [x] Citation-based answers
* [x] Native iOS prototype (Swift / SwiftUI)
* [ ] Deployment

## 🎯 Motivation

I built LexiAI because I often work with long lecture notes, research papers, and technical documentation and wanted a way to simply ask questions and get grounded answers instead of manually searching through pages of information. This project allowed me to solve a problem I personally face while exploring modern AI engineering concepts and building a production-ready application from the ground up.

---

Built by **Angel Balogun** 🚀
