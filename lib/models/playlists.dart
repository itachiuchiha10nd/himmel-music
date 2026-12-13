class MusicPlaylist {
final int? id;
final String name;
final String description;
final String? artwork;
final List<int> songIds;
final DateTime createdAt;
final DateTime? updatedAt;
final bool isFavorite;

const MusicPlaylist({
this.id,
required this.name,
this.description = '',
this.artwork,
this.songIds = const [],
required this.createdAt,
this.updatedAt,
this.isFavorite = false,
});

int get songCount => songIds.length;

MusicPlaylist copyWith({
int? id,
String? name,
String? description,
String? artwork,
List<int>? songIds,
DateTime? createdAt,
DateTime? updatedAt,
bool? isFavorite,
}) {
return MusicPlaylist(
id: id ?? this.id,
name: name ?? this.name,
description: description ?? this.description,
artwork: artwork ?? this.artwork,
songIds: songIds ?? this.songIds,
createdAt: createdAt ?? this.createdAt,
updatedAt: updatedAt ?? this.updatedAt,
isFavorite: isFavorite ?? this.isFavorite,
);
}

Map<String, dynamic> toMap() {
return {
'id': id,
'name': name,
'description': description,
'artwork': artwork,
'songIds': songIds.join(','),
'createdAt': createdAt.toIso8601String(),
'updatedAt': updatedAt?.toIso8601String(),
'isFavorite': isFavorite ? 1 : 0,
};
}

factory MusicPlaylist.fromMap(Map<String, dynamic> map) {
final ids = (map['songIds'] as String? ?? '')
.split(',')
.where((value) => value.isNotEmpty)
.map((value) => int.tryParse(value))
.whereType<int>()
.toList();

return MusicPlaylist(
  id: map['id'] as int?,
  name: map['name'] as String? ?? 'Untitled Playlist',
  description: map['description'] as String? ?? '',
  artwork: map['artwork'] as String?,
  songIds: ids,
  createdAt: DateTime.tryParse(
        map['createdAt'] as String? ?? '',
      ) ??
      DateTime.now(),
  updatedAt: DateTime.tryParse(
    map['updatedAt'] as String? ?? '',
  ),
  isFavorite: (map['isFavorite'] as int? ?? 0) == 1,
);

}
}
