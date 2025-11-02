class ForecastDay {
  final String dayLabel;
  final String icon;
  final double maxTemp;

  ForecastDay({
    required this.dayLabel,
    required this.icon,
    required this.maxTemp,
  });

  factory ForecastDay.fromJson(Map<String, dynamic> json) {
    return ForecastDay(
      dayLabel: json['day'],
      icon: json['icon'],
      maxTemp: (json['temp'] as num).toDouble(),
    );
  }
}
