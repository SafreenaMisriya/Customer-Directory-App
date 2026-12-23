import 'package:equatable/equatable.dart';

class Customer extends Equatable {
  const Customer({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.imageUrl,
    required this.address,
    required this.companyName,
    required this.jobTitle,
  });

  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String imageUrl;
  final String address;
  final String companyName;
  final String jobTitle;

  String get fullName {
    final name = '$firstName $lastName'.trim();
    return name.isEmpty ? 'Unknown customer' : name;
  }

  String get initials {
    final first = firstName.trim();
    final last = lastName.trim();
    final letters = [
      if (first.isNotEmpty) first[0],
      if (last.isNotEmpty) last[0],
    ].join();
    return letters.isEmpty ? '?' : letters.toUpperCase();
  }

  @override
  List<Object?> get props => [
    id,
    firstName,
    lastName,
    email,
    phone,
    imageUrl,
    address,
    companyName,
    jobTitle,
  ];
}
