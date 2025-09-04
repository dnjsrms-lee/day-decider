import 'dart:convert';
import 'package:day_decider/models/weather_model.dart';
import 'package:day_decider/screens/weekend_screen.dart';
import 'package:day_decider/widgets/ad_section.dart';
import 'package:day_decider/widgets/today_fit_card.dart';
import 'package:day_decider/widgets/weekend_score_card.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // 날씨 데이터를 저장할 상태 변수. 초기값은 null.
  WeatherData? _weatherData;
  // 마지막 업데이트 시간을 저장할 상태 변수.
  String _lastUpdated = "";

  @override
  void initState() {
    super.initState();
    _fetchWeatherData();
  }

  void _navigateToWeekendScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const WeekendScreen()),
    );
  }

  // API에서 날씨 데이터를 가져오는 비동기 함수
  Future<void> _fetchWeatherData() async {
    final apiKey = 'd3e10a9d3039fe07c0122871799a9268';
    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/weather?lat=37.5665&lon=126.9780&appid=$apiKey&units=metric&lang=kr',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        setState(() {
          _weatherData = WeatherData.fromJson(data);
          _lastUpdated =
          "${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')} 업데이트";
        });
      } else {
        // 오류가 발생했을 때
        print(
          'Failed to load weather data. Status code: ${response.statusCode}',
        );
        setState(() {
          // 오류 발생 시 초기값으로 설정하거나 오류 메시지 표시
          _weatherData = WeatherData(
            temperature: 0,
            feelsLike: 0,
            windSpeed: 0,
            description: '데이터를 가져오는 데 실패했습니다.',
            humidity: 0,
            weekendScore: 0,
          );
          _lastUpdated = "업데이트 실패";
        });
      }
    } catch (e) {
      // 네트워크 오류 등 예외 처리
      print('An error occurred: $e');
      setState(() {
        _weatherData = WeatherData(
          temperature: 0,
          feelsLike: 0,
          windSpeed: 0,
          description: '네트워크 오류가 발생했습니다.',
          humidity: 0,
          weekendScore: 0,
        );
        _lastUpdated = "업데이트 실패";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('오늘핏'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _weatherData == null
                    ? const Center(
                  child: CircularProgressIndicator(),
                ) // 데이터 로딩 중
                    : TodayFitCard(
                  weatherData: _weatherData!,
                  onRefresh: _fetchWeatherData,
                  lastUpdated: _lastUpdated, // lastUpdated 전달
                ), // 데이터 로딩 완료
                const SizedBox(height: 16),
                WeekendScoreCard(onTap: _navigateToWeekendScreen),
                const SizedBox(height: 16),
                const AdSection(),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.wb_sunny_outlined),
            label: '오늘핏',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.weekend_outlined),
            label: '주말',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.monetization_on_outlined),
            label: '환율',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.more_horiz), label: '더보기'),
        ],
        currentIndex: 0,
        selectedItemColor: Colors.blue[600],
        unselectedItemColor: Colors.grey[400],
      ),
    );
  }
}
