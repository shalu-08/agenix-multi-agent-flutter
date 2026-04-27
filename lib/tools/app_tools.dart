import 'dart:convert';
import 'package:agenix/agenix.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../utils/latency_tracker.dart';

class NewsTool extends Tool {
  NewsTool({required super.name, required super.description, super.parameters});

  @override
  Future<ToolResponse> run(Map<String, dynamic> params) async {
    final sw = Stopwatch()..start();
    try {
      final topic = params['topic'] as String? ?? '';
      final url = topic.isEmpty
          ? Uri.parse('https://news.google.com/rss?hl=en-IN&gl=IN&ceid=IN:en')
          : Uri.parse('https://news.google.com/rss/search?q=${Uri.encodeComponent(topic)}&hl=en-IN&gl=IN&ceid=IN:en');

      final response = await http.get(url).timeout(const Duration(seconds: 10));
      final ms = sw.elapsedMilliseconds;
      debugPrint('⏱️ [NewsTool] API call: ${ms}ms');
      LatencyTracker.instance.add('📰 News API: ${ms}ms');

      if (response.statusCode == 200) {
        final body = response.body;
        final headlines = <String>[];

        final itemRegex = RegExp(r'<item>.*?<title>(.*?)</title>.*?</item>', dotAll: true);
        final matches = itemRegex.allMatches(body);

        for (var i = 0; i < matches.length && i < 10; i++) {
          var title = matches.elementAt(i).group(1) ?? '';
          title = title
              .replaceAll(RegExp(r'<!\[CDATA\[|\]\]>'), '')
              .replaceAll('&amp;', '&')
              .replaceAll('&lt;', '<')
              .replaceAll('&gt;', '>')
              .replaceAll('&quot;', '"')
              .replaceAll('&#39;', "'");
          if (title.isNotEmpty) headlines.add(title);
        }

        if (headlines.isEmpty) {
          return ToolResponse(
            toolName: name,
            isRequestSuccessful: true,
            message: 'No news found for today.',
            needsFurtherReasoning: true,
          );
        }

        final formatted = headlines
            .asMap()
            .entries
            .map((e) => '${e.key + 1}. ${e.value}')
            .join('\n');

        return ToolResponse(
          toolName: name,
          isRequestSuccessful: true,
          message: 'Latest news headlines:\n$formatted',
          needsFurtherReasoning: true,
        );
      }

      return ToolResponse(
        toolName: name,
        isRequestSuccessful: false,
        message: 'Failed to fetch news (status: ${response.statusCode}).',
      );
    } catch (e) {
      return ToolResponse(
        toolName: name,
        isRequestSuccessful: false,
        message: 'Error fetching news: $e',
      );
    }
  }
}

class WeatherTool extends Tool {
  WeatherTool({required super.name, required super.description, required super.parameters});

  @override
  Future<ToolResponse> run(Map<String, dynamic> params) async {
    final location = params['location'] as String? ?? 'London';
    final sw = Stopwatch()..start();
    try {
      final url = Uri.parse(
        'https://wttr.in/${Uri.encodeComponent(location)}?format=j1',
      );
      final res = await http.get(url, headers: {'User-Agent': 'agenix-app'}).timeout(const Duration(seconds: 10));
      final ms = sw.elapsedMilliseconds;
      debugPrint('⏱️ [WeatherTool] API: ${ms}ms');
      LatencyTracker.instance.add('⛅ Weather API: ${ms}ms');

      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        final current = data['current_condition'][0];
        final area = data['nearest_area'][0];
        final resolvedName = area['areaName'][0]['value'];

        final temp = current['temp_C'];
        final feelsLike = current['FeelsLikeC'];
        final humidity = current['humidity'];
        final windSpeed = current['windspeedKmph'];
        final desc = current['weatherDesc'][0]['value'];

        final message = 'Weather in $resolvedName: $desc, $temp°C (feels like $feelsLike°C), '
            'humidity $humidity%, wind $windSpeed km/h.';

        return ToolResponse(
          toolName: name,
          isRequestSuccessful: true,
          message: message,
          data: current,
          needsFurtherReasoning: true,
        );
      }

      return ToolResponse(toolName: name, isRequestSuccessful: false, message: 'Could not fetch weather for $location.');
    } catch (e) {
      return ToolResponse(toolName: name, isRequestSuccessful: false, message: 'Error fetching weather: $e');
    }
  }
}

class SearchTool extends Tool {
  SearchTool({required super.name, required super.description, required super.parameters});

  @override
  Future<ToolResponse> run(Map<String, dynamic> params) async {
    final query = params['query'] as String? ?? '';
    if (query.isEmpty) {
      return ToolResponse(toolName: name, isRequestSuccessful: false, message: 'No search query provided.');
    }
    final sw = Stopwatch()..start();
    try {
      final url = Uri.parse('https://api.duckduckgo.com/?q=${Uri.encodeComponent(query)}&format=json&no_html=1');
      final response = await http.get(url).timeout(const Duration(seconds: 10));
      final ms = sw.elapsedMilliseconds;
      debugPrint('⏱️ [SearchTool] DuckDuckGo API: ${ms}ms');
      LatencyTracker.instance.add('🔍 Search API: ${ms}ms');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final parts = <String>[];

        final abstract_ = data['Abstract'] as String? ?? '';
        if (abstract_.isNotEmpty) parts.add(abstract_);

        final topics = data['RelatedTopics'] as List? ?? [];
        for (var i = 0; i < topics.length && i < 5; i++) {
          final text = topics[i]['Text'] as String? ?? '';
          if (text.isNotEmpty) parts.add('• $text');
        }

        if (parts.isEmpty) {
          return ToolResponse(toolName: name, isRequestSuccessful: true, message: 'No results found for "$query".', needsFurtherReasoning: true);
        }
        return ToolResponse(toolName: name, isRequestSuccessful: true, message: parts.join('\n'), data: data, needsFurtherReasoning: true);
      }
      return ToolResponse(toolName: name, isRequestSuccessful: false, message: 'Search failed (status: ${response.statusCode}).');
    } catch (e) {
      return ToolResponse(toolName: name, isRequestSuccessful: false, message: 'Search error: $e');
    }
  }
}

class JokeTool extends Tool {
  JokeTool({required super.name, required super.description});

  @override
  Future<ToolResponse> run(Map<String, dynamic> params) async {
    final sw = Stopwatch()..start();
    try {
      final url = Uri.parse(
        'https://v2.jokeapi.dev/joke/Any?blacklistFlags=nsfw,racist,sexist&type=single,twopart',
      );
      final response = await http.get(url).timeout(const Duration(seconds: 10));
      final ms = sw.elapsedMilliseconds;
      debugPrint('⏱️ [JokeTool] JokeAPI call: ${ms}ms');
      LatencyTracker.instance.add('🎭 Joke API: ${ms}ms');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final joke = data['type'] == 'single'
            ? data['joke']
            : '${data['setup']}\n${data['delivery']}';

        return ToolResponse(
          toolName: name,
          isRequestSuccessful: true,
          message: joke,
          needsFurtherReasoning: true,
        );
      }

      return ToolResponse(toolName: name, isRequestSuccessful: false, message: 'Could not fetch a joke.');
    } catch (e) {
      return ToolResponse(toolName: name, isRequestSuccessful: false, message: 'Error fetching joke: $e');
    }
  }
}
