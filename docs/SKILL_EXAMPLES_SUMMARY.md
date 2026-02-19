# ZeroClaw Skill Examples Summary

Complete guide with working examples demonstrating 100% compatible skill formats.

## 📚 Documentation

### Main Guide
- **File**: `docs/skill-formatting-guide.md`
- **Content**: Complete reference for SKILL.toml and SKILL.md formats
- **Includes**: Schema, best practices, validation, troubleshooting

### Skills Directory README
- **File**: `~/.zeroclaw/workspace/skills/README.md`
- **Content**: Quick start, structure overview, common patterns
- **Includes**: Validation checklist, troubleshooting tips

---

## 🎯 Working Examples

All examples are located in `~/.zeroclaw/workspace/skills/`

### Example 1: weather_reporter (SKILL.toml)

**Location**: `~/.zeroclaw/workspace/skills/weather_reporter/`

**Format**: Structured TOML with executable tools

**Files**:
```
weather_reporter/
├── SKILL.toml                    ← Manifest with tools
└── scripts/
    └── format_report.py          ← Python script
```

**What it demonstrates**:
- ✅ Complete SKILL.toml structure
- ✅ Multiple tool definitions (HTTP, shell)
- ✅ Tool parameters and arguments
- ✅ Comprehensive prompts for LLM
- ✅ {baseDir} placeholder usage
- ✅ Metadata (author, tags, version)

**Key sections**:
```toml
[skill]
name = "weather_reporter"
description = "Fetch weather data and generate formatted reports"
version = "1.0.0"
author = "ZeroClaw Examples"
tags = ["weather", "reporting", "api"]

[[tools]]
name = "get_current_weather"
kind = "http"
command = "https://api.openweathermap.org/data/2.5/weather"

[[tools]]
name = "format_report"
kind = "shell"
command = "python3 {baseDir}/scripts/format_report.py"

[[prompts]]
text = "When using weather tools: ..."
```

**Use this as reference for**: API integration, HTTP tools, shell scripts

---

### Example 2: file_processor (SKILL.md)

**Location**: `~/.zeroclaw/workspace/skills/file_processor/`

**Format**: Simple markdown documentation

**Files**:
```
file_processor/
└── SKILL.md                      ← Markdown documentation
```

**What it demonstrates**:
- ✅ SKILL.md format (simple, no TOML)
- ✅ Comprehensive documentation
- ✅ Usage examples and patterns
- ✅ Error handling guide
- ✅ Performance notes
- ✅ Troubleshooting section

**Key sections**:
```markdown
# File Processor Skill

Batch process files with validation, transformation, and reporting.

## Quick Start

```bash
python3 scripts/validate.py input.json
```

## Supported Formats

| Format | Read | Write |
|--------|------|-------|
| JSON | ✅ | ✅ |
| CSV | ✅ | ✅ |

## Scripts

### `validate.py`
Validates file format and structure.
```

**Use this as reference for**: Documentation-heavy skills, complex workflows, reference materials

---

### Example 3: data_analyzer (Hybrid - TOML + MD)

**Location**: `~/.zeroclaw/workspace/skills/data_analyzer/`

**Format**: Both SKILL.toml and SKILL.md (hybrid approach)

**Files**:
```
data_analyzer/
├── SKILL.toml                    ← Structured tools
├── SKILL.md                      ← Comprehensive docs
└── scripts/
    └── load_data.py              ← Python script
```

**What it demonstrates**:
- ✅ Hybrid format (TOML takes precedence)
- ✅ Structured tools in TOML
- ✅ Detailed documentation in MD
- ✅ Best of both worlds
- ✅ How to combine formats effectively

**Key structure**:
```
SKILL.toml:
- Defines 4 executable tools
- Includes metadata and prompts
- Structured for agent execution

SKILL.md:
- Provides detailed usage guide
- Includes examples and patterns
- Explains data quality checks
- Offers troubleshooting tips
```

**Use this as reference for**: Complex skills, production deployments, maximum clarity

---

## 🔍 Comparison Matrix

| Aspect | weather_reporter | file_processor | data_analyzer |
|--------|------------------|----------------|---------------|
| **Format** | SKILL.toml | SKILL.md | Both |
| **Tools** | 3 (HTTP, shell) | Described only | 4 (shell) |
| **Metadata** | Full | Limited | Full |
| **Documentation** | Prompts | Comprehensive | Both |
| **Complexity** | Medium | Low | High |
| **Best for** | API integration | Reference | Production |

---

## 📋 Quick Reference

### When to Use Each Format

**Use SKILL.toml when**:
- ✅ Skill has executable tools
- ✅ Tools need parameters
- ✅ You want structured metadata
- ✅ Production-ready skill

**Use SKILL.md when**:
- ✅ Documentation-only skill
- ✅ Complex workflows (described)
- ✅ Quick prototyping
- ✅ Reference material

**Use Both when**:
- ✅ Complex production skill
- ✅ Need both tools and docs
- ✅ Maximum clarity required
- ✅ Team collaboration

---

## 🚀 Getting Started

### Step 1: Review Examples

```bash
# Look at SKILL.toml example
cat ~/.zeroclaw/workspace/skills/weather_reporter/SKILL.toml

# Look at SKILL.md example
cat ~/.zeroclaw/workspace/skills/file_processor/SKILL.md

# Look at hybrid example
cat ~/.zeroclaw/workspace/skills/data_analyzer/SKILL.toml
cat ~/.zeroclaw/workspace/skills/data_analyzer/SKILL.md
```

### Step 2: Read the Guide

```bash
# Full reference documentation
cat docs/skill-formatting-guide.md
```

### Step 3: Create Your Skill

```bash
# Create directory
mkdir -p ~/.zeroclaw/workspace/skills/my_skill

# Copy example SKILL.toml or SKILL.md
cp ~/.zeroclaw/workspace/skills/weather_reporter/SKILL.toml \
   ~/.zeroclaw/workspace/skills/my_skill/

# Edit for your use case
nano ~/.zeroclaw/workspace/skills/my_skill/SKILL.toml
```

### Step 4: Test

```bash
# List skills
zeroclaw skills list

# Should show your new skill
```

---

## ✅ Validation Checklist

Before deploying:

- [ ] Directory exists: `~/.zeroclaw/workspace/skills/<name>/`
- [ ] `SKILL.toml` or `SKILL.md` present
- [ ] `[skill]` section has `name` and `description`
- [ ] All tools have `name`, `description`, `kind`, `command`
- [ ] Scripts are executable: `chmod +x scripts/*.py`
- [ ] No hardcoded secrets
- [ ] Description is clear
- [ ] Test with: `zeroclaw skills list`

---

## 🔧 Common Patterns

### Pattern 1: Simple HTTP Tool

```toml
[[tools]]
name = "fetch_data"
description = "Fetch data from API"
kind = "http"
command = "https://api.example.com/data"
args = { key = "value" }
```

### Pattern 2: Shell Script

```toml
[[tools]]
name = "process"
description = "Process data"
kind = "shell"
command = "python3 {baseDir}/scripts/process.py"
args = { input = "data.csv" }
```

### Pattern 3: Multi-Step Workflow

```toml
[[tools]]
name = "step_1"
kind = "shell"
command = "python3 {baseDir}/scripts/step1.py"

[[tools]]
name = "step_2"
kind = "shell"
command = "python3 {baseDir}/scripts/step2.py"

[[tools]]
name = "step_3"
kind = "shell"
command = "python3 {baseDir}/scripts/step3.py"
```

---

## 📖 Full Documentation

For complete details, see:

- **Main Guide**: `docs/skill-formatting-guide.md`
  - Complete SKILL.toml schema
  - SKILL.md best practices
  - Tool kinds and parameters
  - Prompt injection details
  - Migration guides
  - API reference

- **Skills Directory**: `~/.zeroclaw/workspace/skills/README.md`
  - Quick start
  - Structure overview
  - Common patterns
  - Troubleshooting

---

## 🎓 Learning Path

1. **Beginner**: Start with `file_processor` (SKILL.md)
   - Simple format
   - Easy to understand
   - Good for documentation

2. **Intermediate**: Study `weather_reporter` (SKILL.toml)
   - Structured format
   - Multiple tools
   - Real-world example

3. **Advanced**: Explore `data_analyzer` (Hybrid)
   - Both formats
   - Complex workflows
   - Production patterns

4. **Expert**: Read full guide
   - Complete schema
   - Best practices
   - Advanced patterns

---

## 🐛 Troubleshooting

### Skill not appearing

```bash
# Check directory
ls -la ~/.zeroclaw/workspace/skills/my_skill/

# Check file exists
cat ~/.zeroclaw/workspace/skills/my_skill/SKILL.toml

# Restart agent
zeroclaw agent
```

### Tools not executing

```bash
# Check permissions
chmod +x ~/.zeroclaw/workspace/skills/my_skill/scripts/*.py

# Test script
python3 ~/.zeroclaw/workspace/skills/my_skill/scripts/my_script.py

# Check {baseDir} placeholder
# Should expand to: ~/.zeroclaw/workspace/skills/my_skill
```

### TOML parsing error

```bash
# Validate TOML
python3 -c "import toml; toml.load('SKILL.toml')"
```

---

## 📞 Support

- **Guide**: `docs/skill-formatting-guide.md`
- **Examples**: `~/.zeroclaw/workspace/skills/`
- **README**: `~/.zeroclaw/workspace/skills/README.md`

---

**Ready to create your first skill? Start with the examples above! 🚀**
