# ZeroClaw Skill Formatting Guide

Complete reference for creating 100% compatible skills with ZeroClaw.

## Overview

Skills extend ZeroClaw's capabilities by bundling documentation, tools, and prompts. The app discovers and injects skills into the agent's context automatically.

**Two formats supported:**
- **SKILL.toml** — Structured, recommended for production skills with tools
- **SKILL.md** — Simple markdown, good for documentation-only skills

## Directory Structure

```
~/.zeroclaw/workspace/skills/
├── my_skill_1/
│   ├── SKILL.toml          ← Structured manifest (preferred)
│   └── scripts/            ← Optional: helper scripts
│       └── helper.py
├── my_skill_2/
│   ├── SKILL.md            ← Markdown format (simpler)
│   └── README.md           ← Optional: extended docs
└── my_skill_3/
    ├── SKILL.toml          ← Can have both
    ├── SKILL.md            ← TOML takes precedence
    └── assets/
        └── config.json
```

**Discovery rules:**
- Each skill lives in its own subdirectory under `~/.zeroclaw/workspace/skills/`
- Parser looks for `SKILL.toml` first, then `SKILL.md`
- If both exist, `SKILL.toml` is used
- Directory name becomes the skill name if not specified in manifest

---

## Format 1: SKILL.toml (Recommended)

Structured TOML manifest with full metadata, tools, and prompts.

### Minimal Example

```toml
[skill]
name = "my_skill"
description = "What this skill does"
version = "0.1.0"

[[tools]]
name = "my_tool"
description = "What this tool does"
kind = "shell"
command = "echo 'Hello from my skill'"
```

> If you have no `prompts`, you can define `[skill]` first. Only add `prompts = [...]` before `[skill]` when you need it.

### Complete Example

```toml
# prompts MUST come first (top-level field, before [skill] and [[tools]])
prompts = [
  "Always fetch current weather first before generating reports.",
  "Format output as markdown tables with temperature, humidity, and wind speed.",
]

[skill]
name = "weather_reporter"
description = "Fetch weather data and generate reports"
version = "1.0.0"
author = "Your Name"
tags = ["weather", "reporting", "automation"]

# Tool 1: Shell command
[[tools]]
name = "get_weather"
description = "Fetch current weather for a city"
kind = "shell"
command = "curl -s 'https://api.weather.example.com/current?city=NewYork' | jq '.'"

# Tool 2: HTTP request
[[tools]]
name = "forecast_api"
description = "Get 7-day forecast"
kind = "http"
command = "https://api.weather.example.com/forecast"
args = { days = "7", format = "json" }

# Tool 3: Script execution
[[tools]]
name = "generate_report"
description = "Generate HTML weather report"
kind = "script"
command = "python3 /home/user/.zeroclaw/workspace/skills/weather_reporter/scripts/generate_report.py"
args = { output_format = "html" }
```

### Schema Reference

#### `[skill]` Section (Required)

| Key | Type | Required | Default | Notes |
|-----|------|----------|---------|-------|
| `name` | string | Yes | — | Unique skill identifier (alphanumeric + underscore) |
| `description` | string | Yes | — | One-line summary (shown in skill list) |
| `version` | string | No | `"0.1.0"` | Semantic versioning recommended |
| `author` | string | No | — | Creator name or organization |
| `tags` | array | No | `[]` | Category tags for discovery |

#### `[[tools]]` Section (Optional, Repeatable)

Each `[[tools]]` block defines one executable tool.

| Key | Type | Required | Default | Notes |
|-----|------|----------|---------|-------|
| `name` | string | Yes | — | Tool identifier (alphanumeric + underscore) |
| `description` | string | Yes | — | What the tool does |
| `kind` | string | Yes | — | `"shell"`, `"http"`, or `"script"` |
| `command` | string | Yes | — | Command/URL/script path to execute |
| `args` | table | No | `{}` | Key-value parameters (optional) |

**Tool kinds:**
- `"shell"` — Execute shell command (bash/sh)
- `"http"` — Make HTTP request (GET/POST)
- `"script"` — Run Python/Node/Rust script

#### `prompts` Field (Optional)

`prompts` is a **plain array of strings** and a **top-level field** — it must be defined **before** `[skill]` and `[[tools]]` sections in TOML.

```toml
# CORRECT: prompts at top level, before [skill]
prompts = [
  "Always validate input before processing.",
  "Return results in JSON format.",
]

[skill]
name = "my_skill"
description = "..."

[[tools]]
name = "my_tool"
...
```

```toml
# WRONG: prompts inside [skill] section
[skill]
name = "my_skill"
prompts = ["..."]   # ← parsed as part of [skill], not SkillManifest

# WRONG: array of tables (will fail to parse as Vec<String>)
[[prompts]]
text = "..."
```

> **TOML scoping rule**: In TOML, keys defined after a `[section]` header belong to that section. Since `SkillManifest.prompts` is a top-level field (not inside `SkillMeta`), it must appear before any `[skill]` or `[[tools]]` headers.

### Script Paths

Use **absolute paths** or paths relative to the skill directory. The parser does **not** auto-expand any placeholders — `{baseDir}` is a documentation convention for human readers, not a runtime feature.

```toml
# Correct: absolute path
command = "python3 /home/user/.zeroclaw/workspace/skills/my_skill/scripts/run.py"

# Correct: command on PATH
command = "curl -s https://api.example.com/data"

# Convention only (LLM reads this and resolves the path):
command = "python3 {baseDir}/scripts/run.py"
```

---

## Format 2: SKILL.md (Simple)

Markdown-only format for documentation-heavy skills without structured tools.

### Structure

```markdown
# Skill Name

One-line description here.

## Overview

Detailed explanation of what this skill does.

## Usage

How to use this skill.

### Example 1

```bash
command to run
```

### Example 2

More examples...

## Troubleshooting

Common issues and fixes.
```

### What Gets Parsed

- **Name**: Extracted from directory name (e.g., `stock` from `skills/stock/`)
- **Description**: First non-empty, non-heading line
- **Version**: Hardcoded to `"0.1.0"`
- **Content**: Entire markdown file injected as prompt

### Example

```markdown
# Stock Portfolio Manager

Automated E*TRADE portfolio reporting with OAuth login.

## Quick Start

1. Set up credentials in AWS Parameter Store
2. Run login script
3. Generate report

## Scripts

- `scripts/login.py` — OAuth automation
- `scripts/browser.py` — Chrome control

## Session Management

Sessions expire at midnight ET. Re-run login if needed.
```

**Parsed as:**
```
name: "stock"
description: "Automated E*TRADE portfolio reporting with OAuth login."
version: "0.1.0"
tools: []  (empty)
prompts: [entire markdown content]
```

---

## When to Use Each Format

### Use SKILL.toml When:
- ✅ Skill has executable tools (shell commands, scripts, APIs)
- ✅ You want structured metadata (author, tags, version)
- ✅ Tools need parameters/arguments
- ✅ Skill is production-ready and reusable

### Use SKILL.md When:
- ✅ Skill is documentation-only
- ✅ Tools are described but not executable
- ✅ Quick prototyping or reference material
- ✅ Complex workflows better explained in prose

---

## Best Practices

### 1. Naming Conventions

```toml
# ✅ Good
name = "weather_reporter"
name = "aws_s3_uploader"
name = "slack_notifier"

# ❌ Avoid
name = "WeatherReporter"      # Use snake_case
name = "weather-reporter"     # Use underscore, not hyphen
name = "weather_reporter_v2"  # Version in metadata, not name
```

### 2. Descriptions

```toml
# ✅ Good: Clear, actionable
description = "Fetch weather data and generate HTML reports"

# ❌ Avoid
description = "Weather stuff"           # Too vague
description = "This skill does weather" # Redundant
```

### 3. Tool Organization

```toml
# ✅ Good: Logical grouping
[[tools]]
name = "fetch_data"
description = "Retrieve raw weather data"
kind = "http"
command = "https://api.weather.com/current"

[[tools]]
name = "format_report"
description = "Convert data to HTML report"
kind = "script"
command = "python3 {baseDir}/scripts/format.py"

# ❌ Avoid: Mixing concerns
[[tools]]
name = "do_everything"
description = "Fetch, format, and upload"
kind = "shell"
command = "bash {baseDir}/scripts/all.sh"
```

### 4. Documentation

```toml
# ✅ Good: Clear instructions (top-level, before [skill])
prompts = [
  "When using this skill: 1. Always validate input parameters. 2. Handle errors gracefully. 3. Return results in JSON format.",
]

[skill]
...

# ❌ Avoid: Vague guidance
prompts = ["Use the tools correctly"]
```

### 5. Error Handling

```toml
# ✅ Good: Explicit error cases
[[tools]]
name = "validate_input"
description = "Check if input is valid before processing"
kind = "shell"
command = "python3 {baseDir}/scripts/validate.py"

# ❌ Avoid: Silent failures
[[tools]]
name = "process"
description = "Process the input"
kind = "shell"
command = "python3 {baseDir}/scripts/process.py 2>/dev/null"
```

---

## Skill Injection into Agent

### How Skills Are Discovered

1. **Startup**: Agent loads all skills from `~/.zeroclaw/workspace/skills/`
2. **Open Skills**: Community skills from `~/open-skills/` (auto-cloned from `https://github.com/besoeasy/open-skills`, synced weekly)
3. **Parsing**: Each skill directory scanned for `SKILL.toml` or `SKILL.md`
4. **Injection**: Skills injected into system prompt as compact XML

### What the LLM Sees (Compact Injection)

Skills are injected as a **compact list** — name, description, and file path only. The LLM reads the full skill file on demand:

```xml
## Available Skills

Skills are loaded on demand. Use `read` on the skill path to get full instructions.

<available_skills>
  <skill>
    <name>weather_reporter</name>
    <description>Fetch weather data and generate HTML reports</description>
    <location>/home/user/.zeroclaw/workspace/skills/weather_reporter/SKILL.toml</location>
  </skill>
  
  <skill>
    <name>stock</name>
    <description>Automated E*TRADE portfolio reporting with OAuth login</description>
    <location>/home/user/.zeroclaw/workspace/skills/stock/SKILL.md</location>
  </skill>
</available_skills>
```

> The LLM is instructed to `read` the skill file at `<location>` to get full instructions, tools, and prompts. This keeps the system prompt compact.

### Tool Availability

Tools defined in `SKILL.toml` are visible in `zeroclaw skills list` but are **not** automatically registered as callable agent tools. The LLM reads the skill file and executes tools via the `shell` tool using the command strings.

---

## Open Skills (Community)

ZeroClaw automatically loads community skills from `https://github.com/besoeasy/open-skills`.

### How It Works

- On first run: clones the repo to `~/open-skills/`
- Weekly: pulls updates automatically
- Format: flat `.md` files directly in the repo root (not subdirectories)
- `README.md` is skipped

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `ZEROCLAW_OPEN_SKILLS_ENABLED` | `true` | Set to `0`, `false`, `off`, or `no` to disable |
| `ZEROCLAW_OPEN_SKILLS_DIR` | `~/open-skills` | Override the open-skills directory path |

```bash
# Disable open skills
export ZEROCLAW_OPEN_SKILLS_ENABLED=false

# Use custom directory
export ZEROCLAW_OPEN_SKILLS_DIR=/path/to/my/skills
```

### Open Skills Format

Open skills are single `.md` files (no subdirectory, no TOML):

```
~/open-skills/
├── README.md          ← Skipped
├── weather.md         ← Loaded as skill "weather"
├── git-helper.md      ← Loaded as skill "git-helper"
└── code-review.md     ← Loaded as skill "code-review"
```

---

## CLI Commands

```bash
# List all installed skills (shows name, version, description, tools, tags)
zeroclaw skills list

# Install from GitHub URL (git clone --depth 1)
zeroclaw skills install https://github.com/user/my-skill

# Install from local path (symlink on Unix, junction/copy on Windows)
zeroclaw skills install /path/to/my-skill

# Remove a skill
zeroclaw skills remove my_skill
```

---

## Error Handling

### Silent Skip on Parse Error

If `SKILL.toml` has invalid TOML syntax, the skill is **silently skipped** — no error is shown. Always validate your TOML before deploying:

```bash
# Validate TOML syntax
python3 -c "import tomllib; tomllib.load(open('SKILL.toml', 'rb'))"

# Or with toml-cli
toml-cli validate SKILL.toml
```

### Missing Manifest

Directories without `SKILL.toml` or `SKILL.md` are silently ignored.

---

Before deploying a skill:

- [ ] Skill directory exists: `~/.zeroclaw/workspace/skills/<skill_name>/`
- [ ] `SKILL.toml` or `SKILL.md` present
- [ ] `[skill]` section has `name` and `description`
- [ ] All `[[tools]]` have `name`, `description`, `kind`, `command`
- [ ] Tool `kind` is one of: `"shell"`, `"http"`, `"script"`
- [ ] `{baseDir}` placeholders used for relative paths
- [ ] Scripts are executable: `chmod +x scripts/*.py`
- [ ] No hardcoded secrets (use env vars or Parameter Store)
- [ ] Description is clear and actionable
- [ ] Tags are relevant and lowercase

---

## Examples

See the `examples/` directory for complete working examples:

- `examples/weather_skill/` — SKILL.toml with HTTP tools
- `examples/file_processor/` — SKILL.toml with shell scripts
- `examples/documentation_skill/` — SKILL.md format
- `examples/hybrid_skill/` — Both TOML and MD

---

## Troubleshooting

### Skill Not Appearing

**Problem**: Skill not showing in `zeroclaw skills list`

**Checklist:**
1. Directory exists: `~/.zeroclaw/workspace/skills/<name>/`
2. File exists: `SKILL.toml` or `SKILL.md`
3. TOML is valid: `toml-cli validate SKILL.toml`
4. Restart agent: `zeroclaw agent`

### Tools Not Executing

**Problem**: Tools defined but not running

**Checklist:**
1. Tool `kind` is valid: `"shell"`, `"http"`, or `"script"`
2. `command` path is correct (use `{baseDir}` for relative paths)
3. Scripts are executable: `chmod +x scripts/*.py`
4. No hardcoded paths — use `{baseDir}` placeholder

### Description Not Showing

**Problem**: Skill appears but description is wrong

**Checklist:**
1. For SKILL.toml: Check `[skill]` section `description` field
2. For SKILL.md: First non-empty, non-heading line is used
3. Avoid starting with `#` (heading) or empty lines

---

## Migration from Other Formats

### From OpenClaw Identity Files

If migrating from OpenClaw, skills can be defined in `IDENTITY.md`:

```markdown
## Skills

- weather_reporter: Fetch weather data
- stock_manager: E*TRADE automation
```

**Convert to ZeroClaw:**

1. Create skill directory: `~/.zeroclaw/workspace/skills/weather_reporter/`
2. Create `SKILL.toml` with structured metadata
3. Move scripts to `scripts/` subdirectory
4. Update `{baseDir}` placeholders

---

## API Reference

### Skill Struct (Internal)

```rust
pub struct Skill {
    pub name: String,
    pub description: String,
    pub version: String,
    pub author: Option<String>,
    pub tags: Vec<String>,
    pub tools: Vec<SkillTool>,
    pub prompts: Vec<String>,
    pub location: Option<PathBuf>,
}

pub struct SkillTool {
    pub name: String,
    pub description: String,
    pub kind: String,  // "shell", "http", "script"
    pub command: String,
    pub args: HashMap<String, String>,
}
```

### Loading Function

```rust
pub fn load_skills(workspace_dir: &Path) -> Vec<Skill>
```

Loads all skills from `workspace_dir/skills/` and optional open-skills repo.

---

## See Also

- [ZeroClaw README](../README.md)
- [Commands Reference](./commands-reference.md)
- [Config Reference](./config-reference.md)
- [Skill Examples](../examples/)
