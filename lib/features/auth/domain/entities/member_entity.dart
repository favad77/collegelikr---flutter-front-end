import 'package:equatable/equatable.dart';

class MemberEntity extends Equatable {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String memberId; // e.g. COLKr123456
  final String memberType; // e.g. Consultant, Agent

  const MemberEntity({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.memberId,
    required this.memberType,
  });

  @override
  List<Object?> get props => [id, fullName, email, phone, memberId, memberType];
}
