import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:horizon_weather1/core/models/city_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('weather_horizon.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';

    await db.execute('''
    CREATE TABLE cities ( 
      id $idType, 
      name $textType,
      nickname $textType
    )
    ''');

    await db.insert('cities', {'name': 'London', 'nickname': 'The Big Smoke'});
    await db.insert('cities', {'name': 'New York', 'nickname': 'Big Apple'});
    await db.insert('cities', {'name': 'Tokyo', 'nickname': 'Cyberpunk City'});
  }

  // CRUD Operations

  Future<int> insertCity(City city) async {
    final db = await instance.database;
    return await db.insert('cities', city.toMap());
  }

  Future<List<City>> getCities() async {
    final db = await instance.database;
    final result = await db.query('cities');

    return result.map((json) => City.fromMap(json)).toList();
  }

  Future<int> updateCityNickname(int id, String newNickname) async {
    final db = await instance.database;
    return await db.update(
      'cities',
      {'nickname': newNickname},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteCity(int id) async {
    final db = await instance.database;
    return await db.delete('cities', where: 'id = ?', whereArgs: [id]);
  }
}
