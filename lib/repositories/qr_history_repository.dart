import '../database/database_helper.dart';
import '../models/qr_history.dart';

class QrHistoryRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Future<int> insert(QrHistory history) async {
    final db = await _databaseHelper.database; //Dbへの接続を取得

    final map = history.toMap();
    map.remove('id'); //自動採番の項目除外

    return await db.insert('qr_histories', map);
  } //INSERT

  Future<List<QrHistory>> findAll() async {
    final db = await _databaseHelper.database;

    final maps = await db.query(
      'qr_histories',
      orderBy: 'created_at DESC, id DESC',
    );

    return maps.map((map) => QrHistory.fromMap(map)).toList(); //降順
  } //SELECT 履歴の全件取得

  Future<QrHistory?> findById(int id) async {
    final db = await _databaseHelper.database;

    final maps = await db.query(
      'qr_histories',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isEmpty) {
      return null;
    }

    return QrHistory.fromMap(maps.first);
  } //SELECT IDによる取得

  Future<int> update(QrHistory history) async {
    if (history.id == null) {
      throw ArgumentError('履歴IDが必要です');
    }

    final db = await _databaseHelper.database;

    final map = history.toMap();
    map.remove('id');

    return await db.update(
      'qr_histories',
      map,
      where: 'id = ?',
      whereArgs: [history.id],
    );
  } //UPDATE 履歴の更新

  Future<int> delete(int id) async {
    final db = await _databaseHelper.database;

    return await db.delete('qr_histries', where: 'id = ?', whereArgs: [id]);
  } //DELETE 履歴の削除

  Future<int> deleteAll() async {
    final db = await _databaseHelper.database;

    return await db.delete('qr_histries');
  } //DELETE ALL 履歴の全件削除
} //DatabaseHelperのインスタンスをフィールドとして保持
