import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/song.dart';
import '../models/playlist.dart';

class DatabaseService {
DatabaseService._();

static final DatabaseService instance = DatabaseService._();

static Database? _database;

Future<Database> get database async {
if (_database != null) return _database!;

_database = await _initializeDatabase();
return _database!;

}

Future<Database> _initializeDatabase() async {
final dbPath = await getDatabasesPath();
final path = join(dbPath, 'himmel_music.db');

return openDatabase(
  path,
  version: 1,
  onCreate: (db, version) async {
    await db.execute('''
      CREATE TABLE songs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        artist TEXT NOT NULL,
        album TEXT,
        artwork TEXT,
        filePath TEXT,
        streamUrl TEXT,
        duration INTEGER DEFAULT 0,
        source TEXT DEFAULT 'local',
        isFavorite INTEGER DEFAULT 0,
        dateAdded TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE playlists (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT,
        artwork TEXT,
        songIds TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT,
        isFavorite INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE listening_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        songId INTEGER NOT NULL,
        playedAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE app_preferences (
        key TEXT PRIMARY KEY,
        value TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE downloads (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        artist TEXT,
        filePath TEXT NOT NULL,
        artwork TEXT,
        dateAdded TEXT NOT NULL
      )
    ''');
  },
);

}

// =========================
// SONG MANAGEMENT
// =========================

Future<int> saveSong(Song song) async {
final db = await database;

final map = song.toMap();
map.remove('id');

if (song.id != null) {
  return db.insert(
    'songs',
    {'id': song.id, ...map},
    conflictAlgorithm: ConflictAlgorithm.replace,
  );
}

return db.insert(
  'songs',
  map,
  conflictAlgorithm: ConflictAlgorithm.replace,
);

}

Future<List<Song>> getAllSongs() async {
final db = await database;

final result = await db.query(
  'songs',
  orderBy: 'title COLLATE NOCASE ASC',
);

return result.map((e) => Song.fromMap(e)).toList();

}

Future<Song?> getSong(int id) async {
final db = await database;

final result = await db.query(
  'songs',
  where: 'id = ?',
  whereArgs: [id],
  limit: 1,
);

if (result.isEmpty) return null;

return Song.fromMap(result.first);

}

Future<int> deleteSong(int id) async {
final db = await database;

await db.delete(
  'listening_history',
  where: 'songId = ?',
  whereArgs: [id],
);

return db.delete(
  'songs',
  where: 'id = ?',
  whereArgs: [id],
);

}

Future<int> updateSong(Song song) async {
if (song.id == null) {
throw ArgumentError('Song ID is required.');
}

final db = await database;

return db.update(
  'songs',
  song.toMap()..remove('id'),
  where: 'id = ?',
  whereArgs: [song.id],
);

}

// =========================
// FAVORITES
// =========================

Future<void> toggleFavorite(int songId) async {
final db = await database;

final result = await db.query(
  'songs',
  columns: ['isFavorite'],
  where: 'id = ?',
  whereArgs: [songId],
  limit: 1,
);

if (result.isEmpty) return;

final current = result.first['isFavorite'] as int? ?? 0;

await db.update(
  'songs',
  {'isFavorite': current == 1 ? 0 : 1},
  where: 'id = ?',
  whereArgs: [songId],
);

}

Future<List<Song>> getFavorites() async {
final db = await database;

final result = await db.query(
  'songs',
  where: 'isFavorite = ?',
  whereArgs: [1],
  orderBy: 'title COLLATE NOCASE ASC',
);

return result.map((e) => Song.fromMap(e)).toList();

}

// =========================
// PLAYLIST MANAGEMENT
// =========================

Future<int> createPlaylist(MusicPlaylist playlist) async {
final db = await database;

final map = playlist.toMap();
map.remove('id');

return db.insert('playlists', map);

}

Future<List<MusicPlaylist>> getPlaylists() async {
final db = await database;

final result = await db.query(
  'playlists',
  orderBy: 'createdAt DESC',
);

return result.map((e) => MusicPlaylist.fromMap(e)).toList();

}

Future<int> updatePlaylist(MusicPlaylist playlist) async {
if (playlist.id == null) {
throw ArgumentError('Playlist ID is required.');
}

final db = await database;

return db.update(
  'playlists',
  playlist.toMap()..remove('id'),
  where: 'id = ?',
  whereArgs: [playlist.id],
);

}

Future<int> deletePlaylist(int id) async {
final db = await database;

return db.delete(
  'playlists',
  where: 'id = ?',
  whereArgs: [id],
);

}

Future<void> addSongToPlaylist(
int playlistId,
int songId,
) async {
final db = await database;

final result = await db.query(
  'playlists',
  where: 'id = ?',
  whereArgs: [playlistId],
  limit: 1,
);

if (result.isEmpty) return;

final playlist = MusicPlaylist.fromMap(result.first);

if (playlist.songIds.contains(songId)) return;

final updated = playlist.copyWith(
  songIds: [...playlist.songIds, songId],
  updatedAt: DateTime.now(),
);

await updatePlaylist(updated);

}

Future<void> removeSongFromPlaylist(
int playlistId,
int songId,
) async {
final db = await database;

final result = await db.query(
  'playlists',
  where: 'id = ?',
  whereArgs: [playlistId],
  limit: 1,
);

if (result.isEmpty) return;

final playlist = MusicPlaylist.fromMap(result.first);

final updated = playlist.copyWith(
  songIds: playlist.songIds
      .where((id) => id != songId)
      .toList(),
  updatedAt: DateTime.now(),
);

await updatePlaylist(updated);

}

// =========================
// LISTENING HISTORY
// =========================

Future<void> addToHistory(int songId) async {
final db = await database;

await db.insert(
  'listening_history',
  {
    'songId': songId,
    'playedAt': DateTime.now().toIso8601String(),
  },
);

}

Future<List<Song>> getRecentlyPlayed({
int limit = 30,
}) async {
final db = await database;

final result = await db.rawQuery('''
  SELECT songs.*
  FROM listening_history
  INNER JOIN songs
  ON listening_history.songId = songs.id
  GROUP BY songs.id
  ORDER BY MAX(listening_history.playedAt) DESC
  LIMIT ?
''', [limit]);

return result.map((e) => Song.fromMap(e)).toList();

}

Future<void> clearHistory() async {
final db = await database;

await db.delete('listening_history');

}

// =========================
// APP PREFERENCES
// =========================

Future<void> savePreference(
String key,
String value,
) async {
final db = await database;

await db.insert(
  'app_preferences',
  {
    'key': key,
    'value': value,
  },
  conflictAlgorithm: ConflictAlgorithm.replace,
);

}

Future<String?> getPreference(String key) async {
final db = await database;

final result = await db.query(
  'app_preferences',
  where: 'key = ?',
  whereArgs: [key],
  limit: 1,
);

if (result.isEmpty) return null;

return result.first['value'] as String?;

}

// =========================
// DOWNLOAD MANAGEMENT
// =========================

Future<int> saveDownload({
required String title,
required String artist,
required String filePath,
String? artwork,
}) async {
final db = await database;

return db.insert('downloads', {
  'title': title,
  'artist': artist,
  'filePath': filePath,
  'artwork': artwork,
  'dateAdded': DateTime.now().toIso8601String(),
});

}

Future<List<Map<String, dynamic>>> getDownloads() async {
final db = await database;

return db.query(
  'downloads',
  orderBy: 'dateAdded DESC',
);

}

Future<int> deleteDownload(int id) async {
final db = await database;

return db.delete(
  'downloads',
  where: 'id = ?',
  whereArgs: [id],
);

}

// =========================
// DATABASE MAINTENANCE
// =========================

Future<void> close() async {
final db = _database;

if (db != null) {
  await db.close();
  _database = null;
}

}
}
