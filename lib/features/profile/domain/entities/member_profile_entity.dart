import 'package:equatable/equatable.dart';

class MemberProfileEntity extends Equatable {
  const MemberProfileEntity({
    required this.memberId,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.isPhoneVerified,
    required this.isEmailVerified,
    this.whatsappNumber,
    this.companyName,
    this.profileImageUrl,
  });

  final String memberId; // e.g. COLKr776655
  final String fullName;
  final String? phone;
  final String? email;
  final bool isPhoneVerified;
  final bool isEmailVerified;
  final String? whatsappNumber;
  final String? companyName;
  final String? profileImageUrl;

  MemberProfileEntity copyWith({
    String? fullName,
    String? whatsappNumber,
    String? companyName,
    String? profileImageUrl,
  }) {
    return MemberProfileEntity(
      memberId: memberId,
      fullName: fullName ?? this.fullName,
      phone: phone,
      email: email,
      isPhoneVerified: isPhoneVerified,
      isEmailVerified: isEmailVerified,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      companyName: companyName ?? this.companyName,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
    );
  }

  @override
  List<Object?> get props => [
        memberId,
        fullName,
        phone,
        email,
        isPhoneVerified,
        isEmailVerified,
        whatsappNumber,
        companyName,
        profileImageUrl,
      ];
}
