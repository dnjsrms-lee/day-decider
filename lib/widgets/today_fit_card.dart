import 'package:flutter/material.dart';
import 'package:day_decider/models/weather_model.dart';
import 'package:day_decider/widgets/weather_metric.dart';

class TodayFitCard extends StatelessWidget {
  final WeatherData weatherData;
  final VoidCallback onRefresh;
  final String lastUpdated;

  const TodayFitCard({
    required this.weatherData,
    required this.onRefresh,
    required this.lastUpdated,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: const Color(0xFFE3F2FD),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '오늘의 옷차림 점수',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF42A5F5),
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          weatherData.weekendScore.toString(),
                          style: const TextStyle(
                            fontSize: 60,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF1565C0),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text('😀', style: TextStyle(fontSize: 48)),
                      ],
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: onRefresh,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  weatherData.description,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF424242),
                  ),
                ),
                Text(
                  lastUpdated,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                WeatherMetric(
                  label: '현재 온도',
                  value: '${weatherData.temperature}°C',
                ),
                WeatherMetric(
                  label: '체감 온도',
                  value: '${weatherData.feelsLike}°C',
                ),
                WeatherMetric(
                  label: '바람',
                  value: '${weatherData.windSpeed} m/s',
                ),
                WeatherMetric(label: '습도', value: '${weatherData.humidity}%'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
