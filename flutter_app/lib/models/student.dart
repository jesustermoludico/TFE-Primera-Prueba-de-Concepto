class Student {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? phoneNumber;
  final DateTime? dateOfBirth;
  final String enrollmentNumber;
  final DateTime enrollmentDate;
  final bool isActive;
  final String? address;
  final String? emergencyContact;
  final String? medicalConditions;
  final bool? parentalConsent;
  final String? previousEducation;
  final Map<String, dynamic> customFields;
  final DateTime createdAt;
  final DateTime updatedAt;

  Student({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phoneNumber,
    this.dateOfBirth,
    required this.enrollmentNumber,
    required this.enrollmentDate,
    this.isActive = true,
    this.address,
    this.emergencyContact,
    this.medicalConditions,
    this.parentalConsent,
    this.previousEducation,
    this.customFields = const {},
    required this.createdAt,
    required this.updatedAt,
  });

  String get fullName => '$firstName $lastName';

  Student copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? phoneNumber,
    DateTime? dateOfBirth,
    String? enrollmentNumber,
    DateTime? enrollmentDate,
    bool? isActive,
    String? address,
    String? emergencyContact,
    String? medicalConditions,
    bool? parentalConsent,
    String? previousEducation,
    Map<String, dynamic>? customFields,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Student(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      enrollmentNumber: enrollmentNumber ?? this.enrollmentNumber,
      enrollmentDate: enrollmentDate ?? this.enrollmentDate,
      isActive: isActive ?? this.isActive,
      address: address ?? this.address,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      medicalConditions: medicalConditions ?? this.medicalConditions,
      parentalConsent: parentalConsent ?? this.parentalConsent,
      previousEducation: previousEducation ?? this.previousEducation,
      customFields: customFields ?? this.customFields,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phoneNumber': phoneNumber,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'enrollmentNumber': enrollmentNumber,
      'enrollmentDate': enrollmentDate.toIso8601String(),
      'isActive': isActive,
      'address': address,
      'emergencyContact': emergencyContact,
      'medicalConditions': medicalConditions,
      'parentalConsent': parentalConsent,
      'previousEducation': previousEducation,
      'customFields': customFields,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      email: json['email'],
      phoneNumber: json['phoneNumber'],
      dateOfBirth: json['dateOfBirth'] != null ? DateTime.parse(json['dateOfBirth']) : null,
      enrollmentNumber: json['enrollmentNumber'],
      enrollmentDate: DateTime.parse(json['enrollmentDate']),
      isActive: json['isActive'] ?? true,
      address: json['address'],
      emergencyContact: json['emergencyContact'],
      medicalConditions: json['medicalConditions'],
      parentalConsent: json['parentalConsent'],
      previousEducation: json['previousEducation'],
      customFields: json['customFields'] ?? {},
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}