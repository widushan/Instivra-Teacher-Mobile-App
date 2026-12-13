class InstituteSummary {
  final int id;
  final String name;
  final String? slug;
  final String? category;
  final String? district;
  final String? logoUrl;
  final String? status;

  const InstituteSummary({
    required this.id,
    required this.name,
    this.slug,
    this.category,
    this.district,
    this.logoUrl,
    this.status,
  });

  factory InstituteSummary.fromJson(Map<String, dynamic> json) {
    return InstituteSummary(
      id: (json['id'] as num).toInt(),
      name: (json['name'] ?? '').toString(),
      slug: json['slug']?.toString(),
      category: json['category']?.toString(),
      district: json['district']?.toString(),
      logoUrl: json['logo_url']?.toString(),
      status: json['status']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'slug': slug,
        'category': category,
        'district': district,
        'logo_url': logoUrl,
        'status': status,
      };
}

class TeacherUser {
  final int id;
  final String name;
  final String? title;
  final String email;
  final String role;
  final String? nicNo;
  final String? contactNo;
  final bool isActive;
  final int? instituteId;
  final String? lastLoginAt;
  final InstituteSummary? institute;

  const TeacherUser({
    required this.id,
    required this.name,
    this.title,
    required this.email,
    required this.role,
    this.nicNo,
    this.contactNo,
    required this.isActive,
    this.instituteId,
    this.lastLoginAt,
    this.institute,
  });

  String get displayName {
    if (title != null && title!.trim().isNotEmpty) {
      return '${title!.trim()}. $name';
    }
    return name;
  }

  factory TeacherUser.fromJson(Map<String, dynamic> json) {
    return TeacherUser(
      id: (json['id'] as num).toInt(),
      name: (json['name'] ?? '').toString(),
      title: json['title']?.toString(),
      email: (json['email'] ?? '').toString(),
      role: (json['role'] ?? '').toString(),
      nicNo: json['nic_no']?.toString(),
      contactNo: json['contact_no']?.toString(),
      isActive: json['is_active'] == true || json['is_active'] == 1,
      instituteId: json['institute_id'] != null
          ? (json['institute_id'] as num).toInt()
          : null,
      lastLoginAt: json['last_login_at']?.toString(),
      institute: json['institute'] is Map<String, dynamic>
          ? InstituteSummary.fromJson(json['institute'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'title': title,
        'email': email,
        'role': role,
        'nic_no': nicNo,
        'contact_no': contactNo,
        'is_active': isActive,
        'institute_id': instituteId,
        'last_login_at': lastLoginAt,
        'institute': institute?.toJson(),
      };
}
