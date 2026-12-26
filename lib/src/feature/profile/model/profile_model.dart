/// Preferences are separate from the sign-in identity supplied by Route.
class Profile {
  const Profile({
    this.avatar = -1,
    this.alias = '',
    this.city = '',
    this.mobile = '',
    this.mobileCleared = false,
  });
  // A deliberate removal must survive an API response containing an old number.
  final bool mobileCleared;
  final int avatar;
  final String alias, city, mobile;
  factory Profile.fromMap(Object? raw) {
    if (raw is! Map) return const Profile();
    final id = raw['avatar'];
    String read(String key) => raw[key] is String ? raw[key] : '';
    return Profile(
      avatar: id is int && id >= 0 && id < 4 ? id : -1,
      alias: read('alias'),
      city: read('city'),
      mobile: read('mobile'),
      mobileCleared: raw['mobileCleared'] == true,
    );
  }
  Map<String, dynamic> toJson() => {
    'avatar': avatar,
    'alias': alias,
    'city': city,
    'mobile': mobile,
    if (mobileCleared) 'mobileCleared': true,
  };
}
