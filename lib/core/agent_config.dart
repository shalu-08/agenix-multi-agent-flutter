/// Metadata for each agent displayed in the UI.
class AgentConfig {
  final String id;
  final String label;
  final String icon;
  final String description;

  const AgentConfig({
    required this.id,
    required this.label,
    required this.icon,
    required this.description,
  });
}

/// All available agent configs.
const kAgentConfigs = [
  AgentConfig(
    id: 'orchestrator',
    label: 'Smart Assistant',
    icon: '🧠',
    description:
        'Routes your request to the right specialist. Ask anything — news, weather, jokes, or general questions.',
  ),
  AgentConfig(
    id: 'news',
    label: 'News Agent',
    icon: '🗞️',
    description: 'Fetches real-time news headlines. Search by topic or get top stories.',
  ),
  AgentConfig(
    id: 'weather',
    label: 'Weather Agent',
    icon: '🌤️',
    description: 'Checks current weather conditions for any location worldwide.',
  ),
  AgentConfig(
    id: 'entertainment',
    label: 'Entertainment Agent',
    icon: '😂',
    description: 'Tells jokes and provides fun content to lighten the mood.',
  ),
];
