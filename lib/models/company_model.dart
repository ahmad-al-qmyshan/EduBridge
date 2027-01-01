class CompanyModel {
  final String id;
  final String registrationNumber;
  final String name;
  final String city;
  final String email;
  final String sector;
  final String googleMapsUrl;
  final String description;
  final double rating;
  final int reviewsCount;
  final String logoUrl;
  final String websiteUrl;
  final bool isVerified;

  CompanyModel({
    required this.id,
    required this.registrationNumber,
    required this.name,
    required this.city,
    required this.email,
    required this.sector,
    required this.googleMapsUrl,
    this.description = '',
    this.rating = 0.0,
    this.reviewsCount = 0,
    this.logoUrl = '',
    this.websiteUrl = '',
    this.isVerified = false,
  });

  factory CompanyModel.fromMap(Map<String, dynamic> map, String documentId) {
    return CompanyModel(
      id: documentId,
      registrationNumber: map['registrationNumber'] ?? '',
      name: map['name'] ?? map['companyName'] ?? '',
      city: map['city'] ?? '',
      email: map['email'] ?? '',
      sector: map['sector'] ?? '',
      googleMapsUrl: map['googleMapsUrl'] ?? '',
      description: map['description'] ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: (map['reviewsCount'] as num?)?.toInt() ?? 0,
      logoUrl: map['logoUrl'] ?? '',
      websiteUrl: map['websiteUrl'] ?? '',
      isVerified: map['isVerified'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'registrationNumber': registrationNumber,
      'name': name,
      'city': city,
      'email': email,
      'sector': sector,
      'googleMapsUrl': googleMapsUrl,
    };
  }
}