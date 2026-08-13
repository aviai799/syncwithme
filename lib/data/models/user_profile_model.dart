class UserProfileModel {
  final String id;
  final String username;
  final String displayName;
  final String? avatarUrl;
  final String? bio;
  final DateTime createdAt;
  final DateTime lastSeen;
  final bool isOnline;
  final Map<String, dynamic> privacySettings;

  UserProfileModel({
    required this.id,
    required this.username,
    required this.displayName,
    this.avatarUrl,
    this.bio,
    required this.createdAt,
    required this.lastSeen,
    this.isOnline = true,
    this.privacySettings = const {
      'who_can_message': 'everyone',
      'who_can_invite': 'everyone',
      'show_online': true,
      'show_currently_playing': true,
      'read_receipts': true,
      'message_notifications': true,
    },
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'display_name': displayName,
      'avatar_url': avatarUrl,
      'bio': bio,
      'created_at': createdAt.toIso8601String(),
      'last_seen': lastSeen.toIso8601String(),
      'online_status': isOnline,
      'privacy_settings': privacySettings,
    };
  }

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'] as String,
      username: json['username'] as String? ?? 'user',
      displayName: json['display_name'] as String? ?? 'User',
      avatarUrl: json['avatar_url'] as String?,
      bio: json['bio'] as String?,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now(),
      lastSeen: json['last_seen'] != null ? DateTime.parse(json['last_seen']) : DateTime.now(),
      isOnline: json['online_status'] as bool? ?? true,
      privacySettings: json['privacy_settings'] as Map<String, dynamic>? ?? {
        'who_can_message': 'everyone',
        'who_can_invite': 'everyone',
        'show_online': true,
        'show_currently_playing': true,
        'read_receipts': true,
        'message_notifications': true,
      },
    );
  }

  UserProfileModel copyWith({
    String? id,
    String? username,
    String? displayName,
    String? avatarUrl,
    String? bio,
    DateTime? createdAt,
    DateTime? lastSeen,
    bool? isOnline,
    Map<String, dynamic>? privacySettings,
  }) {
    return UserProfileModel(
      id: id ?? this.id,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      createdAt: createdAt ?? this.createdAt,
      lastSeen: lastSeen ?? this.lastSeen,
      isOnline: isOnline ?? this.isOnline,
      privacySettings: privacySettings ?? this.privacySettings,
    );
  }
}
