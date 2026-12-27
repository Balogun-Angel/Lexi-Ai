# LexiAI Database Schema

## Overview

LexiAI uses PostgreSQL with the pgvector extension. Uploaded PDFs are stored as documents, split into text chunks, and each chunk is embedded locally with sentence-transformers all-MiniLM-L6-v2 (384 dimensions) for similarity search during RAG question answering. The backend models are the source of truth for exact column names and types; this document summarizes the schema they define.

## Tables / Collections

### users

- `id` — primary key
- Account identity fields (email / auth identifiers) and timestamps

### documents

- `id` — primary key
- `user_id` — owner of the uploaded document (foreign key to `users`)
- File metadata: original filename, storage location/path, size, and processing status
- `created_at` / `updated_at` timestamps

### chunks

- `id` — primary key
- `document_id` — parent document (foreign key to `documents`)
- `content` — extracted text for the chunk
- Page / position metadata used to build citations (page number and chunk order)
- `embedding` — pgvector column holding the 384-dimension all-MiniLM-L6-v2 embedding
- `created_at` timestamp

## Relationships

- A user owns many documents.
- A document has many chunks; deleting a document removes its chunks.
- Chat answers cite chunks, which link back to their source document and page.

## Indexes

- Primary keys on `users`, `documents`, and `chunks`.
- Foreign-key indexes on `documents.user_id` and `chunks.document_id`.
- A pgvector similarity index on `chunks.embedding` for nearest-neighbor retrieval.

## Migrations

Schema changes are applied through the backend's migration tooling alongside the SQLAlchemy models. When models change, update this summary in the same pull request.
