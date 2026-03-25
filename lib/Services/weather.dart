import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';

class WeatherModel {
  final double tempC;
  final double humidity;
  final double rainProbability;
  final String condition;
  final List<double> forecastRain;
  final List<ForecastDay> forecastDays;

  WeatherModel({
    required this.tempC,
    required this.humidity,
    required this.rainProbability,
    required this.condition,
    required this.forecastRain,
    required this.forecastDays,
  });
}

class ForecastDay {
  final DateTime date;
  final double minTemp;
  final double maxTemp;
  final String condition;

  ForecastDay({
    required this.date,
    required this.minTemp,
    required this.maxTemp,
    required this.condition,
  });
}

class WeatherForecastCard extends StatefulWidget {
  final double lat;
  final double lon;

  const WeatherForecastCard({super.key, required this.lat, required this.lon});

  @override
  State<WeatherForecastCard> createState() => _WeatherForecastCardState();
}

class _WeatherForecastCardState extends State<WeatherForecastCard> {
  Map<String, dynamic>? currentData;
  List<dynamic> dailyForecast = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchWeather();
  }

  Future<void> fetchWeather() async {
    const apiKey = "68043e0c62fc4e06ae12ec043fbbd0ce";
    final url =
        "https://api.openweathermap.org/data/2.5/forecast?lat=${widget.lat}&lon=${widget.lon}&appid=$apiKey&units=metric";

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          currentData = data['list'][0];
          dailyForecast = [];
          for (int i = 0; i < data['list'].length; i += 8) {
            dailyForecast.add(data['list'][i]);
          }
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    if (isLoading) {
      return Center(child: CircularProgressIndicator(color: Colors.green));
    }

    if (currentData == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Text("Weather data unavailable"),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          children: [
            Icon(Icons.calendar_month, color: colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              "Weather Forecast",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Main Weather Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E3A5F) : const Color(0xFF98C3EF),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              // Current Weather
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        getWeatherIcon(currentData!['weather'][0]['main']),
                        size: 52,
                        color: getWeatherColor(
                          currentData!['weather'][0]['main'],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Today",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          Text(
                            "${currentData!['main']['temp'].toInt()}°C",
                            style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          Text(
                            currentData!['weather'][0]['main'],
                            style: TextStyle(
                              color: isDark
                                  ? Colors.white70
                                  : const Color(0xFFF4F4F4),
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        DateFormat('MMMM dd, yyyy').format(DateTime.now()),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: isDark ? Colors.white70 : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "High: ${currentData!['main']['temp_max'].toInt()}°C / Low: ${currentData!['main']['temp_min'].toInt()}°C",
                        style: TextStyle(
                          color: isDark
                              ? Colors.white60
                              : const Color(0xFFF0F1F1),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // 5-Day Forecast
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: dailyForecast.map((day) {
                  DateTime date = DateTime.fromMillisecondsSinceEpoch(
                    day['dt'] * 1000,
                  );
                  return Column(
                    children: [
                      Text(
                        DateFormat('E').format(date),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Icon(
                        getWeatherIcon(day['weather'][0]['main']),
                        color: getWeatherColor(day['weather'][0]['main']),
                        size: 26,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            "${day['main']['temp_max'].toInt()}°",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          Text(
                            " ${day['main']['temp_min'].toInt()}°",
                            style: TextStyle(
                              color: isDark
                                  ? Colors.white60
                                  : const Color(0xFFF5F8F8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Weather Icon & Color Helpers (unchanged logic, just kept clean)
IconData getWeatherIcon(String condition) {
  switch (condition.toLowerCase()) {
    case "clear":
      return Icons.wb_sunny;
    case "clouds":
      return Icons.cloud;
    case "rain":
    case "drizzle":
      return Icons.grain;
    case "thunderstorm":
      return Icons.flash_on;
    case "snow":
      return Icons.ac_unit;
    case "mist":
    case "fog":
    case "haze":
      return Icons.blur_on;
    default:
      return Icons.wb_cloudy;
  }
}

Color getWeatherColor(String condition) {
  switch (condition.toLowerCase()) {
    case "clear":
      return Colors.orange;
    case "clouds":
      return Colors.grey;
    case "rain":
    case "drizzle":
      return Colors.blue;
    case "thunderstorm":
      return Colors.deepPurple;
    case "snow":
      return Colors.lightBlue;
    default:
      return Colors.green;
  }
}

// WeatherService remains unchanged (it's just data fetching)
class WeatherService {
  static Future<WeatherModel> getWeather(double lat, double lon) async {
    const apiKey = "68043e0c62fc4e06ae12ec043fbbd0ce";

    final url =
        "https://api.openweathermap.org/data/2.5/forecast?lat=$lat&lon=$lon&appid=$apiKey&units=metric";

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final current = data['list'][0];

        List<double> forecastRain = [];
        List<ForecastDay> forecastDays = [];

        for (int i = 0; i < 40; i += 8) {
          final item = data['list'][i];

          forecastRain.add((item['pop'] ?? 0).toDouble());

          forecastDays.add(
            ForecastDay(
              date: DateTime.fromMillisecondsSinceEpoch(item['dt'] * 1000),
              minTemp: item['main']['temp_min'].toDouble(),
              maxTemp: item['main']['temp_max'].toDouble(),
              condition: item['weather'][0]['main'],
            ),
          );
        }

        return WeatherModel(
          tempC: current['main']['temp'].toDouble(),
          humidity: current['main']['humidity'].toDouble(),
          rainProbability: (current['pop'] ?? 0).toDouble(),
          condition: current['weather'][0]['main'],
          forecastRain: forecastRain,
          forecastDays: forecastDays,
        );
      }
    } catch (e) {
      debugPrint("Weather Error: $e");
    }

    // Fallback
    return WeatherModel(
      tempC: 0,
      humidity: 0,
      rainProbability: 0,
      condition: "Unknown",
      forecastRain: [],
      forecastDays: [],
    );
  }
}
