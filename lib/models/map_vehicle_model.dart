class MapVehicleModel {
  String id;
  String name; // regNo
  String type; // vehicleType
  String model; // vehicleModel
  String modelSP; // vehicleSubModel
  String color;
  String year;
  String vin;

  MapVehicleModel({
    this.id = '',
    this.name = '',
    this.type = '',
    this.model = '',
    this.modelSP = '',
    this.color = '',
    this.year = '',
    this.vin = '',
  });

  factory MapVehicleModel.fromJson(Map<String, dynamic> json) {
    return MapVehicleModel(
      id: json['id']?.toString() ?? '',
      name: json['regNo'] ?? '',
      type: json['vehicleType'] ?? '',
      model: json['vehicleModel'] ?? '',
      modelSP: json['vehicleSubModel'] ?? '',
      color: json['colour'] ?? '',
      year: json['year'] ?? '',
      vin: json['vin'] ?? '',
    );
  }
}
