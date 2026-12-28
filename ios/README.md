# LexiAI iOS Prototype (Swift / SwiftUI)

A native iOS prototype of LexiAI: a documents list, tap a document to
open a chat screen, ask a question, and see an answer with a citation card.

## How to run it (no Mac needed)

1. On an iPad or iPhone, install **Swift Playgrounds** (free, from Apple).
2. Tap **+** → **App** and name it **LexiAI**.
3. Open `ContentView.swift` in the new app and replace its contents with
   the `ContentView.swift` in this folder.
4. Press run. You should see the LexiAI documents list.

On a Mac, the same files drop into a new Xcode iOS App project
(SwiftUI interface, Swift language): replace the generated
`ContentView.swift` and app file with the ones here.

## What's real vs. sample

- **Real:** the SwiftUI screens, navigation, chat state, and the
  `LexiAPI` client, whose request/response shapes match the FastAPI
  backend (`POST /chat`, see `backend/app/schemas/chat.py`).
- **Offline demo documents:** three documents (Biology Notes,
  History Essay, Resume) carry real text chunks stored in the app.
  Questions are answered on-device by keyword retrieval over those
  chunks, with a citation card, and the app refuses when nothing
  matches. This is labelled in the UI. It is not the backend RAG
  pipeline and cannot answer about the user's own PDFs yet.
  Connecting the backend means calling
  `LexiAPI.ask(...)` in `ChatView.sendMessage()` with a real base URL
  and auth token, and mapping the response into `ChatMessage`.

## Swift concepts used

- `struct` — the shape of a piece of data (like a TS interface)
- `let` / `var` — constant vs. variable (like `const` / `let`)
- `@State` — screen-owned data that redraws the UI when it changes
  (like React `useState`)
- `List` / `ForEach` — rendering an array (like `.map()` in React)
- `NavigationStack` / `NavigationLink` — moving between screens
- `async`/`await` + `URLSession` — network calls (in `LexiAPI`)
