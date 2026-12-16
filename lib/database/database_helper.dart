import 'package:sqflite_common/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance =
      DatabaseHelper._internal(); //_はJavaのprivateに近い

  DatabaseHelper._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();

    return _database!;
  } //データの取得

  Future<Database> _initDatabase() async {
    return await openDatabase('qr_maler.db', version: 1, onCreate: _onCreate);
  } //DBの初期化

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
    CREATE TABLE qr_histories (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      input_type TEXT NOT NULL,
      content TEXT NOT NULL,
      qr_color INTEGER NOT NULL,
      background_color INTEGER NOT NULL,
      logo_image BLOB,
      frame_style TEXT NOT NULL,
      frame_color INTEGER NOT NULL,
      label_text TEXT NOT NULL,
      text_position TEXT NOT NULL,
      text_size REAL NOT NULL,
      font_style TEXT NOT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
    )
    ''');
  }
}
