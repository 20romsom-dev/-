import 'package:flutter/material.dart';

enum MediaCategory {
  quran,
  tawasheeh,
  anasheed,
  songs,
  music,
}

extension MediaCategoryX on MediaCategory {
  String get arabicTitle {
    switch (this) {
      case MediaCategory.quran:
        return 'القرآن الكريم';
      case MediaCategory.tawasheeh:
        return 'التواشيح والابتهالات';
      case MediaCategory.anasheed:
        return 'الأناشيد الإسلامية';
      case MediaCategory.songs:
        return 'الأغاني والطرب';
      case MediaCategory.music:
        return 'موسيقى هادئة وعالمية';
    }
  }

  String get subtitle {
    switch (this) {
      case MediaCategory.quran:
        return 'تلاوات خاشعة ومجودة ومرتلة';
      case MediaCategory.tawasheeh:
        return 'ابتهالات ومدائح رمضانية وتراثية';
      case MediaCategory.anasheed:
        return 'أناشيد هادفة ومنوعات إسلامية';
      case MediaCategory.songs:
        return 'كلاسيكيات الطرب الأصيل والتركي';
      case MediaCategory.music:
        return 'لونلي شيفرد، كيني جي، مونامور وتركي هادئ';
    }
  }

  IconData get icon {
    switch (this) {
      case MediaCategory.quran:
        return Icons.menu_book_rounded;
      case MediaCategory.tawasheeh:
        return Icons.mosque_rounded;
      case MediaCategory.anasheed:
        return Icons.graphic_eq_rounded;
      case MediaCategory.songs:
        return Icons.music_note_rounded;
      case MediaCategory.music:
        return Icons.piano_rounded;
    }
  }

  Color get accentColor {
    switch (this) {
      case MediaCategory.quran:
        return const Color(0xFF10B981);
      case MediaCategory.tawasheeh:
        return const Color(0xFFF5A623);
      case MediaCategory.anasheed:
        return const Color(0xFF8B5CF6);
      case MediaCategory.songs:
        return const Color(0xFFF43F5E);
      case MediaCategory.music:
        return const Color(0xFF0EA5E9);
    }
  }

  List<Color> get gradientColors {
    switch (this) {
      case MediaCategory.quran:
        return const [Color(0xFF064E3B), Color(0xFF0F766E)];
      case MediaCategory.tawasheeh:
        return const [Color(0xFF78350F), Color(0xFFD97706)];
      case MediaCategory.anasheed:
        return const [Color(0xFF4C1D95), Color(0xFF7C3AED)];
      case MediaCategory.songs:
        return const [Color(0xFF881337), Color(0xFFE11D48)];
      case MediaCategory.music:
        return const [Color(0xFF0C4A6E), Color(0xFF0284C7)];
    }
  }
}

class AudioTrack {
  final String id;
  final String folderId;
  final String title;
  final String artist;
  final MediaCategory category;
  final String? onlineUrl;
  final String? localPath;
  final String? subtitle;
  final bool isUserImported;
  final bool isPreloaded;

  const AudioTrack({
    required this.id,
    required this.folderId,
    required this.title,
    required this.artist,
    required this.category,
    this.onlineUrl,
    this.localPath,
    this.subtitle,
    this.isUserImported = false,
    this.isPreloaded = false,
  });

  bool get hasOfflineFile => localPath != null && localPath!.isNotEmpty;
  bool get hasOnlineSource => onlineUrl != null && onlineUrl!.isNotEmpty;
  bool get isPlayable => hasOfflineFile || hasOnlineSource;

  AudioTrack copyWith({
    String? localPath,
    String? onlineUrl,
    bool? isPreloaded,
  }) {
    return AudioTrack(
      id: id,
      folderId: folderId,
      title: title,
      artist: artist,
      category: category,
      onlineUrl: onlineUrl ?? this.onlineUrl,
      localPath: localPath ?? this.localPath,
      subtitle: subtitle,
      isUserImported: isUserImported,
      isPreloaded: isPreloaded ?? this.isPreloaded,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'folderId': folderId,
        'title': title,
        'artist': artist,
        'category': category.name,
        'onlineUrl': onlineUrl,
        'localPath': localPath,
        'subtitle': subtitle,
        'isUserImported': isUserImported,
        'isPreloaded': isPreloaded,
      };

  factory AudioTrack.fromJson(Map<String, dynamic> json) {
    return AudioTrack(
      id: json['id'] as String,
      folderId: json['folderId'] as String,
      title: json['title'] as String,
      artist: json['artist'] as String,
      category: MediaCategory.values.firstWhere(
        (c) => c.name == json['category'],
        orElse: () => MediaCategory.songs,
      ),
      onlineUrl: json['onlineUrl'] as String?,
      localPath: json['localPath'] as String?,
      subtitle: json['subtitle'] as String?,
      isUserImported: (json['isUserImported'] as bool?) ?? false,
      isPreloaded: (json['isPreloaded'] as bool?) ?? false,
    );
  }
}

class AudioFolder {
  final String id;
  final String name;
  final String description;
  final MediaCategory category;
  final IconData icon;
  final List<String> matchKeywords;
  final List<AudioTrack> defaultTracks;

  const AudioFolder({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.icon,
    required this.matchKeywords,
    required this.defaultTracks,
  });
}
