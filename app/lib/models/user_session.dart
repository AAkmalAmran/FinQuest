class UserSession {
  const UserSession({
    required this.id,
    required this.displayName,
    required this.email,
    this.lastBackedUpAt,
  });

  final int id;
  final String displayName;
  final String email;
  final DateTime? lastBackedUpAt;

  UserSession copyWith({
    int? id,
    String? displayName,
    String? email,
    DateTime? lastBackedUpAt,
    bool clearLastBackedUpAt = false,
  }) {
    return UserSession(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      lastBackedUpAt: clearLastBackedUpAt
          ? null
          : (lastBackedUpAt ?? this.lastBackedUpAt),
    );
  }

  factory UserSession.fromMap(
    Map<String, dynamic> map, {
    DateTime? lastBackedUpAt,
  }) {
    final Object? rawTimestamp = map['last_backed_up_at'];
    DateTime? parsedTimestamp = lastBackedUpAt;
    if (parsedTimestamp == null && rawTimestamp is String) {
      parsedTimestamp = DateTime.tryParse(rawTimestamp);
    }

    return UserSession(
      id: (map['id'] as num).toInt(),
      displayName: (map['display_name'] ?? '') as String,
      email: (map['email'] ?? '') as String,
      lastBackedUpAt: parsedTimestamp,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'display_name': displayName,
      'email': email,
      'last_backed_up_at': lastBackedUpAt?.toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is UserSession &&
        other.id == id &&
        other.displayName == displayName &&
        other.email == email &&
        other.lastBackedUpAt == lastBackedUpAt;
  }

  @override
  int get hashCode => Object.hash(id, displayName, email, lastBackedUpAt);

  @override
  String toString() {
    return 'UserSession(id: $id, displayName: $displayName, email: $email, lastBackedUpAt: $lastBackedUpAt)';
  }
}
