# Agenix Multi-Agent Flutter App

A Flutter app that goes beyond the typical "button → API → response" pattern. Built with [Agenix](https://pub.dev/packages/agenix), this app uses AI agents that **understand intent**, **remember context**, and **decide what to do next**.

## What Makes This Different

Traditional apps: `input → output`
This app: `input → understand → remember → reason → act`

Each agent doesn't just respond — it figures things out step by step.

## Architecture

```
┌─────────────────────────────────────────┐
│              Flutter UI                  │
│  (Home Screen → Agent Selection → Chat)  │
└──────────────┬──────────────────────────┘
               │
       ┌───────▼────────┐
       │  AgentManager   │  ← Singleton, initializes all agents
       └───────┬────────┘
               │
    ┌──────────┼──────────────┬──────────────┐
    ▼          ▼              ▼              ▼
┌────────┐ ┌────────┐ ┌──────────┐ ┌──────────────┐
│Orchestr│ │ News   │ │ Weather  │ │Entertainment │
│  ator  │ │ Agent  │ │  Agent   │ │    Agent     │
└───┬────┘ └───┬────┘ └────┬─────┘ └──────┬───────┘
    │          │           │              │
    ▼          ▼           ▼              ▼
  All Tools  NewsTool  WeatherTool     JokeTool
```


## Agents

| Agent | Role | Tools |
|-------|------|-------|
| 🧠 Smart Assistant (Orchestrator) | Understands intent, routes to specialists, handles multi-step reasoning | All tools |
| 🗞️ News Agent | Fetches real-time headlines by topic | `news_tool` |
| 🌤️ Weather Agent | Gets current weather for any location | `weather_tool` |
| 😂 Entertainment Agent | Tells jokes and fun content | `joke_tool` |

## Key Concepts

- **Context Memory** — Agents remember previous messages in a conversation and use that context for follow-up questions
- **Intent Understanding** — The orchestrator figures out *what* you want before deciding *how* to do it
- **Tool-Based Actions** — Agents use registered tools (APIs, search, etc.) to perform real actions
- **Multi-Agent Routing** — Agenix internally delegates sub-tasks to the most appropriate agent when needed

## Getting Started

### Prerequisites

- Flutter SDK `^3.10.8`
- A Gemini API key from [Google AI Studio](https://aistudio.google.com/)

### Run

```bash
flutter run --dart-define=GEMINI_API_KEY=your_api_key_here
```

For web:
```bash
flutter run -d chrome --dart-define=GEMINI_API_KEY=your_api_key_here
```

### Project Structure

```
lib/
├── main.dart                 # App entry point & bootstrap
├── core/
│   ├── agent_config.dart     # Agent metadata for UI
│   └── agent_manager.dart    # Singleton that creates & holds all agents
├── data/
│   └── in_memory_data_store.dart  # Conversation memory (in-memory)
├── llm/
│   ├── gemma_llm.dart        # Conditional export (mobile/web)
│   ├── gemma_llm_mobile.dart # Offline model (Qwen via flutter_gemma)
│   └── gemma_llm_stub.dart   # Web stub
├── tools/
│   └── app_tools.dart        # NewsTool, WeatherTool, SearchTool, JokeTool
├── ui/
│   ├── home_screen.dart      # Agent selection grid
│   └── chat_screen.dart      # Chat interface
└── utils/
    └── latency_tracker.dart  # Performance tracking
```

## What's Next

- [ ] Multi-agent chaining (agent A calls agent B mid-conversation)
- [ ] Persistent conversation history (Hive/SQLite)
- [ ] Streaming responses
- [ ] Offline agent with on-device Qwen model
- [ ] Voice input/output

## License

MIT
