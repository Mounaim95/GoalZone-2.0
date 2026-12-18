class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? photoUrl;
  final List<String> favoriteTeams;
  final List<String> favoriteLeagues;
  final List<String> favoriteMatches;
  final Map<String, bool> notificationSettings;
  final DateTime createdAt;
  final DateTime? lastLogin;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl,
    this.favoriteTeams = const [],
    this.favoriteLeagues = const [],
    this.favoriteMatches = const [],
    this.notificationSettings = const {
      'matchStart': true,
      'goals': true,
      'finalResult': true,
      'news': false,
    },
    required this.createdAt,
    this.lastLogin,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      photoUrl: map['photoUrl'],
      favoriteTeams: List<String>.from(map['favoriteTeams'] ?? []),
      favoriteLeagues: List<String>.from(map['favoriteLeagues'] ?? []),
      favoriteMatches: List<String>.from(map['favoriteMatches'] ?? []),
      notificationSettings: Map<String, bool>.from(
        map['notificationSettings'] ??
            {
              'matchStart': true,
              'goals': true,
              'finalResult': true,
              'news': false,
            },
      ),
      createdAt: (map['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
      lastLogin: (map['lastLogin'] as dynamic)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'favoriteTeams': favoriteTeams,
      'favoriteLeagues': favoriteLeagues,
      'favoriteMatches': favoriteMatches,
      'notificationSettings': notificationSettings,
      'createdAt': createdAt,
      'lastLogin': lastLogin,
    };
  }

  UserModel copyWith({
    String? name,
    String? photoUrl,
    List<String>? favoriteTeams,
    List<String>? favoriteLeagues,
    List<String>? favoriteMatches,
    Map<String, bool>? notificationSettings,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email,
      photoUrl: photoUrl ?? this.photoUrl,
      favoriteTeams: favoriteTeams ?? this.favoriteTeams,
      favoriteLeagues: favoriteLeagues ?? this.favoriteLeagues,
      favoriteMatches: favoriteMatches ?? this.favoriteMatches,
      notificationSettings: notificationSettings ?? this.notificationSettings,
      createdAt: createdAt,
      lastLogin: lastLogin,
    );
  }
}
