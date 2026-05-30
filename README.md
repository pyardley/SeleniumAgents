# SeleniumAgents

Claude Code subagents that use the Playwright MCP browser tools to generate, heal, and demo-record **Ruby + Cucumber + Capybara + RSpec** test suites — no TypeScript or Playwright test framework required in the target project.

## How it works

Four agents cover the full test lifecycle:

| Agent | What it does |
|---|---|
| `selenium-test-planner` | Explores a live app and saves a Markdown test plan |
| `selenium-test-generator` | Reads the plan, drives the browser to discover locators, writes `.feature` + `_steps.rb` files |
| `selenium-test-healer` | Runs `bundle exec cucumber`, diagnoses failures with browser tools, patches Ruby files |
| `selenium-demo-recorder` | Reads a feature file, drives the browser through every scenario, produces a video recording with chapter markers and a PDF evidence trail |

Two MCP servers provide the browser layer:

| Server | Package | Used by |
|---|---|---|
| `playwright-test` | `@playwright/test` | planner, generator, healer (`generator_setup_page`, `planner_save_plan`, test runner tools) |
| `playwright-browser` | `@playwright/mcp` with `--caps devtools,pdf` | demo recorder (`browser_start_video`, `browser_pdf_save`, `browser_highlight`, etc.) |

---

## Prerequisites

### 1. Node.js

Required to run both Playwright MCP servers.

- Download from [nodejs.org](https://nodejs.org) (LTS recommended)
- Verify: `node --version` and `npm --version`

### 2. Claude Code

- Install the Claude Code CLI or IDE extension
- Sign in with your Anthropic account

### 3. Ruby + Bundler

Required only if you intend to **run** the generated tests. Not needed for planning or generation alone.

- Windows: [RubyInstaller](https://rubyinstaller.org) (include MSYS2 when prompted)
- Verify: `ruby --version` and `bundle --version`

---

## Setup

### 1. Clone the repo

```bash
git clone <repo-url>
cd SeleniumAgents
```

### 2. Install Node dependencies

```bash
npm install
```

This installs all three Node packages declared in `package.json`:

| Package | Used for |
|---|---|
| `@playwright/test` | `playwright run-test-mcp-server` — browser tools for the planner, generator, and healer agents |
| `@playwright/mcp` | Full browser automation MCP server used by the demo recorder (video, PDF, highlight, annotate) |
| `pdf-lib` | PDF merging used by `scripts/merge-pdfs.mjs` to consolidate per-step PDFs into one file per scenario |

> The advanced `@playwright/mcp` capabilities (video recording, PDF export, element highlighting, annotations) are **opt-in** and must be unlocked via capability flags at server startup. See [MCP server configuration](#mcp-server-configuration) for details.

### 3. Install Playwright browsers

```bash
npx playwright install chromium
```

Install additional browsers if needed:

```bash
npx playwright install firefox
npx playwright install webkit
```

### 4. Open in Claude Code

Open the `SeleniumAgents` folder in Claude Code (CLI or IDE extension). The `.mcp.json` is read automatically on startup and connects both MCP servers.

### 5. Verify the MCP connection

Type `/mcp` in the Claude Code chat. You should see both servers connected:

```
Project (2)
  playwright-test     ✓ Connected
  playwright-browser  ✓ Connected
```

If either shows **Failed**, check that Node.js is in your PATH and re-run the install steps above.

---

## MCP server configuration

Both servers are configured in `.mcp.json` at the project root. Claude Code reads this file on startup and connects to each server automatically.

```json
{
  "mcpServers": {
    "playwright-test": {
      "command": "cmd",
      "args": ["/c", "npx", "playwright", "run-test-mcp-server"]
    },
    "playwright-browser": {
      "command": "cmd",
      "args": [
        "/c", "npx", "@playwright/mcp@latest",
        "--caps", "devtools,pdf",
        "--output-dir", "C:\\Users\\PaulYardley\\Projects\\SeleniumAgents\\demo"
      ]
    }
  }
}
```

### Why `--caps devtools,pdf` is required

`@playwright/mcp` gates its more powerful tools behind named capability flags. Without these flags the server starts successfully but silently omits the tools — they will not appear in Claude Code's tool list and any attempt to call them returns "Tool not found".

| Flag | Tools it unlocks |
|---|---|
| `devtools` | `browser_highlight`, `browser_hide_highlight`, `browser_annotate`, `browser_start_video`, `browser_stop_video`, `browser_video_chapter` |
| `pdf` | `browser_pdf_save` |

The basic navigation and interaction tools (`browser_navigate`, `browser_click`, `browser_type`, `browser_snapshot`, etc.) are always available regardless of caps.

### Why `--output-dir` is set

Video recordings and PDF snapshots produced by the demo recorder are written to the filesystem by the MCP server process, not by Claude Code directly. The `--output-dir` flag tells the server where to place those files. Setting it to the project's `demo/` directory keeps all recording output co-located with the project and ensures the paths reported by the agent are predictable.

If you move or rename the project, update the `--output-dir` path in `.mcp.json` accordingly and restart Claude Code.

---

## Using the agents

Invoke agents by typing `@<agent-name>` in the Claude Code chat, or just describe what you want in plain English.

### Plan tests for a site

```
@selenium-test-planner

Plan tests for https://www.saucedemo.com/ — cover login, product listing,
cart, and checkout. Save the plan.
```

### Generate a test from a plan item

```
@selenium-test-generator

<test-suite>Login</test-suite>
<test-name>Valid credentials log in successfully</test-name>
<feature-file>features/login/valid-login.feature</feature-file>
<steps-file>features/step_definitions/login_steps.rb</steps-file>
<body>
  Steps:
  1. Navigate to https://www.saucedemo.com/
  2. Enter username "standard_user" and password "secret_sauce"
  3. Click Login
  Expected: User is redirected to the products page
</body>
```

### Heal failing tests

```
@selenium-test-healer

Run the test suite and fix any failures.
```

### Record a demo

```
Record a demo of features/cart/cart.feature
```

See [Demo recorder](#demo-recorder) below for full details.

---

## Demo recorder

The `selenium-demo-recorder` agent creates stakeholder-ready demo recordings by driving a real browser through each scenario in a feature file. It produces a video with per-scenario chapter markers and a sequence of annotated PDF screenshots as an evidence trail.

### What it produces

| Output | Location | Description |
|---|---|---|
| Video | `demo/recordings/<area>-demo.webm` | Full recording of all scenarios with chapter markers |
| PDFs | `demo/screenshots/<area>-S<N>.pdf` | One multi-page PDF per scenario — cover page followed by a page per key moment |

Each scenario PDF contains:
- **Page 1 — Cover** — scenario number, title, and full Gherkin step list with each keyword on its own line, styled to match the video chapter card
- **Subsequent pages** — captured at key moments during execution:
  - After a page navigation
  - After a form submission or button click that changes the page
  - At every `Then` assertion step (with the asserted element annotated)
  - A failure page if a step errors (recording continues with the next scenario)

### How it works

1. **Parses the feature file** — extracts every Scenario (expanding `Scenario Outline` rows), preserving Background steps and Gherkin keywords.
2. **Reads step definitions** — loads the matching `_steps.rb` files to understand what URL and element each step targets.
3. **Starts video recording** via `browser_start_video`.
4. **For each scenario**:
   - Inserts a **video chapter** (`browser_video_chapter`) with the scenario number, title, and each Gherkin step on its own line.
   - Saves a **cover PDF** by navigating to `about:blank`, injecting styled HTML matching the chapter card (dark background, purple Gherkin keywords), and capturing with `browser_pdf_save`.
   - Navigates to the test starting page from a clean browser state.
   - Executes each step:
     - **Highlights** the target element before interacting (`browser_highlight`) so viewers can clearly see what is being acted on.
     - Performs the action (`browser_click`, `browser_type`, `browser_select_option`, etc.).
     - **Removes the highlight** (`browser_hide_highlight`) to keep the recording clean.
     - For assertion steps, **annotates** the asserted element with the step text (`browser_annotate`) before saving the PDF.
     - **Saves a per-step PDF** at navigation, submit, and assertion points.
   - **Merges** all per-step PDFs (cover first) into `<area>-S<N>.pdf` using `scripts/merge-pdfs.mjs`, then deletes the intermediate files.
   - **Labels** any MCP session files (`page-*.yml`, `console-*.log`) with the area and scenario number using `scripts/rename-session-files.mjs`.
5. **Stops recording** via `browser_stop_video`.
6. **Reports** the video path, all PDF paths, and pass/fail status per scenario.

### How to invoke

Provide the feature file path and the agent handles everything else:

```
Record a demo of features/cart/cart.feature
```

```
Create a demo recording for features/login/login.feature
```

You can also specify a base URL if it differs from what is configured in `features/support/env.rb`:

```
Record a demo of features/checkout/checkout.feature against https://www.saucedemo.com
```

### Example output structure

After recording `features/cart/cart.feature` with 4 scenarios:

```
demo/
  recordings/
    cart-demo.webm
  screenshots/
    cart-S1.pdf    ← cover + navigate + submit + assert pages for scenario 1
    cart-S2.pdf    ← cover + assert pages for scenario 2
    cart-S3.pdf
    cart-S4.pdf
  page-cart-S1-2026-05-30T13-35-20-482Z.yml    ← labelled MCP ARIA snapshots
  console-cart-S2-2026-05-30T13-38-30-974Z.log  ← labelled MCP console logs
```

---

## Running generated tests

Generated tests live in the `features/` directory of this project.

### First-time Ruby setup

On Windows, the precompiled nokogiri gem may be blocked by Application Control policies. Configure Bundler to compile gems from source before installing:

```powershell
bundle config set --local force_ruby_platform true
bundle install
```

> **Requires MSYS2/DevKit.** RubyInstaller includes this — select "MSYS2 and MINGW development toolchain" during installation, or run `ridk install` afterwards.

### Running tests

```powershell
bundle exec cucumber                        # all tests
bundle exec cucumber features/login/        # login suite only
bundle exec cucumber --tags "@smoke"        # smoke tag
bundle exec cucumber --tags "@cart"         # by tag
$env:HEADLESS="false"; bundle exec cucumber # visible browser
$env:BROWSER="firefox"; bundle exec cucumber # Firefox
```

---

## Project structure

```
SeleniumAgents/
├── .claude/
│   └── agents/
│       ├── selenium-test-planner.md     # Planner agent definition
│       ├── selenium-test-generator.md   # Generator agent definition
│       ├── selenium-test-healer.md      # Healer agent definition
│       └── selenium-demo-recorder.md    # Demo recorder agent definition
├── demo/
│   ├── recordings/                      # Video output (.webm)
│   └── screenshots/                     # PDF evidence trail
├── features/
│   ├── cart/
│   │   └── cart.feature
│   ├── checkout/
│   │   └── checkout.feature
│   ├── login/
│   │   └── login.feature
│   ├── products/
│   │   ├── products.feature
│   │   └── product_detail.feature
│   ├── step_definitions/
│   │   ├── cart_steps.rb
│   │   ├── checkout_steps.rb
│   │   ├── login_steps.rb
│   │   ├── products_steps.rb
│   │   └── product_detail_steps.rb
│   └── support/
│       ├── env.rb                       # Capybara / Selenium config
│       └── hooks.rb                     # Before/After hooks
├── scripts/
│   ├── merge-pdfs.mjs                   # Merges per-step PDFs into one per-scenario PDF
│   └── rename-session-files.mjs         # Labels MCP page-*.yml / console-*.log with area + scenario number
├── specs/
│   └── saucedemo.plan.md                # Test plan (source for generator)
├── .mcp.json                            # MCP server config (both servers)
├── .gitignore                           # Excludes node_modules, MCP session logs, etc.
├── Gemfile                              # Ruby dependencies
├── package.json                         # Node dependencies (playwright/test, playwright/mcp, pdf-lib)
├── CLAUDE.md                            # Codebase instructions for Claude
└── README.md                            # This file
```
