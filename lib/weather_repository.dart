import 'api.dart';
import 'weather.dart';

class WeatherRepository {
  final WeatherApiClient api;
  WeatherRepository(this.api);

  Future<Weather?> load(String city) async {
    final search = await api.findCity(city);
    final List? places = search['results'];
    if (places == null || places.isEmpty) return null;
    final place = places.first;
    final data = await api.forecast(place['latitude'], place['longitude']);
    final current = data['current'];
    final daily = data['daily'];
    final days = <Forecast>[];

    for (int i = 1; i <= 3; i++) {
      days.add(
        Forecast(
          DateTime.parse(daily['time'][i]),
          daily['temperature_2m_min'][i],
          daily['temperature_2m_max'][i],
          daily['weather_code'][i],
        ),
      );
    }
    String name = place['name'];
    if (place['country'] != null) name += ', ${place["country"]}';
    return Weather(
      name,
      current['temperature_2m'],
      current['relative_humidity_2m'],
      current['wind_speed_10m'],
      current['surface_pressure'],
      current['weather_code'],
      days,
    );
  }
}
