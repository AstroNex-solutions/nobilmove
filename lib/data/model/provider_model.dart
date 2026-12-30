class ProviderModel {
  final int id;
  final String? imageProfile;
  final String userName;
  final String name;
  final String phoneNumber;
  final String serviceType;
  final String language;
  final String status;
  final double rating;
  final int ratingCount;
  final dynamic documentsPath; // يمكن أن يكون Map أو List حسب ما تُخزّنه في JSON
  final double? currentLat;
  final double? currentLng;

  ProviderModel({
    required this.id,
    this.imageProfile,
    required this.userName,
    required this.name,
    required this.phoneNumber,
    required this.serviceType,
    required this.language,
    required this.status,
    required this.rating,
    required this.ratingCount,
    this.documentsPath,
    this.currentLat,
    this.currentLng,
  });

  factory ProviderModel.fromJson(Map<String, dynamic> json) {
    return ProviderModel(
      id: json['id'],
      imageProfile: json['imageProfile'],
      userName: json['userName'] ?? '',
      name: json['name'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      serviceType: json['serviceType'] ?? '',
      language: json['language'] ?? 'ar',
      status: json['status'] ?? 'Pending',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      ratingCount: json['ratingCount'] ?? 0,
      documentsPath: json['documentsPath'],
      currentLat: (json['currentLat'] as num?)?.toDouble(),
      currentLng: (json['currentLng'] as num?)?.toDouble(),
    );
  }
}