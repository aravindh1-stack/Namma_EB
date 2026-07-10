class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final bool isPro;
  final String language;
  final bool reminderEnabled;
  final int reminderDay;
  final List<ConnectionModel> connections;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    this.isPro = false,
    this.language = 'English',
    this.reminderEnabled = true,
    this.reminderDay = 3,
    required this.connections,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    var connectionsList = json['connections'] as List? ?? [];
    List<ConnectionModel> connections =
        connectionsList.map((i) => ConnectionModel.fromJson(i)).toList();
    return UserModel(
      uid: json['uid'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      isPro: json['isPro'] ?? false,
      language: json['language'] ?? 'English',
      reminderEnabled: json['reminderEnabled'] ?? true,
      reminderDay: json['reminderDay'] ?? 3,
      connections: connections,
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'name': name,
        'email': email,
        'phone': phone,
        'isPro': isPro,
        'language': language,
        'reminderEnabled': reminderEnabled,
        'reminderDay': reminderDay,
        'connections': connections.map((e) => e.toJson()).toList(),
      };

  UserModel copyWith({
    String? name,
    String? email,
    String? phone,
    bool? isPro,
    String? language,
    bool? reminderEnabled,
    int? reminderDay,
    List<ConnectionModel>? connections,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      isPro: isPro ?? this.isPro,
      language: language ?? this.language,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderDay: reminderDay ?? this.reminderDay,
      connections: connections ?? this.connections,
    );
  }
}

class ConnectionModel {
  final String id;
  final String name; // e.g. 'Home(Main)', 'Shop', etc.
  final String serviceNumber; // e.g. '+91 - XXXX- 375'

  ConnectionModel({
    required this.id,
    required this.name,
    required this.serviceNumber,
  });

  factory ConnectionModel.fromJson(Map<String, dynamic> json) {
    return ConnectionModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      serviceNumber: json['serviceNumber'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'serviceNumber': serviceNumber,
      };
}
