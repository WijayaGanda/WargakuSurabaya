class SavedAccount {
  final String username;
  final String displayName;
  final String? avatarUrl;
  final DateTime lastLoginTime;
  final bool isRemembered;
  final String? plainPassword; // Plain password untuk remember me

  SavedAccount({
    required this.username,
    required this.displayName,
    this.avatarUrl,
    required this.lastLoginTime,
    this.isRemembered = false,
    this.plainPassword,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'displayName': displayName,
      'avatarUrl': avatarUrl,
      'lastLoginTime': lastLoginTime.millisecondsSinceEpoch,
      'isRemembered': isRemembered,
      'plainPassword': plainPassword,
    };
  }

  factory SavedAccount.fromJson(Map<String, dynamic> json) {
    return SavedAccount(
      username: json['username'] ?? '',
      displayName: json['displayName'] ?? '',
      avatarUrl: json['avatarUrl'],
      lastLoginTime: DateTime.fromMillisecondsSinceEpoch(
        json['lastLoginTime'] ?? 0,
      ),
      isRemembered: json['isRemembered'] ?? false,
      plainPassword: json['plainPassword'],
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SavedAccount && other.username == username;
  }

  @override
  int get hashCode => username.hashCode;
}
