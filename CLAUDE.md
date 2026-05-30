# SeleniumAgents

Selenium WebDriver test generation and healing agents for Ruby/Cucumber projects.

## Overview

This project contains three subagents that mirror the Playwright_Sanzu planner→generator→healer pipeline, but output **Ruby + Cucumber + Capybara + RSpec** code instead of TypeScript + Playwright.

The browser interaction layer (`mcp__playwright-test__browser_*`) is shared with Playwright_Sanzu — the same MCP server drives a real browser during planning and generation.

## Reference implementation

Pattern source: `C:\Users\PaulYardley\Projects\SelenuimWebdriver_Ruby\`

All generated `.feature` and `_steps.rb` files must match the conventions established there:
- Semantic Capybara finders (`fill_in`, `click_button`, `click_link`) over raw CSS/XPath
- RSpec `expect(page).to have_*` matchers
- Tags: `@smoke` / `@regression` + a page-level tag (e.g. `@contact`, `@header`)
- `Scenario Outline:` + `Examples:` for data-driven cases
- Step definitions organised by page area in `features/step_definitions/<area>_steps.rb`

## Agents

### selenium-test-planner
Explores a live application using browser tools and saves a Markdown test plan via `planner_save_plan`. Output is framework-agnostic and feeds directly into the generator.

**Invoke when**: you need to plan test coverage for a URL before writing any code.

### selenium-test-generator
Reads a test plan, drives the live app with browser tools to discover real locators, then writes `.feature` and `_steps.rb` files using the `Write` tool.

**Invoke when**: you have a plan item and want to produce a runnable Cucumber scenario.

**Input format**:
```
<test-suite>Feature area name</test-suite>
<test-name>Scenario name</test-name>
<feature-file>features/area/name.feature</feature-file>
<steps-file>features/step_definitions/area_steps.rb</steps-file>
<body>Steps and expectations from the plan</body>
```

### selenium-test-healer
Runs `bundle exec cucumber` via Bash, isolates failures, uses browser tools to find fresh locators, and edits the Ruby files to fix broken tests.

**Invoke when**: tests are failing and you need them diagnosed and patched.

### selenium-demo-recorder
Reads a feature file, drives the live app through every scenario, and produces a demo video (`demo/recordings/<area>-demo.webm`) with per-scenario chapter markers, element highlights, and a sequence of annotated PDF snapshots (`demo/screenshots/`).

**Invoke when**: you want a stakeholder demo recording or a visual evidence trail for a feature file.

**Input format**: provide the feature file path, e.g. `features/cart/cart.feature`.

## MCP server

`.mcp.json` points at the same `playwright run-test-mcp-server` used by Playwright_Sanzu. Verify it is running before invoking any agent (`npx playwright run-test-mcp-server` must be resolvable in PATH).

## Running tests manually

```bash
cd C:\Users\PaulYardley\Projects\SelenuimWebdriver_Ruby
bundle exec cucumber                        # all
bundle exec cucumber -p smoke               # smoke profile
bundle exec cucumber --tags "@contact"      # by tag
HEADLESS=false bundle exec cucumber        # visible browser
BROWSER=firefox bundle exec cucumber       # Firefox
```
