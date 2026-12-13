class Song {
final int? id;
final String title;
final String artist;
final String album;
final String? artwork;
final String? filePath;
final String? streamUrl;
final Duration duration;
final String source;
final bool isFavorite;
final DateTime? dateAdded;

const Song({
this.id,
required this.title,
required this.artist,
this.album = 'Unknown Album',
this.artwork,
this.filePath,
this.streamUrl,
this.duration = Duration.zero,
this.source = 'local',
this.isFavorite = false,
this.dateAdded,
});

bool get isLocal => filePath != null;

bool get isOnline => streamUrl != null;

Song copyWith({
int? id,
String? title,
String? artist,
String? album,
String? artwork,
String? filePath,
String? streamUrl,
Duration? duration,
String? source,
bool? isFavorite,
DateTime? dateAdded,
}) {
return Song(
id: id ?? this.id,
title: title ?? this.title,
artist: artist ?? this.artist,
album: album ?? this.album,
artwork: artwork ?? this.artwork,
filePath: filePath ?? this.filePath,
streamUrl: streamUrl ?? this.streamUrl,
duration: duration ?? this.duration,
source: source ?? this.source,
isFavorite: isFavorite ?? this.isFavorite,
dateAdded: dateAdded ?? this.dateAdded,
);
}

Map<String, dynamic> toMap() {
return {
'id': id,
'title': title,
'artist': artist,
'album': album,
'artwork': artwork,
'filePath': filePath,
'streamUrl': streamUrl,
'duration': duration.inMilliseconds,
'source': source,
'isFavorite': isFavorite ? 1 : 0,
'dateAdded': dateAdded?.toIso8601String(),
};
}

factory Song.fromMap(Map<String, dynamic> map) {
return Song(
id: map['id'] as int?,
title: map['title'] as String? ?? 'Unknown Title',
artist: map['artist'] as String? ?? 'Unknown Artist',
album: map['album'] as String? ?? 'Unknown Album',
artwork: map['artwork'] as String?,
filePath: map['filePath'] as String?,
streamUrl: map['streamUrl'] as String?,
duration: Duration(
milliseconds: map['duration'] as int? ?? 0,
),
source: map['source'] as String? ?? 'local',
isFavorite: (map['isFavorite'] as int? ?? 0) == 1,
dateAdded: map['dateAdded'] != null
? DateTime.tryParse(map['dateAdded'] as String)
: null,
);
}

String get formattedDuration {
final minutes = duration.inMinutes;
final seconds = duration.inSeconds % 60;

return '$minutes:${seconds.toString().padLeft(2, '0')}';

}
}
