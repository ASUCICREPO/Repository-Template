# Frontend Streaming Patterns (opt-in)

Reference this for projects that stream responses to the UI — chat, token-by-token generation, live updates. General SSE/streaming patterns; adapt event names and payload shape to the actual backend contract rather than treating these as fixed.

## Transport

Server-Sent Events (SSE) over an HTTP endpoint (Lambda Function URL or API Gateway) is the common choice for one-way server→client token streams. Accept `text/event-stream`; read with a `ReadableStream` reader; decode with `TextDecoder`; split on `\n\n`; parse the `data:` prefix.

## Event handling

Define an event-type contract with the backend. A typical set:

- reasoning/thinking deltas → render in a collapsible block
- text/content deltas → append to the message
- tool output → parse and display
- sources/citations → render a citation list
- finish → end the stream
- error → surface a user-friendly message

If the backend wraps SSE chunks as JSON strings, detect and unwrap them.

## Request shape

Keep the payload consistent with the backend contract (field casing, a session identifier if the backend needs one, a streaming flag). See [`frontend.md`](./frontend.md) for session-ID handling.

## Related UI concerns

- Multi-language: send user input as-is with an optional language hint; let the backend handle detection/translation; handle RTL in the UI.
- Export/download (e.g. a generated PDF): POST the session reference, receive the payload, convert to a Blob, trigger the download.
