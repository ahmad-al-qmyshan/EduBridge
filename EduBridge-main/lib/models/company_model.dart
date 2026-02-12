class CompanyModel {
  final String id;
  final String registrationNumber; // رقم السجل التجاري
  final String name;               // اسم الشركة
  final String city;               // المقر (المدينة)
  final String email;              // البريد الإلكتروني للشركة
  final String sector;             // مجال الشركة (تقني، مالي، إلخ)
  final String googleMapsUrl;      // موقع الشركة على خرائط جوجل
  final String description;       // وصف الشركة
  final double rating;             // متوسط تقييمات الطلاب
  final int reviewsCount;          // عدد الطلاب الذين قيموا الشركة
  
  // حقول إضافية لزيادة الاحترافية:
  final String logoUrl;           // رابط شعار الشركة (Firebase Storage)
  final String websiteUrl;        // الموقع الإلكتروني الرسمي
  final bool isVerified;          // هل السجل التجاري موثق؟ (للأمان)

  CompanyModel({
    required this.id,
    required this.registrationNumber,
    required this.name,
    required this.city,
    required this.email,
    required this.sector,
    required this.googleMapsUrl,
    required this.description,
    this.rating = 0.0,
    this.reviewsCount = 0,
    required this.logoUrl,
    required this.websiteUrl,
    this.isVerified = false,
  });

  // تحويل البيانات من Firestore (Map) إلى كائن (Model)
  factory CompanyModel.fromMap(Map<String, dynamic> data, String documentId) {
    return CompanyModel(
      id: documentId,
      registrationNumber: data['registrationNumber'] ?? '',
      name: data['name'] ?? '',
      city: data['city'] ?? '',
      email: data['email'] ?? '',
      sector: data['sector'] ?? '',
      googleMapsUrl: data['googleMapsUrl'] ?? '',
      description: data['description'] ?? '',
      rating: (data['rating'] ?? 0.0).toDouble(),
      reviewsCount: data['reviewsCount'] ?? 0,
      logoUrl: data['logoUrl'] ?? '',
      websiteUrl: data['websiteUrl'] ?? '',
      isVerified: data['isVerified'] ?? false,
    );
  }

  // تحويل الكائن إلى Map لحفظه في Firestore
  Map<String, dynamic> toMap() {
    return {
      'registrationNumber': registrationNumber,
      'name': name,
      'city': city,
      'email': email,
      'sector': sector,
      'googleMapsUrl': googleMapsUrl,
      'description': description,
      'rating': rating,
      'reviewsCount': reviewsCount,
      'logoUrl': logoUrl,
      'websiteUrl': websiteUrl,
      'isVerified': isVerified,
    };
  }
}