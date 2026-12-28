class Weather {
  final String city;
  final num temperature, humidity, wind;
  final num? pressure;
  final int code;
  final List<Forecast> days;

  Weather(
    this.city,
    this.temperature,
    this.humidity,
    this.wind,
    this.pressure,
    this.code,
    this.days,
  );
  Map<String, dynamic> toJson() {
    return {
      'city': city,
      'temperature': temperature,
      'humidity': humidity,
      'wind': wind,
      'pressure': pressure,
      'code': code,
      'days': [
        for (final day in days)
          {
            'date': day.date.toIso8601String(),
            'min': day.min,
            'max': day.max,
            'code': day.code,
          },
      ],
    };
  }

  factory Weather.fromJson(Map<String, dynamic> data) {
    final days = <Forecast>[];
    for (final row in data['days']) {
      days.add(
        Forecast(
          DateTime.parse(row['date']),
          row['min'],
          row['max'],
          row['code'],
        ),
      );
    }
    return Weather(
      data['city'],
      data['temperature'],
      data['humidity'],
      data['wind'],
      data['pressure'],
      data['code'],
      days,
    );
  }
}

class Forecast {
  final DateTime date;
  final num min, max;
  final int code;

  Forecast(this.date, this.min, this.max, this.code);
}

String description(int code) {
  if (code == 0) return 'Ясно';
  if (code == 1) return 'Малооблачно';
  if (code == 2) return 'Переменная облачность';
  if (code == 3) return 'Пасмурно';
  if (code == 45 || code == 48) return 'Туман';
  if (code >= 51 && code <= 57) return 'Морось';
  if (code >= 61 && code <= 67) return 'Дождь';
  if (code >= 71 && code <= 77) return 'Снег';
  if (code >= 80 && code <= 82) return 'Ливень';
  if (code == 85 || code == 86) return 'Снегопад';
  if (code >= 95) return 'Гроза';
  return 'Нет описания';
}
