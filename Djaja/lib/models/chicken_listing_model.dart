class ChickenListingModel {
  final String id;
  final String name;
  final String ville;
  final int stock;
  final double price;
  final String phoneNumber;

  ChickenListingModel({
    required this.id,
    required this.name,
    required this.ville,
    required this.stock,
    required this.price,
    required this.phoneNumber,
  });

  factory ChickenListingModel.fromMap(Map<String, dynamic> map, String id) {
    return ChickenListingModel(
      id: id,
      name: map['name'] ?? '',
      ville: map['ville'] ?? '',
      stock: map['stock'] ?? 0,
      price: map['price'] ?? 0.0,
      phoneNumber: map['phoneNumber'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'ville': ville,
      'stock': stock,
      'price': price,
      'phoneNumber': phoneNumber,
    };
  }
}
