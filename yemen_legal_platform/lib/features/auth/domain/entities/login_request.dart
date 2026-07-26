class LoginRequest {
  final String email;
  final String password;
  final String? firmSlug;

  const LoginRequest({
    required this.email,
    required this.password,
    this.firmSlug,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
      if (firmSlug != null) 'firm_slug': firmSlug,
    };
  }
}
