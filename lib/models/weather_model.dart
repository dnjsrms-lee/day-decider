class WeatherData {
  final double temperature;
  final double feelsLike;
  final double windSpeed;
  final String description; // 날씨 설명
  final int weekendScore;
  final int humidity; // 습도

  WeatherData({
    required this.temperature,
    required this.feelsLike,
    required this.windSpeed,
    required this.description,
    required this.weekendScore,
    required this.humidity,
  });

  // OpenWeatherMap API의 응답 형식을 파싱하도록 수정합니다.
  factory WeatherData.fromJson(Map<String, dynamic> json) {
    // API 응답 구조에 따라 데이터에 접근합니다.
    final mainData = json['main'];
    final windData = json['wind'];
    final weatherDescription = json['weather'][0]['description'];

    return WeatherData(
      temperature: (mainData['temp'] as num).toDouble(),
      feelsLike: (mainData['feels_like'] as num).toDouble(),
      windSpeed: (windData['speed'] as num).toDouble(),
      description: weatherDescription as String,
      humidity: mainData['humidity'] as int,
      // 가상 옷차림 점수 (임시값)
      weekendScore: 88,
    );
  }
}
