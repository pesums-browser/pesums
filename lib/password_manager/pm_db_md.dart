class CredentialEntry {
  final int? id;
  final String email;
  final String password;
  final String domain;

  CredentialEntry({
    this.id,
    required this.email,
    required this.password,
    required this.domain,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'email': email,
        'password': password,
        'domain': domain,
      };

  factory CredentialEntry.fromMap(Map<String, dynamic> map) => CredentialEntry(
        id: map['id'],
        email: map['email'],
        password: map['password'],
        domain: map['domain'] ?? '',
      );
}