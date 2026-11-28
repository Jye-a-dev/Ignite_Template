# AGENTS.md

Guidelines for AI coding agents and contributors working in `ignite_template`.

## Runtime & WSL2 Note (Windows)

- On Windows hosts, run all `swift`, `npm run dev`, `npm run build`, and `npm run type-check` commands inside **WSL2 Ubuntu** (`wsl -d Ubuntu -e bash -lc "..."` from `/mnt/d/Code/Framework/ignite_template`), avoiding MSVC/Windows SDK dependencies.
- On macOS/Linux, run `npm` and `swift` commands natively.

## Architecture & Ignite Conventions

- Use modern **Swift 6.0+** and **Ignite** declarative SwiftUI-style DSL (`Site`, `StaticPage`, `ArticlePage`, `ErrorPage`, `Layout`, `@HTMLBuilder`, `BodyElement`, `InlineElement`, `Group`, `Section`, `Grid`, `Text`, `Link`, `Action`).
- Keep `Sources/App/main.swift`, `Sources/App/Site.swift`, and `Sources/App/Pages/` thin; place domain logic under `Sources/App/Features/<Name>/` (`Api/`, `Components/`, `Schemas/`, `Services/`, `Types/`).
- Put shared UI primitives in `Sources/App/Components/UI/`, shared DTOs in `Sources/App/Types/`, networking in `Sources/App/Lib/HttpClient.swift`, and config in `AppEnv.current` (`Sources/App/Config/Env.swift`).
- Always use `Codable` (`Sendable`) models and Swift `async/await` (`URLSession`).

## Styling & Prohibitions

- Style with **Tailwind CSS v4** (`src/styles/global.css` with `@import "tailwindcss";` compiled to `Assets/css/tailwind.css`). Never add `tailwind.config.js`.
- Combine classes via `cn(...)` (`Sources/App/Utils/Cn.swift`) and apply via Ignite's `.class(...)`.
- **NEVER** concatenate raw HTML/CSS strings, import `UIKit`/`AppKit`, hardcode ports/URLs, or use `!`, `as!`, or `try!`.

## Quality & Git Workflow

- Verify changes with `npm run type-check`, `npm run lint`, and `npm run build`; follow **Conventional Commits** (`feat:`, `fix:`, `docs:`, `refactor:`, `chore:`).
