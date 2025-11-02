class City {
  final int id;
  final String name;
  final String countryCode;

  City({
    required this.id,
    required this.name,
    required this.countryCode,
  });

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      id: json['id'] as int,
      name: json['name'] as String,
      countryCode: json['country_code'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'country_code': countryCode,
    };
  }
}