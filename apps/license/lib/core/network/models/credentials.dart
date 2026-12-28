class Credentials {
  final String? accessToken;
  final String? refreshToken;

  const Credentials({this.accessToken, this.refreshToken});

  factory Credentials.fromMap(Map<String, dynamic> map) {
    return Credentials(
      accessToken: map['accessToken'] as String?,
      refreshToken: map['refreshToken'] as String?,
    );
  }
}
