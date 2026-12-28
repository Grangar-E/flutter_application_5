import 'storage.dart';

import 'package:flutter/material.dart';

import 'api.dart';
import 'weather.dart';
import 'weather_repository.dart';
import 'state.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});
  @override
  State<WeatherScreen> createState() => WeatherScreenState();
}

class WeatherScreenState extends State<WeatherScreen> {
  final state = WeatherState(WeatherRepository(WeatherApiClient()));
  bool showFavorites = false;
  late final city = TextEditingController(text: state.lastCity);

  @override
  void dispose() {
    city.dispose();
    super.dispose();
  }

  Future<void> search() async {
    if (state.loading) return;
    showFavorites = false;
    FocusScope.of(context).unfocus();
    final request = state.search(city.text);
    setState(() {});
    await request;
    if (mounted) setState(() {});
  }

  IconData weatherIcon(int code) {
    if (code == 0) return Icons.wb_sunny;
    if (code <= 2) return Icons.cloud_queue;
    if (code == 3) return Icons.cloud;
    if (code == 45 || code == 48) return Icons.foggy;
    if (code >= 95) return Icons.thunderstorm;
    if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
      return Icons.ac_unit;
    }
    return Icons.water_drop;
  }

  IconButton favoriteButton(String name, Color color) {
    final saved = state.favorites.containsKey(name);
    return IconButton(
      icon: Icon(
        saved ? Icons.star : Icons.star_border,
        color: saved ? Colors.amber : color,
      ),
      onPressed: () {
        setState(() {
          state.toggleFavorite(name);
        });
      },
    );
  }

  Widget currentWeather(Weather w) {
    return Card(
      color: Colors.blue.shade800,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    w.city,
                    style: const TextStyle(fontSize: 21, color: Colors.white),
                  ),
                ),
                favoriteButton(w.city, Colors.white),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 14,
              children: [
                Icon(weatherIcon(w.code), color: Colors.white, size: 50),
                Text(
                  '${w.temperature} °C',
                  style: const TextStyle(fontSize: 38, color: Colors.white),
                ),
              ],
            ),
            Text(
              description(w.code),
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
            const Divider(height: 32, color: Colors.white38),
            Text(
              'Влажность: ${w.humidity} %\nВетер: ${w.wind} м/с',
              style: const TextStyle(color: Colors.white, height: 1.6),
            ),
            if (w.pressure != null)
              Text(
                'Давление: ${w.pressure} гПа',
                style: const TextStyle(color: Colors.white, height: 1.6),
              ),
          ],
        ),
      ),
    );
  }

  Widget forecast(Forecast day) {
    String date =
        '${day.date.day.toString().padLeft(2, "0")}.${day.date.month.toString().padLeft(2, "0")}';
    return Card(
      child: ListTile(
        leading: Icon(weatherIcon(day.code), color: Colors.blue.shade800),
        title: Text('$date · ${description(day.code)}'),
        subtitle: Text('Мин. ${day.min}°   Макс. ${day.max}°'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final weather = state.weather;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (Storage.error != null)
                  Text(
                    Storage.error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                TextField(
                  controller: city,
                  onTap: () {
                    setState(() => showFavorites = true);
                  },
                  onChanged: (_) {
                    if (showFavorites) setState(() => showFavorites = false);
                  },
                  enabled: !state.loading,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => search(),
                  decoration: InputDecoration(
                    labelText: 'Город',
                    hintText: 'Например, Москва',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      tooltip: 'Найти',
                      onPressed: search,
                      icon: const Icon(Icons.search),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (showFavorites) ...[
                  for (final entry in state.favorites.entries)
                    ListTile(
                      title: Text(entry.key),
                      trailing: favoriteButton(entry.key, Colors.blue),
                      onTap: () {
                        city.text = entry.value;
                        search();
                      },
                    ),
                  const Divider(),
                ],
                if (state.loading)
                  const Center(child: CircularProgressIndicator())
                else if (state.error != null) ...[
                  Text(state.error!, textAlign: TextAlign.center),
                  TextButton(onPressed: search, child: const Text('Повторить')),
                ],
                if (!state.loading && weather == null && state.error == null)
                  Text(state.message, textAlign: TextAlign.center),
                if (!state.loading && weather != null) ...[
                  Text(
                    '${state.cached ? "Сохранённый прогноз" : "Обновлено"} · ${state.updated.toString().substring(0, 16)}',
                    textAlign: TextAlign.center,
                  ),
                  if (state.cached)
                    TextButton.icon(
                      icon: const Icon(Icons.refresh),
                      onPressed: () {
                        city.text = state.lastCity;
                        search();
                      },
                      label: const Text("Обновить прогноз"),
                    ),
                  currentWeather(weather),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(6, 20, 0, 8),
                    child: Text(
                      'Прогноз по дням',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  for (final day in weather.days) forecast(day),
                  const Center(
                    child: Text(
                      'Данные Open-Meteo',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
