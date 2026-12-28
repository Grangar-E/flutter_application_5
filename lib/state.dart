import 'storage.dart';
import 'api.dart';
import 'weather.dart';
import 'weather_repository.dart';

class WeatherState {
  final WeatherRepository repository;

  String lastCity = '';
  DateTime? updated;
  bool cached = false;

  WeatherState(this.repository) {
    try {
      final data = Storage.read();
      if (data == null) return;
      weather = Weather.fromJson(data['weather']);
      lastCity = data['query'];
      updated = DateTime.parse(data['updated']).toLocal();
      cached = true;
    } catch (e) {
      Storage.error = 'Не удалось прочитать сохранённый прогноз';
    }
  }

  final favorites = Storage.readFavorites();

  void toggleFavorite(String name) {
    if (favorites.containsKey(name)) {
      favorites.remove(name);
    } else {
      favorites[name] = lastCity;
    }
    Storage.saveFavorites(favorites);
  }

  Weather? weather;
  bool loading = false;
  String? error;
  String message = 'Введите название города';

  Future<void> search(String city) async {
    final previous = weather;
    weather = null;
    error = null;
    city = city.trim();
    if (city.isEmpty) {
      message = 'Введите название города';
      return;
    }
    loading = true;
    try {
      weather = await repository.load(city);
      if (weather == null) {
        message = 'Город не найден';
      } else {
        updated = DateTime.now();
        cached = false;
        lastCity = city;
        await Storage.write({
          'query': city,
          'updated': updated!.toUtc().toIso8601String(),
          'weather': weather!.toJson(),
        });
      }
    } on ApiException catch (e) {
      error = e.message;
    } catch (e) {
      error = 'Не удалось получить данные о погоде';
    } finally {
      if (error != null && previous != null) {
        weather = previous;
        cached = true;
      }
      loading = false;
    }
  }
}
