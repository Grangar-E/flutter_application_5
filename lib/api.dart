import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
}

class WeatherApiClient {
  Future<Map<String, dynamic>> getJson(Uri url) async {
    final http.Response response;
    try {
      response = await http.get(url).timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw ApiException('Сервер долго не отвечает');
    } on http.ClientException {
      throw ApiException('Не удалось подключиться. Проверьте интернет');
    }
    if (response.statusCode != 200) {
      throw ApiException('Ошибка сервера: HTTP ${response.statusCode}');
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  Future<Map<String, dynamic>> findCity(String city) {
    return getJson(
      Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
        'name': city,
        'count': '1',
        'language': 'ru',
      }),
    );
  }

  Future<Map<String, dynamic>> forecast(num lat, num lon) {
    return getJson(
      Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': lat.toString(),
        'longitude': lon.toString(),
        'current': 'temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m,surface_pressure',
        'daily': 'temperature_2m_max,temperature_2m_min,weather_code',
        'wind_speed_unit': 'ms',
        'timezone': 'auto',
        'forecast_days': '4',
      }),
    );
  }
}
