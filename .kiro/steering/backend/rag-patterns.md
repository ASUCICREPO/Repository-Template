---
inclusion: manual
---

# RAG Patterns

Reference this file (`#rag-patterns`) when a project needs retrieval-augmented generation — semantic search over documents, knowledge-base Q&A, or grounding model responses in a corpus. It describes the general shape of a RAG system on AWS; the specific vector store and managed services are **choices to make per project against current options**, not fixed requirements.

## When RAG Fits

- Answering questions grounded in a specific document set
- Semantic search over a corpus
- Reducing hallucination by retrieving source context before generation

If the corpus is small and static, consider whether simple retrieval (or even prompt-stuffing) beats a full vector pipeline before building one.

## General Pipeline

1. **Ingest** — documents land in object storage (S3 by default)
2. **Chunk & embed** — split documents and generate embeddings with an embedding model
3. **Index** — store embeddings in a vector store
4. **Retrieve** — at query time, embed the query and fetch the most relevant chunks
5. **Generate** — pass retrieved context to the model to produce a grounded answer

## Choosing the Pieces (verify current options)

The managed vs self-managed trade-off and the available services change fast. Before building, check current capabilities, limits, and pricing via `aws-knowledge-mcp-server`, and pick what fits the corpus size, latency, and cost profile:

- **Managed knowledge base** (e.g. Bedrock Knowledge Bases): least operational overhead — the service handles ingestion, chunking, embedding, and retrieval wiring. Good default when it fits.
- **Vector store options**: managed vector indexes, a vector-capable database, or a dedicated vector service. Weigh scale, query latency, cost, and operational burden. Confirm which options are current and available in the target region rather than assuming a specific one.
- **Embedding model**: choose based on dimensionality, language coverage, and cost; verify current models (see `#bedrock-patterns`).

Do not hardcode a specific vector-store product as "the" RAG solution — select it from the project's needs and what's current.

## IAM & Security

- Scope the retrieval Lambda to exactly the retrieve/query and model-invocation actions it needs, on specific resource ARNs — never wildcard (see `#security-iam-secrets`).
- Encrypt the source bucket and vector store at rest; enforce TLS in transit.
- Validate and bound user queries before embedding or retrieval.

## References

Use `aws-knowledge-mcp-server` for current knowledge-base, vector-store, and embedding-model documentation.
