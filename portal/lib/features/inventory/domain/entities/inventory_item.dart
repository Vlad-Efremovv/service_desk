class InventoryItem {
  final int id;
  final String name;
  final String serialNumber;
  final String location;
  final String responsiblePerson;
  final String userName;
  final String usageStartDate;

  InventoryItem({
    required this.id,
    required this.name,
    required this.serialNumber,
    required this.location,
    required this.responsiblePerson,
    required this.userName,
    required this.usageStartDate,
  });

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id'],
      name: json['name'] ?? '',
      serialNumber: json['serial_number'] ?? '',
      location: json['location'] ?? '',
      responsiblePerson: json['responsible_person'] ?? '',
      userName: json['user_name'] ?? '',
      usageStartDate: json['usage_start_date'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'serial_number': serialNumber,
      'location': location,
      'responsible_person': responsiblePerson,
      'user_name': userName,
      'usage_start_date': usageStartDate,
    };
  }
}