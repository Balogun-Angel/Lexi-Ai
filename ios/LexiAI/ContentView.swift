import SwiftUI

// MARK: - Models
// A struct describes the shape of one piece of data.
// Think of it like a TypeScript interface with values attached.

struct DocumentChunk: Hashable {
    let pageNumber: Int
    let heading: String
    let text: String
}

struct LexiDocument: Identifiable, Hashable {
    let id: UUID
    let title: String
    let status: String
    let pageCount: Int
    let suggestedQuestion: String
    let chunks: [DocumentChunk]

    var topics: String {
        chunks.map { $0.heading }.joined(separator: ", ")
    }
}

struct Citation: Identifiable {
    let id = UUID()
    let documentTitle: String
    let pageNumber: Int
    let snippet: String
}

struct ChatMessage: Identifiable {
    let id = UUID()
    let isUser: Bool
    let text: String
    var citations: [Citation] = []
}

// MARK: - Sample data
// The prototype runs on sample data so it works on an iPad
// without the LexiAI backend running. The API shapes below
// match the real FastAPI backend (POST /chat).

// Three demo documents with real text stored in the app, so
// questions can be answered on-device with no backend running.
// This is a small keyword search over the chunks below — the
// same idea as LexiAI retrieval, just without embeddings or an LLM.
let sampleDocuments: [LexiDocument] = [
    LexiDocument(
        id: UUID(), title: "Biology Notes.pdf", status: "processed", pageCount: 12,
        suggestedQuestion: "What are the main stages of photosynthesis?",
        chunks: [
            DocumentChunk(pageNumber: 2, heading: "photosynthesis",
                text: "Photosynthesis has two main stages. In the light-dependent reactions, chlorophyll in the chloroplast absorbs sunlight and splits water, releasing oxygen and producing ATP and NADPH. In the Calvin cycle, the plant uses that ATP and NADPH to fix carbon dioxide into glucose."),
            DocumentChunk(pageNumber: 4, heading: "cell respiration",
                text: "Cellular respiration breaks glucose down to release energy as ATP. It happens in three stages: glycolysis in the cytoplasm, the Krebs cycle in the mitochondria, and the electron transport chain, which produces most of the ATP."),
            DocumentChunk(pageNumber: 7, heading: "DNA replication",
                text: "DNA replication copies the genome before a cell divides. Helicase unwinds the double helix, primase lays down a short primer, and DNA polymerase builds the new strand in the 5 prime to 3 prime direction. Replication is semi-conservative, meaning each new DNA molecule keeps one original strand."),
            DocumentChunk(pageNumber: 9, heading: "mitosis",
                text: "Mitosis divides one cell into two identical daughter cells. Its phases are prophase, metaphase, anaphase, and telophase, followed by cytokinesis, which splits the cytoplasm.")
        ]
    ),
    LexiDocument(
        id: UUID(), title: "History Essay.pdf", status: "processed", pageCount: 5,
        suggestedQuestion: "Why was the Montgomery bus boycott important?",
        chunks: [
            DocumentChunk(pageNumber: 1, heading: "Montgomery bus boycott",
                text: "The Montgomery bus boycott began in December 1955 after Rosa Parks was arrested for refusing to give up her seat. Black residents boycotted city buses for 381 days until the Supreme Court ruled bus segregation unconstitutional in Browder v. Gayle."),
            DocumentChunk(pageNumber: 3, heading: "Civil Rights Act of 1964",
                text: "The Civil Rights Act of 1964 outlawed segregation in public places and banned employment discrimination based on race, color, religion, sex, or national origin. It was signed by President Lyndon B. Johnson."),
            DocumentChunk(pageNumber: 4, heading: "Voting Rights Act of 1965",
                text: "The Voting Rights Act of 1965 banned literacy tests and other barriers that kept Black citizens from voting, and it allowed federal examiners to register voters in states that resisted.")
        ]
    ),
    LexiDocument(
        id: UUID(), title: "Resume.pdf", status: "processed", pageCount: 1,
        suggestedQuestion: "What did Angel build at Meta?",
        chunks: [
            DocumentChunk(pageNumber: 1, heading: "education",
                text: "Angel Balogun is a senior Computer Science student at Philander Smith University, graduating in May 2027, with a 3.8 GPA."),
            DocumentChunk(pageNumber: 1, heading: "Meta internship",
                text: "As a Meta University Software Engineering Intern in summer 2025, Angel built Novella, a full-stack reading and writing platform with React, Node, Express, Prisma, and PostgreSQL, including offline drafts that autosync."),
            DocumentChunk(pageNumber: 1, heading: "LexiAI project",
                text: "LexiAI is Angel's AI PDF question-answering app. It uses a Python FastAPI backend, PostgreSQL with pgvector for semantic search, all-MiniLM-L6-v2 embeddings, and Groq-hosted Llama 3.1 8B to return citation-grounded answers.")
        ]
    )
]

// MARK: - On-device retrieval
// Scores each chunk by how many question words it contains,
// then answers with the best-matching chunk and cites it.
// If nothing matches, it says so instead of inventing an answer.

func answerFromDocument(_ document: LexiDocument, question: String) -> ChatMessage {
    let stopWords: Set<String> = ["what", "are", "the", "main", "is", "a", "an", "of", "in", "on", "did", "do", "does", "why", "was", "were", "how", "when", "who", "me", "about", "tell", "explain"]
    let words = question.lowercased()
        .components(separatedBy: CharacterSet.alphanumerics.inverted)
        .filter { $0.count > 2 && !stopWords.contains($0) }

    var bestChunk: DocumentChunk? = nil
    var bestScore = 0
    for chunk in document.chunks {
        let haystack = (chunk.heading + " " + chunk.text).lowercased()
        var score = 0
        for word in words where haystack.contains(word) {
            score += 1
        }
        if score > bestScore {
            bestScore = score
            bestChunk = chunk
        }
    }

    guard let chunk = bestChunk, bestScore > 0 else {
        return ChatMessage(
            isUser: false,
            text: "I could not find that in \(document.title). Try asking about: \(document.topics)."
        )
    }

    return ChatMessage(
        isUser: false,
        text: chunk.text,
        citations: [
            Citation(
                documentTitle: document.title,
                pageNumber: chunk.pageNumber,
                snippet: chunk.heading + " — page \(chunk.pageNumber)"
            )
        ]
    )
}

// MARK: - API shapes (match backend/app/schemas/chat.py)

struct ChatRequestBody: Encodable {
    let message: String
    let document_ids: [UUID]
}

struct CitationResponse: Decodable {
    let document_filename: String
    let page_number: Int
    let snippet: String
}

struct ChatMessageResponse: Decodable {
    let role: String
    let content: String
    let citations: [CitationResponse]?
}

struct ChatResponse: Decodable {
    let session_id: UUID
    let assistant_message: ChatMessageResponse
}

// Sends a question to the LexiAI FastAPI backend.
// Not called yet: the prototype uses sample answers until
// the backend is deployed somewhere the iPad can reach.
struct LexiAPI {
    let baseURL: URL
    let authToken: String

    func ask(question: String, documentIDs: [UUID]) async throws -> ChatResponse {
        var request = URLRequest(url: baseURL.appendingPathComponent("chat"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(authToken)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONEncoder().encode(
            ChatRequestBody(message: question, document_ids: documentIDs)
        )
        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONDecoder().decode(ChatResponse.self, from: data)
    }
}

// MARK: - Documents screen
// MARK: - Theme
// Matches the LexiAI web app: dark navy, indigo, purple, cyan.

enum Theme {
    static let background = Color(red: 0.04, green: 0.05, blue: 0.08)
    static let card = Color(red: 0.10, green: 0.12, blue: 0.18)
    static let indigo = Color(red: 0.39, green: 0.40, blue: 0.95)
    static let purple = Color(red: 0.55, green: 0.36, blue: 0.96)
    static let cyan = Color(red: 0.02, green: 0.71, blue: 0.83)
    static let secondaryText = Color(red: 0.58, green: 0.64, blue: 0.72)

    static var gradient: LinearGradient {
        LinearGradient(
            colors: [indigo, purple],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [background, Color(red: 0.08, green: 0.07, blue: 0.18)],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

struct ContentView: View {
    // let = a constant, like const in JavaScript.
    let documents = sampleDocuments

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.backgroundGradient
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        header

                        Text("YOUR DOCUMENTS")
                            .font(.caption)
                            .bold()
                            .foregroundStyle(Theme.secondaryText)
                            .tracking(1.5)

                        // ForEach loops over the array, like .map() in React.
                        ForEach(documents) { document in
                            NavigationLink(value: document) {
                                DocumentRow(document: document)
                            }
                            .buttonStyle(.plain)
                        }

                        Text("Offline demo documents — answers come from text stored in the app.")
                            .font(.caption2)
                            .foregroundStyle(Theme.secondaryText)
                            .padding(.top, 4)
                    }
                    .padding(24)
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(for: LexiDocument.self) { document in
                ChatView(document: document)
            }
        }
        .preferredColorScheme(.dark)
    }

    var header: some View {
        VStack(alignment: .leading, spacing: 14) {
            ZStack {
                Circle()
                    .fill(Theme.gradient)
                    .frame(width: 56, height: 56)
                    .shadow(color: Theme.purple.opacity(0.5), radius: 14, y: 6)
                Image(systemName: "sparkles")
                    .font(.title2)
                    .foregroundStyle(.white)
            }

            Text("LexiAI")
                .font(.system(size: 40, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Text("Ask questions about your PDFs and get answers with citations.")
                .font(.subheadline)
                .foregroundStyle(Theme.secondaryText)
        }
        .padding(.top, 24)
    }
}

struct DocumentRow: View {
    let document: LexiDocument

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(Theme.gradient)
                    .frame(width: 50, height: 50)
                Image(systemName: "doc.text.fill")
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(document.title)
                    .font(.headline)
                    .foregroundStyle(.white)
                Text("\(document.pageCount) pages")
                    .font(.caption)
                    .foregroundStyle(Theme.secondaryText)
            }

            Spacer()

            Text(document.status)
                .font(.caption2)
                .bold()
                .foregroundStyle(.green)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.green.opacity(0.15))
                .clipShape(Capsule())

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(Theme.secondaryText)
        }
        .padding(16)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.35), radius: 10, y: 5)
    }
}

// MARK: - Chat screen

struct ChatView: View {
    let document: LexiDocument

    // @State = data this screen owns and can change.
    // When it changes, SwiftUI redraws the screen,
    // like useState in React.
    @State private var messages: [ChatMessage] = []
    @State private var draft: String = ""

    var body: some View {
        ZStack {
            Theme.backgroundGradient
                .ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        if messages.isEmpty {
                            emptyState
                        }
                        ForEach(messages) { message in
                            MessageBubble(message: message)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
                }

                inputBar
            }
        }
        .navigationTitle(document.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Theme.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }

    var emptyState: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Theme.gradient)
                    .frame(width: 64, height: 64)
                    .shadow(color: Theme.purple.opacity(0.5), radius: 16, y: 6)
                Image(systemName: "text.bubble.fill")
                    .font(.title2)
                    .foregroundStyle(.white)
            }
            Text("Ask about this document")
                .font(.headline)
                .foregroundStyle(.white)
            Text("Try: \(document.suggestedQuestion)")
                .font(.subheadline)
                .foregroundStyle(Theme.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }

    var inputBar: some View {
        VStack(spacing: 8) {
            Text("Offline demo documents — answers come from text stored in the app.")
                .font(.caption2)
                .foregroundStyle(Theme.secondaryText)

            HStack(spacing: 10) {
                TextField("Ask about this document", text: $draft)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Theme.card)
                    .clipShape(Capsule())
                    .overlay(
                        Capsule().stroke(Color.white.opacity(0.10), lineWidth: 1)
                    )
                    .onSubmit(sendMessage)

                Button(action: sendMessage) {
                    Image(systemName: "arrow.up")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(width: 46, height: 46)
                        .background(Theme.gradient)
                        .clipShape(Circle())
                        .shadow(color: Theme.purple.opacity(0.5), radius: 10, y: 4)
                }
                .disabled(draft.trimmingCharacters(in: .whitespaces).isEmpty)
                .opacity(draft.trimmingCharacters(in: .whitespaces).isEmpty ? 0.45 : 1)
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
    }

    func sendMessage() {
        let question = draft.trimmingCharacters(in: .whitespaces)
        guard !question.isEmpty else { return }

        messages.append(ChatMessage(isUser: true, text: question))
        draft = ""

        // On-device keyword retrieval over the document chunks.
        // When the backend is reachable, this is where
        // LexiAPI.ask(...) gets called instead.
        messages.append(answerFromDocument(document, question: question))
    }
}

struct MessageBubble: View {
    let message: ChatMessage

    var body: some View {
        VStack(alignment: message.isUser ? .trailing : .leading, spacing: 8) {
            Text(message.text)
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    message.isUser
                        ? AnyShapeStyle(Theme.gradient)
                        : AnyShapeStyle(Theme.card)
                )
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(message.isUser ? 0 : 0.08), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.3), radius: 8, y: 4)

            ForEach(message.citations) { citation in
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Image(systemName: "quote.opening")
                            .font(.caption)
                            .foregroundStyle(Theme.cyan)
                        Text("\(citation.documentTitle) · page \(citation.pageNumber)")
                            .font(.caption)
                            .bold()
                            .foregroundStyle(.white)
                    }
                    Text(citation.snippet)
                        .font(.caption)
                        .foregroundStyle(Theme.secondaryText)
                }
                .padding(12)
                .background(Theme.cyan.opacity(0.10))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Theme.cyan.opacity(0.35), lineWidth: 1)
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: message.isUser ? .trailing : .leading)
    }
}
