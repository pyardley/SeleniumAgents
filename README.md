# SeleniumAgents

Claude Code subagents that use the Playwright MCP browser tools to generate and heal **Ruby + Cucumber + Capybara + RSpec** test suites — no TypeScript or Playwright test framework required in the target project.

## How it works

Three agents mirror the Playwright_Sanzu planner → generator → healer pipeline:

| Agent | What it does |
|---|---|
| `selenium-test-planner` | Explores a live app and saves a Markdown test plan |
| `selenium-test-generator` | Reads the plan, drives the browser to discover locators, writes `.feature` + `_steps.rb` files |
| `selenium-test-healer` | Runs `bundle exec cucumber`, diagnoses failures with browser tools, patches Ruby files |

The browser layer (`mcp__playwright-test__browser_*`) is shared with Playwright_Sanzu. The agents write Ruby output instead of TypeScript.

---

## Prerequisites

### 1. Node.js

Required to run the Playwright MCP server.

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

This installs `@playwright/test`, which provides the `playwright run-test-mcp-server` command used by the MCP server.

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

Open the `SeleniumAgents` folder in Claude Code (CLI or IDE extension). The `.mcp.json` is read automatically on startup.

### 5. Verify the MCP connection

Type `/mcp` in the Claude Code chat. You should see:

```
Project (1)
  playwright-test   ✓ Connected
```

If it shows **Failed**, check that Node.js is in your PATH and re-run `npm install`.

---

## Using the agents

Invoke agents by typing `@<agent-name>` in the Claude Code chat.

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
bundle exec cucumber --tags "@login"        # by tag
$env:HEADLESS="false"; bundle exec cucumber # visible browser
$env:BROWSER="firefox"; bundle exec cucumber # Firefox
```

---

## Project structure

```
SeleniumAgents/
├── .claude/
│   └── agents/
│       ├── selenium-test-planner.md    # Planner agent definition
│       ├── selenium-test-generator.md  # Generator agent definition
│       └── selenium-test-healer.md     # Healer agent definition
├── features/
│   ├── login/
│   │   └── login.feature               # Login scenarios (SauceDemo)
│   ├── step_definitions/
│   │   └── login_steps.rb              # Login step definitions
│   └── support/
│       ├── env.rb                      # Capybara / Selenium config
│       └── hooks.rb                    # Before/After hooks
├── specs/
│   └── saucedemo.plan.md               # Test plan (source for generator)
├── .mcp.json                           # MCP server config (Playwright)
├── Gemfile                             # Ruby dependencies
├── package.json                        # Node dependency for MCP server
├── CLAUDE.md                           # Codebase instructions for Claude
└── README.md                           # This file
```
