import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class WeekendScreen extends StatefulWidget {
  const WeekendScreen({super.key});

  @override
  State<WeekendScreen> createState() => _WeekendScreenState();
}

class _WeekendScreenState extends State<WeekendScreen> {
  WeekendForecast? _weekendForecast;
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchWeekendForecast();
  }

  Future<void> _fetchWeekendForecast() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    const lat = '37.5665';
    const lon = '126.9780';
    const apiKey = 'd3e10a9d3039fe07c0122871799a9268';

    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/forecast?lat=$lat&lon=$lon&appid=$apiKey&units=metric&lang=kr',
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        final List<dynamic> forecastList = data['list'];
        final now = DateTime.now();

        // Find the start of Saturday and Sunday forecast data
        final tomorrow = DateTime(now.year, now.month, now.day + 1);
        final dayAfterTomorrow = DateTime(now.year, now.month, now.day + 2);

        DateTime saturday;
        DateTime sunday;

        if (tomorrow.weekday == DateTime.saturday) {
          saturday = tomorrow;
          sunday = dayAfterTomorrow;
        } else if (tomorrow.weekday == DateTime.sunday) {
          saturday = now; // If tomorrow is Sunday, today must be Saturday
          sunday = tomorrow;
        } else {
          int daysUntilSaturday = DateTime.saturday - now.weekday;
          if (daysUntilSaturday <= 0) {
            daysUntilSaturday += 7;
          }
          saturday = now.add(Duration(days: daysUntilSaturday));
          sunday = saturday.add(const Duration(days: 1));
        }

        final saturdayForecast = forecastList.firstWhere(
          (item) =>
              DateTime.fromMillisecondsSinceEpoch(item['dt'] * 1000).day ==
              saturday.day,
          orElse: () => null,
        );
        final sundayForecast = forecastList.firstWhere(
          (item) =>
              DateTime.fromMillisecondsSinceEpoch(item['dt'] * 1000).day ==
              sunday.day,
          orElse: () => null,
        );

        if (saturdayForecast != null && sundayForecast != null) {
          setState(() {
            _weekendForecast = WeekendForecast.fromJson({
              'saturday': saturdayForecast,
              'sunday': sundayForecast,
            });
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = '주말 예보 데이터를 찾을 수 없습니다.';
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _errorMessage = '날씨 정보를 가져오는 데 실패했습니다.';
          _isLoading = false;
        });
      }
    } catch (e) {
      print(e);
      setState(() {
        _errorMessage = '네트워크 오류가 발생했습니다.';
        _isLoading = false;
      });
    }
  }

  String getClothingAdvice(double temperature) {
    if (temperature > 25) {
      return '반팔, 반바지 등 시원한 옷을 추천해요.';
    } else if (temperature > 20) {
      return '가벼운 셔츠나 얇은 가디건이 적당해요.';
    } else if (temperature > 15) {
      return '긴팔 셔츠, 가벼운 재킷을 챙기세요.';
    } else if (temperature > 10) {
      return '얇은 코트나 니트를 입는 것이 좋아요.';
    } else if (temperature > 5) {
      return '두꺼운 코트나 패딩이 필요해요.';
    } else {
      return '매우 추운 날씨! 따뜻한 패딩과 목도리를 챙기세요.';
    }
  }

  String getActivityAdvice(String description) {
    if (description.contains('비') || description.contains('소나기')) {
      return '실내 활동(영화, 전시회, 카페)을 추천해요.';
    } else if (description.contains('흐림') || description.contains('구름')) {
      return '가벼운 산책이나 실내 스포츠를 즐겨보세요.';
    } else {
      return '야외 활동(공원 피크닉, 등산)을 계획하기 좋은 날이에요!';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('주말 날씨', style: TextStyle(color: Colors.black)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
          ? Center(child: Text(_errorMessage))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      WeekendWeatherCard(
                        day: '토요일',
                        forecast: _weekendForecast!.saturday,
                      ),
                      const SizedBox(height: 16),
                      WeekendWeatherCard(
                        day: '일요일',
                        forecast: _weekendForecast!.sunday,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        '주말 옷차림 추천',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            getClothingAdvice(
                              _weekendForecast!.averageTemperature,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '주말 활동 추천',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            getActivityAdvice(_weekendForecast!.description),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class WeekendWeatherCard extends StatelessWidget {
  final String day;
  final dynamic forecast;

  const WeekendWeatherCard({
    required this.day,
    required this.forecast,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final temp = forecast['main']['temp'] as double;
    final description = forecast['weather'][0]['description'] as String;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              day,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${temp.round()}°C',
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    color: Colors.blue,
                  ),
                ),
                Text(
                  description,
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class WeekendForecast {
  final dynamic saturday;
  final dynamic sunday;
  final double averageTemperature;
  final String description;

  WeekendForecast({required this.saturday, required this.sunday})
    : averageTemperature =
          (saturday['main']['temp'] + sunday['main']['temp']) / 2,
      description =
          (saturday['weather'][0]['description'] +
                  ' ' +
                  sunday['weather'][0]['description'])
              .contains('비')
          ? '비'
          : saturday['weather'][0]['description'];

  factory WeekendForecast.fromJson(Map<String, dynamic> json) {
    return WeekendForecast(saturday: json['saturday'], sunday: json['sunday']);
  }
}
