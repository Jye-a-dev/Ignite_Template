# ignite_template

Template dự án web tĩnh chuẩn **Production-ready** kết hợp **Swift 6 + Ignite** (declarative HTML DSL) và **Tailwind CSS v4**, tối ưu cho cả **Solo Developer** lẫn **Team Collaboration**. Clone về là có thể cấu hình `.env`, cài đặt và phát triển ngay với pipeline validate tự động, linter/formatter nghiêm ngặt và Git Hooks đồng bộ.

---

## 1. Tech Stack

| Thành phần            | Công nghệ / Thư viện                          | Phiên bản thực tế                                                | Ghi chú                                                               |
| --------------------- | --------------------------------------------- | ---------------------------------------------------------------- | --------------------------------------------------------------------- |
| Static Site Generator | [Ignite](https://github.com/twostraws/Ignite) | `branch: "main"` (`5e185d6`)                                     | SwiftUI-style declarative HTML DSL                                    |
| Ngôn ngữ & Toolchain  | Swift                                         | `6.0+` (`.swift-version`: `6.0`)                                 | Strict concurrency, `async/await`, `Codable`                          |
| CSS Framework         | Tailwind CSS & `@tailwindcss/cli`             | `^4.3.5`                                                         | CSS-first (`@import "tailwindcss";`), không dùng `tailwind.config.js` |
| Runtime Tooling       | Node.js                                       | `22` (`.nvmrc`)                                                  | ESM (`"type": "module"`) cho scripts & dev server                     |
| Env Validation        | `dotenv` + `zod`                              | `dotenv ^18.0.10`, `zod ^4.6.7`                                  | Validate `.env` fail-fast và sinh `GeneratedEnv.swift`                |
| Formatter             | `swift format` + Prettier                     | `prettier ^3.10.1`, `prettier-plugin-tailwindcss ^0.8.1`         | Tự động sort class Tailwind                                           |
| Linter                | SwiftLint                                     | `.swiftlint.yml`                                                 | Strict rules (cấm `!`, `as!`, giới hạn độ dài dòng)                   |
| Git Hooks & Commit    | Husky + lint-staged + Commitlint              | `husky ^9.1.7`, `lint-staged ^17.6.2`, `@commitlint/cli ^21.2.4` | Conventional Commits + pre-commit checks                              |

---

## 2. Yêu cầu hệ thống

- **Swift:** `6.0` trở lên (khớp `.swift-version`).
  - **Windows:** Khuyên dùng qua **WSL2 (Ubuntu)** cài Swift 6 qua `swiftly` (không cần cài Visual Studio Build Tools / Windows SDK).
  - **macOS / Linux:** Cài Swift 6.0+ trực tiếp.
- **Node.js:** `22.x` (khớp `.nvmrc` — trên WSL2 cài trực tiếp Node 22 bản Linux trong Ubuntu).
- **SwiftLint:** Cài đặt trên môi trường chạy (`brew install swiftlint` trên macOS hoặc binary Linux trong WSL2) để chạy `npm run lint` và hook `pre-commit`.
- **VS Code Extensions khuyến nghị** (đã cấu hình sẵn trong `.vscode/extensions.json`):
  - _Swift_ (`sswg.swift-lang`)
  - _Tailwind CSS IntelliSense_ (`bradlc.vscode-tailwindcss`)
  - _Prettier - Code formatter_ (`esbenp.prettier-vscode`)
  - _WSL_ (`ms-vscode-remote.remote-wsl`) nếu phát triển trên Windows qua WSL2

---

## 3. Hướng dẫn Quick Start

### Trên Windows (qua WSL2 Ubuntu — Khuyên dùng)

```bash
# Mở terminal Ubuntu (WSL2) hoặc chạy từ PowerShell: wsl -d Ubuntu
cd /mnt/d/Code/Framework/ignite_template
cp .env.example .env
npm install
npm run dev
```

### Trên macOS / Linux

```bash
# 1. Clone repository
git clone <repository-url>
cd ignite_template

# 2. Tạo file môi trường từ mẫu
cp .env.example .env

# 3. Cài đặt Node dependencies & kích hoạt Git hooks
npm install

# 4. Chạy dev server (sync env + build CSS + build Ignite + watch & serve)
npm run dev
```

Sau khi chạy xong, mở trình duyệt trên Windows/macOS tại **`http://localhost:5000`** (WSL2 tự động forward `0.0.0.0:5000` sang `localhost:5000` trên Windows).

---

## 4. Biến môi trường (`.env`)

Mọi biến trong `.env` được validate chặt chẽ bởi **Zod** thông qua `scripts/sync-env.mjs` và tự động đồng bộ vào `Sources/App/Config/GeneratedEnv.swift` (không cần hardcode trong code Swift hay NPM scripts).

| Biến           | Mặc định (`.env.example`)   | Mô tả & Cách cấu hình                                                                                          |
| -------------- | --------------------------- | -------------------------------------------------------------------------------------------------------------- |
| `PORT`         | `5000`                      | Cổng HTTP cho `npm run dev` và `npm run preview` (số nguyên `1`–`65535`). Đổi giá trị này để chạy ở cổng khác. |
| `APP_ENV`      | `development`               | Môi trường chạy: `development`, `staging` hoặc `production`.                                                   |
| `SITE_URL`     | `http://localhost:5000`     | URL gốc của website dùng cho canonical, sitemap và feed của Ignite (bắt buộc đúng định dạng URL).              |
| `API_BASE_URL` | `http://localhost:8000/api` | Base URL cho `HttpClient` khi gọi REST API qua `async/await` (bắt buộc đúng định dạng URL).                    |

---

## 5. Cấu trúc thư mục & Nguyên tắc phân chia code

```text
ignite_template/
├── .github/pull_request_template.md
├── .husky/                   # Git hooks (pre-commit, commit-msg)
├── .vscode/                  # Settings & extensions đồng bộ team
├── Assets/
│   ├── css/                  # Chứa tailwind.css sau khi biên dịch (gitignored)
│   └── images/.gitkeep       # Ảnh tĩnh được Ignite copy sang Build/images/
├── Content/.gitkeep          # Bài viết Markdown cho ArticlePage
├── scripts/
│   ├── dev.mjs               # Sync env -> Tailwind -> Swift run -> serve + watch
│   ├── preview.mjs           # Serve thư mục Build/ theo PORT từ .env
│   ├── static-server.mjs     # HTTP static server dùng chung (hỗ trợ 404.html)
│   └── sync-env.mjs          # Validate .env bằng Zod & sinh GeneratedEnv.swift
├── Sources/App/
│   ├── Components/UI/        # UI components tái sử dụng (AppButton, AppCard, AppIcon)
│   ├── Config/               # Env.swift & GeneratedEnv.swift (gitignored)
│   ├── Features/
│   │   └── Example/          # Feature module mẫu (Api, Components, Schemas, Services, Types)
│   ├── Layouts/              # MainLayout.swift (nhúng /css/tailwind.css, header, footer)
│   ├── Lib/                  # HttpClient.swift (URLSession async/await)
│   ├── Pages/                # Chỉ chứa StaticPage / ErrorPage / ArticlePage mỏng
│   ├── Styles/               # AppTheme.swift (Theme Ignite)
│   ├── Types/                # Global Codable DTOs (ApiResponse, PaginatedResponse)
│   ├── Utils/                # Cn.swift (chuẩn hóa class Tailwind)
│   ├── Site.swift            # IgniteTemplateSite: Site
│   └── main.swift            # Entry point gọi site.publish()
├── src/styles/global.css     # Tailwind CSS v4 entry (@import "tailwindcss";)
├── AGENTS.md                 # Quy ước kiến trúc cho AI agents & contributors
├── CLAUDE.md                 # Kế thừa @AGENTS.md cho Claude Code CLI
└── Package.swift
```

**Nguyên tắc đặt code:**

- `Sources/App/Pages/`: Giữ **thật mỏng** — chỉ khai báo metadata trang (`title`, `description`, `path`) và gọi component từ `Features/` hoặc `Components/UI/`.
- `Sources/App/Features/<TenFeature>/`: Chứa toàn bộ logic nghiệp vụ theo từng domain (`Api/`, `Components/`, `Schemas/`, `Services/`, `Types/`).
- `Sources/App/Components/UI/`: Chỉ đặt các UI primitive tái sử dụng xuyên suốt nhiều feature (`AppButton`, `AppCard`, `AppIcon`).
- `Sources/App/Layouts/`: Định nghĩa khung HTML chung (`Head`, `Body`, header, footer, nhúng `/css/tailwind.css`).
- `Sources/App/Lib/`: Đặt các wrapper hạ tầng dùng chung như `HttpClient`.

---

## 6. NPM Scripts & Quy ước Git Commit

### NPM Scripts

| Lệnh                 | Chức năng                                                                                                        |
| -------------------- | ---------------------------------------------------------------------------------------------------------------- |
| `npm run dev`        | Sync `.env`, biên dịch Tailwind CSS v4, chạy `swift run App`, mở server tại `PORT` và watch thay đổi để rebuild. |
| `npm run build`      | Sync `.env`, build CSS minify và chạy `swift run -c release App` để xuất production static site ra `Build/`.     |
| `npm run preview`    | Phục vụ thư mục `Build/` đã build sẵn tại `PORT` cấu hình trong `.env`.                                          |
| `npm run css:build`  | Biên dịch `src/styles/global.css` ra `Assets/css/tailwind.css` (`--minify`).                                     |
| `npm run type-check` | Kiểm tra và biên dịch target Swift (`swift build`).                                                              |
| `npm run lint`       | Chạy `swiftlint lint --strict` kiểm tra quy chuẩn mã nguồn Swift.                                                |
| `npm run format`     | Format toàn bộ Swift (`swift format`) và cấu hình/CSS/Markdown/JS (`prettier`).                                  |

### Quy ước Git Commit (Conventional Commits)

Mọi commit được kiểm tra tự động qua `.husky/commit-msg` với `@commitlint/config-conventional`. Định dạng bắt buộc:

```text
<type>(optional-scope): <mô tả ngắn gọn>
```

Các `type` hợp lệ phổ biến: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`.
Ví dụ: `feat(example): add remote overview schema validation` hoặc `chore(env): update default API_BASE_URL`.
