class ChargeModel {
  String accident;
  String battery;
  String clutch;
  String fuel;
  String key;
  String towing;
  String tyre;
  String other;

  ChargeModel({
    this.accident = '',
    this.battery = '',
    this.clutch = '',
    this.fuel = '',
    this.key = '',
    this.towing = '',
    this.tyre = '',
    this.other = '',
  });

  factory ChargeModel.fromJson(Map<String, dynamic> json) {
    return ChargeModel(
      accident: json['accident'] ?? '',
      battery: json['battery'] ?? '',
      clutch: json['clutch'] ?? '',
      fuel: json['fuel'] ?? '',
      key: json['key'] ?? '',
      towing: json['towing'] ?? '',
      tyre: json['tyre'] ?? '',
      other: json['other'] ?? '',
    );
  }
}
