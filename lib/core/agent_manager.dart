import 'package:agenix/agenix.dart';
import 'package:flutter/foundation.dart';
import '../data/in_memory_data_store.dart';
import '../tools/app_tools.dart';

/// Singleton that creates and holds all agents.
class AgentManager {
  AgentManager._();
  static final AgentManager instance = AgentManager._();

  final Map<String, Agent> _agents = {};
  bool _initialized = false;

  bool get isInitialized => _initialized;

  Agent? getAgent(String id) => _agents[id];

  List<String> get availableAgentIds => _agents.keys.toList();

  Future<void> initialize() async {
    if (_initialized) return;

    const apiKey = String.fromEnvironment('GEMINI_API_KEY');
    if (apiKey.isEmpty) {
      debugPrint('⚠️ GEMINI_API_KEY not set. Online agents will not be available.');
      _initialized = true;
      return;
    }

    final dataStore = InMemoryDataStore();
    LLM llm() => LLM.geminiLLM(apiKey: apiKey, modelName: 'gemini-2.0-flash');

    // --- Orchestrator ---
    final orchestrator = await Agent.create(
      dataStore: dataStore,
      llm: llm(),
      name: 'Orchestrator',
      role: 'You are a smart orchestrator. You understand the user\'s intent, '
          'remember previous context, and decide the best course of action. '
          'For news queries, delegate to NewsAgent. For weather, delegate to WeatherAgent. '
          'For jokes/fun, delegate to EntertainmentAgent. '
          'For general questions, answer directly with your own knowledge.',
      pathToSystemData: 'assets/system_data.json',
    );
    // Register all tools on the orchestrator so it can handle any request
    _registerNewsTools(orchestrator);
    _registerWeatherTools(orchestrator);
    _registerEntertainmentTools(orchestrator);
    _registerSearchTools(orchestrator);
    _agents['orchestrator'] = orchestrator;

    // --- News Agent ---
    final newsAgent = await Agent.create(
      dataStore: dataStore,
      llm: llm(),
      name: 'NewsAgent',
      role: 'Specialist agent that fetches and presents news headlines.',
      pathToSystemData: 'assets/agents/news_agent.json',
    );
    _registerNewsTools(newsAgent);
    _agents['news'] = newsAgent;

    // --- Weather Agent ---
    final weatherAgent = await Agent.create(
      dataStore: dataStore,
      llm: llm(),
      name: 'WeatherAgent',
      role: 'Specialist agent that checks weather for any location.',
      pathToSystemData: 'assets/agents/weather_agent.json',
    );
    _registerWeatherTools(weatherAgent);
    _agents['weather'] = weatherAgent;

    // --- Entertainment Agent ---
    final entertainmentAgent = await Agent.create(
      dataStore: dataStore,
      llm: llm(),
      name: 'EntertainmentAgent',
      role: 'Specialist agent that tells jokes and provides fun content.',
      pathToSystemData: 'assets/agents/entertainment_agent.json',
    );
    _registerEntertainmentTools(entertainmentAgent);
    _agents['entertainment'] = entertainmentAgent;

    _initialized = true;
    debugPrint('✅ AgentManager initialized with ${_agents.length} agents.');
  }

  void _registerNewsTools(Agent agent) {
    agent.toolRegistry.registerTool(
      NewsTool(
        name: 'news_tool',
        description: 'Fetches latest real-time news headlines. Can search by topic.',
        parameters: [
          ParameterSpecification(
            name: 'topic',
            type: 'String',
            description:
                'Optional topic/category (e.g. sports, technology). Leave empty for top headlines.',
            required: false,
          ),
        ],
      ),
    );
  }

  void _registerWeatherTools(Agent agent) {
    agent.toolRegistry.registerTool(
      WeatherTool(
        name: 'weather_tool',
        description: 'Gets current weather for a location.',
        parameters: [
          ParameterSpecification(
            name: 'location',
            type: 'String',
            description: 'The location to check weather for.',
            required: true,
          ),
        ],
      ),
    );
  }

  void _registerEntertainmentTools(Agent agent) {
    agent.toolRegistry.registerTool(
      JokeTool(name: 'joke_tool', description: 'Tells a random joke.'),
    );
  }

  void _registerSearchTools(Agent agent) {
    agent.toolRegistry.registerTool(
      SearchTool(
        name: 'search_tool',
        description: 'Searches the web for any query and returns results.',
        parameters: [
          ParameterSpecification(
            name: 'query',
            type: 'String',
            description: 'The search query.',
            required: true,
          ),
        ],
      ),
    );
  }
}
