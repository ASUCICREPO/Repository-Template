---
inclusion: fileMatch
fileMatchPattern: "frontend/**/*"
---

# Frontend Core Standards

Core Next.js configuration, project structure, and TypeScript setup for CIC frontend projects.

## Technology Stack

**Next.js with App Router (default)**
- Default framework for CIC frontends; deviate only with a documented ADR.
- Use the latest stable version of Next.js. Verify current version support for the chosen host before pinning (hosting constraints change over time — check via `aws-knowledge-mcp-server`).
- React with TypeScript strict mode
- Server-Side Rendering (SSR) and Static Site Generation (SSG)
- Built-in image optimization and code splitting
- File-based routing with App Router

### TypeScript Configuration

```json
{
  "compilerOptions": {
    "lib": ["dom", "dom.iterable", "esnext"],
    "strict": true,
    "noEmit": true,
    "esModuleInterop": true,
    "module": "esnext",
    "moduleResolution": "bundler",
    "jsx": "preserve",
    "incremental": true,
    "plugins": [{"name": "next"}],
    "paths": {"@/*": ["./*"]}
  },
  "include": ["next-env.d.ts", "**/*.ts", "**/*.tsx", ".next/types/**/*.ts"],
  "exclude": ["node_modules"]
}
```

## Project Structure

```
frontend/
├── app/                     # Next.js App Router
│   ├── layout.tsx          # Root layout
│   ├── page.tsx            # Home page
│   └── globals.css         # Global styles
├── components/             # Reusable UI components
├── hooks/                  # Custom React hooks
├── contexts/               # React Context providers
├── lib/                    # API clients and utilities
├── public/                 # Static files
├── package.json
├── tsconfig.json
├── next.config.ts
├── postcss.config.mjs
└── tailwind.config.ts
```

## API Integration

### Environment Variables

```typescript
// lib/config.ts
export const config = {
  apiUrl: process.env.NEXT_PUBLIC_API_URL!,
  awsRegion: process.env.NEXT_PUBLIC_AWS_REGION!,
};
if (!config.apiUrl) throw new Error('NEXT_PUBLIC_API_URL required');
```

**Naming**: `NEXT_PUBLIC_*` for client-side, no prefix for server-side.

### Session Management

When the backend needs a client session identifier, generate a unique ID and store it (sessionStorage for per-tab, localStorage for persistent). Check the backend service's own session-ID constraints (some managed services require a minimum length or format) before fixing the shape:
```typescript
const sessionId = `session_${Date.now()}_${randomString()}`;
sessionStorage.setItem('session_id', sessionId);
```

## Build & Deployment

- Dev: `cd frontend && npm run dev`
- Build: `cd frontend && npm run build`
- Test: `cd frontend && npm test`
- Lint: `cd frontend && npm run lint`

**Hosting (default: CloudFront + S3)**: Build to static assets and serve from a private S3 bucket behind CloudFront (see `#backend-standards` → Frontend Hosting). If the project needs SSR, treat a server-capable host as a documented exception. Pass environment variables in via the build/deploy pipeline.

## Security & Accessibility

- Never commit `.env` files, use HTTPS only, sanitize user inputs
- Semantic HTML, ARIA labels, keyboard navigation, color contrast, screen reader compatibility
