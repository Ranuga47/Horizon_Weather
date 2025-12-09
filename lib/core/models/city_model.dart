class City {
  final int? id;
  final String name;
  final String nickname;

  City({this.id, required this.name, required this.nickname});

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'nickname': nickname};
  }

  factory City.fromMap(Map<String, dynamic> map) {
    return City(id: map['id'], name: map['name'], nickname: map['nickname']);
  }
}
