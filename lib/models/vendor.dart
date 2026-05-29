class Vendor {
  final String tiffinServiceName;
  final String ownerName;
  final bool isAcceptingOrders;

  Vendor({
    required this.tiffinServiceName,
    required this.ownerName,
    required this.isAcceptingOrders,
  });

  factory Vendor.fromJson(Map<String, dynamic> json) {
    return Vendor(
      tiffinServiceName: json['tiffinServiceName'] ?? '',
      ownerName: json['ownerName'] ?? '',
      isAcceptingOrders: json['isAcceptingOrders'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tiffinServiceName': tiffinServiceName,
      'ownerName': ownerName,
      'isAcceptingOrders': isAcceptingOrders,
    };
  }
}