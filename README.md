# Polarisor

**AI-native personal infrastructure** — a modular ecosystem of 15+ interconnected projects covering autonomous agents, information digestion, knowledge management, and development tooling.

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                      Polarisor Ecosystem                     │
├──────────────┬──────────────┬───────────────┬───────────────┤
│  AI Agent    │  IDE Copilot │ Info Digest   │  Auto Office  │
│  Framework   │  Hub         │ Engine        │  Reports      │
│              │              │               │               │
│ ┌──────────┐ │ ┌──────────┐ │ ┌───────────┐ │ ┌───────────┐ │
│ │PolarClaw │ │ │PolarCopi-│ │ │  digist   │ │ │AutoOffice │ │
│ │+Memory   │ │ │lot       │ │ │           │ │ │           │ │
│ │+Pilot    │ │ │          │ │ │ KnowLever │ │ │PPT/PDF/   │ │
│ │          │ │ │ Hub Web  │ │ │           │ │ │Word/LaTeX │ │
│ │LLM Route │ │ │ MCP Gate │ │ │ Clock(UI) │ │ │/HTML      │ │
│ └──────────┘ │ └──────────┘ │ └───────────┘ │ └───────────┘ │
├──────────────┴──────────────┴───────────────┴───────────────┤
│                     Infrastructure Layer                      │
│  PolarPort │ PolarProcess │ PolarPrivate │ PolarOps │ SOT   │
│  (Ports)   │ (Daemon)     │ (Secrets)    │ (Monitor)│Agent  │
├─────────────────────────────────────────────────────────────┤
│                      Agent_core (Rules & Protocols)          │
└─────────────────────────────────────────────────────────────┘
```

## Quick Start

```bash
# Clone this repo
git clone https://github.com/beichenO2/Polarisor_OpenSource.git
cd Polarisor_OpenSource

# Install a specific skill
./install.sh ai-agent        # AI Agent framework
./install.sh ide-copilot     # IDE Copilot Hub
./install.sh info-digest     # Information digestion engine
./install.sh auto-office     # Multi-format report generation
./install.sh quant           # Quantitative trading
./install.sh infra           # Infrastructure layer
./install.sh full            # Everything
```

## Skills

| Skill | Description | Key Projects |
|-------|-------------|--------------|
| **ai-agent** | Multi-model routing + semantic memory + autonomous planning | PolarClaw, PolarPilot, Agent_core |
| **ide-copilot** | Cursor/VSCode Agent Hub with web console | PolarCopilot, Agent_core |
| **info-digest** | Multi-platform scraping → LLM summary → knowledge graph | digist, KnowLever, Clock |
| **auto-office** | One dataset, five formats (PPT/PDF/Word/LaTeX/HTML) | AutoOffice |
| **quant** | AI-generated strategies + backtesting framework | tqsdk |
| **infra** | Port management + process daemon + secrets + monitoring | PolarPort, PolarProcess, PolarPrivate, PolarOps, SOTAgent |

## Projects

| Project | Role | Highlights |
|---------|------|------------|
| [PolarClaw](https://github.com/beichenO2/PolarClaw_OpenSource) | Agent OS | LLM Router, Memory Blocks, Skill ecosystem, YOLO engine |
| [PolarCopilot](https://github.com/beichenO2/PolarCopilot_OpenSource) | IDE Agent Hub | Hub Web UI, Agent registry, MCP bridge, SSoT management |
| [digist](https://github.com/beichenO2/digist_OpenSource) | Info Digest Engine | 11-platform scraper, Knowledge graph, Evolution pipeline |
| [AutoOffice](https://github.com/beichenO2/AutoOffice_OpenSource) | Report Generator | Multi-format output, De-AI flavor, Template engine |
| [KnowLever](https://github.com/beichenO2/KnowLever_OpenSource) | Knowledge Base | RAG retrieval, Wiki builder, Skill distillation |
| [Agent_core](https://github.com/beichenO2/Agent_core_OpenSource) | Design Rules | Agent protocols, Principles, Coordination rules |
| [PolarPilot](https://github.com/beichenO2/PolarPilot_OpenSource) | Autonomous Planner | Task decomposition, Self-driving execution |
| [SOTAgent](https://github.com/beichenO2/SOTAgent_OpenSource) | State Manager | Service discovery, Git sync, API gateway |
| [PolarPort](https://github.com/beichenO2/PolarPort_OpenSource) | Port Service | Idempotent port allocation for all services |
| [PolarProcess](https://github.com/beichenO2/PolarProcess_OpenSource) | Process Daemon | Auto-restart, Health monitoring, Crash recovery |
| [PolarPrivate](https://github.com/beichenO2/PolarPrivate_OpenSource) | Secret Vault | Key management frontend & backend (no actual keys) |
| [PolarOps](https://github.com/beichenO2/PolarOps_OpenSource) | Ops Monitor | Health aggregation, Checkup events |
| [Clock](https://github.com/beichenO2/PolarClock_OpenSource) | Pomodoro + Digest UI | Time management + digist visualization |
| [tqsdk](https://github.com/beichenO2/tqsdk_OpenSource) | Quant Trading | AI strategy generation + backtesting |
| [PolarDesign](https://github.com/beichenO2/PolarDesign_OpenSource) | Design System | Unified visual language, Component library |

## Technical Highlights

- **Multi-model LLM routing** with fallback chains and cost optimization
- **Semantic memory system** — compress unstructured knowledge into high-density blocks with O(1) retrieval
- **Agent coordination protocol** — 15+ agents collaborate via shared SSoT and event-driven architecture
- **Self-evolving information pipeline** — automated content quality improvement through feedback loops
- **Hub-and-spoke MCP architecture** — IDE agents communicate through standardized MCP channels
- **Zero-downtime process management** — automatic restart, health monitoring, graceful degradation

## Requirements

- Node.js ≥ 20
- Python ≥ 3.11 (for some modules)
- Git
- macOS or Linux

## License

MIT
