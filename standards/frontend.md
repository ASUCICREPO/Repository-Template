# Frontend Standards

Engineering standards for the frontend: Next.js (App Router) in TypeScript. Default for CIC frontends; see [`../AGENTS.md`](../AGENTS.md) for firmness and deviation rules.

## Stack

- **Next.js with App Router** (default; deviate only with a documented ADR). Use the latest stable version; verify current version support for the chosen host before pinning (hosting constraints change — check live docs).
- React with TypeScript in strict mode.
- Default hosting is CloudFront + S3 (see [`backend.md`](./backend.md) → Frontend hosting). If the project needs SSR, treat a server-capable host as a documented exception.

### TypeScript config

Strict mode on; `moduleResolution: "bundler"`; `jsx: "preserve"`; path alias `@/*` → `./*`; include `next-env.d.ts`, `**/*.ts`, `**/*.tsx`, `.next/types/**/*.ts`; exclude `node_modules`.

## Project structure

```
frontend/
├── app/                     # App Router (layout.tsx, page.tsx, globals.css)
├── components/              # Reusable UI components
├── hooks/                   # Custom React hooks
├── contexts/                # React Context providers
├── lib/                     # API clients and utilities
├── public/                  # Static files
├── package.json, tsconfig.json, next.config.ts, postcss.config.mjs
```

## Core patterns

- App Router (not Pages Router); mark client components with `'use client'`.
- Environment variables: `NEXT_PUBLIC_*` for client-side, no prefix for server-side. Validate required vars at load; throw if missing.
- State: React Context API with custom hooks; wrap context in a provider and expose via a hook with an error-boundary check. Use `useCallback` for functions and `useMemo` for expensive computations.
- Encapsulate stateful logic (API calls, form state, streaming) in custom hooks under `hooks/`.
- Always implement loading, error, and empty states.
- Use `onKeyDown` (not the deprecated `onKeyPress`).

## Styling

- **Tailwind CSS** (latest stable); configure `content` paths for `app/`, `components/`, `pages/`.
- Typography via `next/font/google` (Next.js font optimization).
- **Responsive design**: mobile-first; breakpoints 480/600/768/1024px; drawer/sidebar for mobile; touch targets ≥ 44×44px.
- **Forms**: controlled components, validate before submission, loading/error/success states.

## Internationalization (when needed)

Use `react-i18next` (`useTranslation`, `public/locales/{lang}/common.json`). Supports browser detection, stored user preference, a manual switcher, and RTL.

## Backend integration

- Default to calling backend HTTP endpoints (API Gateway or Lambda Function URLs); keep secrets server-side; never expose credentials in the frontend.
- Error handling: `AbortController` for timeouts (~30s); map network/timeout/HTTP errors to user-friendly messages.
- Resilience: retry 5xx with exponential backoff (1s/2s/4s, max 3); do not retry 4xx; let users retry failed actions.
- Performance: debounce duplicate requests; cache responses with a short TTL where appropriate.

**Opt-in patterns** (pull in only when the project needs them — don't let these shape every project):
- Streaming UIs (SSE / token-by-token chat) — see [`frontend-streaming.md`](./frontend-streaming.md).
- Calling AWS services directly from the browser (e.g. S3 upload via Cognito Identity Pool) — see [`frontend-aws.md`](./frontend-aws.md).

## Session identifiers

When the backend needs a client session ID, generate a unique value and store it (sessionStorage per-tab, localStorage for persistent). Check the backend service's own session-ID constraints (some managed services require a minimum length or format) before fixing the shape.

## Security & accessibility

- Never commit `.env` files; HTTPS only; sanitize user inputs.
- Semantic HTML, ARIA labels, keyboard navigation, sufficient color contrast, screen-reader compatibility.

## Build & test

- Dev: `cd frontend && npm run dev`
- Build: `cd frontend && npm run build`
- Test: `cd frontend && npm test` (React Testing Library + Jest)
- Lint: `cd frontend && npm run lint`
