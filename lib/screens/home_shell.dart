import 'package:flutter/material.dart';

import '../data/library_catalog.dart';
import '../models/audio_models.dart';
import '../services/audio_player_service.dart';
import '../services/library_service.dart';
import '../theme/app_theme.dart';
import 'folder_detail_screen.dart';
import 'now_playing_screen.dart';

class HomeShell extends StatefulWidget {
  final LibraryService library;
  final AudioPlayerService player;

  const HomeShell({
    super.key,
    required this.library,
    required this.player,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tabIndex = 0;
  MediaCategory? _selectedCategory;
  String _folderSearch = '';

  void _openFolder(AudioFolder folder) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => FolderDetailScreen(
          folder: folder,
          library: widget.library,
          player: widget.player,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AnimatedBuilder(
        animation: Listenable.merge([widget.library, widget.player]),
        builder: (context, _) {
          return Scaffold(
            body: Stack(
              children: [
                IndexedStack(
                  index: _tabIndex,
                  children: [
                    _buildHomeTab(),
                    _buildFoldersTab(),
                    _buildOfflineTab(),
                    _buildFavoritesTab(),
                  ],
                ),
                if (widget.player.currentTrack != null)
                  Positioned(
                    right: 12,
                    left: 12,
                    bottom: 10,
                    child: _buildMiniPlayer(widget.player.currentTrack!),
                  ),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              backgroundColor: AppTheme.surfaceDark,
              indicatorColor: AppTheme.amberPrimary.withValues(alpha: 0.22),
              selectedIndex: _tabIndex,
              onDestinationSelected: (i) => setState(() => _tabIndex = i),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded, color: AppTheme.amberPrimary),
                  label: 'الرئيسية',
                ),
                NavigationDestination(
                  icon: Icon(Icons.folder_outlined),
                  selectedIcon: Icon(Icons.folder_rounded, color: AppTheme.amberPrimary),
                  label: 'الفولدرات',
                ),
                NavigationDestination(
                  icon: Icon(Icons.offline_pin_outlined),
                  selectedIcon:
                      Icon(Icons.offline_pin_rounded, color: AppTheme.emeraldAccent),
                  label: 'الأوفلاين',
                ),
                NavigationDestination(
                  icon: Icon(Icons.favorite_outline_rounded),
                  selectedIcon:
                      Icon(Icons.favorite_rounded, color: AppTheme.roseAccent),
                  label: 'المفضلة',
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHomeTab() {
    final offlineTracks = widget.library.getAllOfflineTracks();

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'وتر وسكينة',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.amberLight,
                            ),
                          ),
                          Text(
                            'مكتبتك الصوتية المنسقة • أونلاين وأوفلاين',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppTheme.emeraldAccent.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppTheme.emeraldAccent.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${offlineTracks.length} أوفلاين',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.emeraldAccent,
                              ),
                            ),
                            Text(
                              widget.library.formattedStorageSize,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Quick Play Offline Banner
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1F2B48), Color(0xFF131B2E)],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                      border: Border.all(
                        color: AppTheme.amberPrimary.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'الباقة الأوفلاين جاهزة للتشغيل',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'لديك ${offlineTracks.length} ملف جاهز بدون إنترنت • ويمكنك استيراد أي ملف مضغوط ZIP لفرزه تلقائياً!',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.amberPrimary,
                                      foregroundColor: AppTheme.bgMidnight,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14, vertical: 8),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: offlineTracks.isEmpty
                                        ? null
                                        : () {
                                            widget.player.playTrack(
                                              offlineTracks.first,
                                              playlist: offlineTracks,
                                            );
                                          },
                                    icon: const Icon(Icons.play_arrow_rounded,
                                        size: 20),
                                    label: const Text(
                                      'تشغيل أوفلاين الآن',
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppTheme.amberLight,
                                      side: BorderSide(
                                        color: AppTheme.amberPrimary
                                            .withValues(alpha: 0.5),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 8),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () async {
                                      final count = await widget.library
                                          .importZipPack(targetFolderId: null);
                                      if (mounted && count > 0) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                                'تم فك ضغط وفرز $count ملف صوتي تلقائياً داخل الفولدرات!'),
                                          ),
                                        );
                                      }
                                    },
                                    icon: const Icon(Icons.folder_zip_rounded,
                                        size: 18),
                                    label: const Text('استيراد ZIP بفرز ذكي'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),
                  const Text(
                    'الأقسام الرئيسية',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 4 Category Cards Grid
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.28,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final cat = MediaCategory.values[index];
                  final foldersCount = LibraryCatalog.allFolders
                      .where((f) => f.category == cat)
                      .length;
                  return InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      setState(() {
                        _selectedCategory = cat;
                        _tabIndex = 1;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        gradient: LinearGradient(
                          colors: cat.gradientColors,
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: cat.accentColor.withValues(alpha: 0.2),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(cat.icon, color: Colors.white, size: 30),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                cat.arabicTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$foldersCount فولدرات مرتبة',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
                childCount: MediaCategory.values.length,
              ),
            ),
          ),

          // Highlighted Quran Reciters Section
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 22, 20, 10),
              child: Text(
                'فولدرات القرآن الكريم (تلاوات جاهزة)',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 142,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: LibraryCatalog.allFolders
                    .where((f) => f.category == MediaCategory.quran)
                    .length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final quranFolders = LibraryCatalog.allFolders
                      .where((f) => f.category == MediaCategory.quran)
                      .toList();
                  final folder = quranFolders[i];
                  final offCount = widget.library.getOfflineCountForFolder(folder.id);
                  return InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => _openFolder(folder),
                    child: Container(
                      width: 150,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceDark,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppTheme.emeraldAccent.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Icon(Icons.menu_book_rounded,
                                  color: AppTheme.emeraldAccent),
                              if (offCount > 0)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppTheme.emeraldAccent
                                        .withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '$offCount أوفلاين',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppTheme.emeraldAccent,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                folder.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${folder.defaultTracks.length} تلاوة',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildFoldersTab() {
    final folders = LibraryCatalog.allFolders.where((f) {
      if (_selectedCategory != null && f.category != _selectedCategory) {
        return false;
      }
      if (_folderSearch.isNotEmpty &&
          !f.name.toLowerCase().contains(_folderSearch.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'جميع الفولدرات والبلايليست',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (v) => setState(() => _folderSearch = v),
                  decoration: const InputDecoration(
                    hintText: 'ابحث عن قارئ، منشد، أو مطرب...',
                    prefixIcon: Icon(Icons.search_rounded),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: ChoiceChip(
                          label: const Text('الكل (26)'),
                          selected: _selectedCategory == null,
                          selectedColor: AppTheme.amberPrimary,
                          labelStyle: TextStyle(
                            color: _selectedCategory == null
                                ? AppTheme.bgMidnight
                                : AppTheme.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                          onSelected: (_) =>
                              setState(() => _selectedCategory = null),
                        ),
                      ),
                      for (final cat in MediaCategory.values)
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: ChoiceChip(
                            label: Text(cat.arabicTitle),
                            selected: _selectedCategory == cat,
                            selectedColor: cat.accentColor,
                            labelStyle: TextStyle(
                              color: _selectedCategory == cat
                                  ? Colors.white
                                  : AppTheme.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                            onSelected: (_) =>
                                setState(() => _selectedCategory = cat),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 100),
              itemCount: folders.length,
              itemBuilder: (context, index) {
                final folder = folders[index];
                final tracks = widget.library.getTracksForFolder(folder.id);
                final offlineCount =
                    tracks.where((t) => t.hasOfflineFile).length;
                final onlineOnlyCount = tracks
                    .where((t) => !t.hasOfflineFile && t.hasOnlineSource)
                    .length;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => _openFolder(folder),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceDark,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: offlineCount > 0
                              ? AppTheme.emeraldAccent.withValues(alpha: 0.28)
                              : Colors.white.withValues(alpha: 0.06),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              gradient: LinearGradient(
                                colors: folder.category.gradientColors,
                              ),
                            ),
                            child: Icon(folder.icon, color: Colors.white),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  folder.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    if (offlineCount > 0)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppTheme.emeraldAccent
                                              .withValues(alpha: 0.16),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          '$offlineCount أوفلاين ✓',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.emeraldAccent,
                                          ),
                                        ),
                                      ),
                                    if (onlineOnlyCount > 0)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppTheme.amberPrimary
                                              .withValues(alpha: 0.16),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          '$onlineOnlyCount يحتاج نت ☁',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.amberLight,
                                          ),
                                        ),
                                      ),
                                    if (offlineCount == 0 &&
                                        onlineOnlyCount == 0)
                                      Text(
                                        '${tracks.length} مقطع • جاهز للاستيراد / الروابط',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_left_rounded,
                              color: AppTheme.textSecondary),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfflineTab() {
    final offlineTracks = widget.library.getAllOfflineTracks();

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'المكتبة الأوفلاين',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${offlineTracks.length} ملف جاهز بدون إنترنت (${widget.library.formattedStorageSize})',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.emeraldAccent,
                      ),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.amberPrimary,
                    foregroundColor: AppTheme.bgMidnight,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    final n =
                        await widget.library.importZipPack(targetFolderId: null);
                    if (mounted && n > 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('تم استيراد وفرز $n ملف صوتي أوفلاين!'),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.folder_zip_rounded, size: 18),
                  label: const Text(
                    'استيراد ZIP',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: offlineTracks.isEmpty
                ? const Center(
                    child: Text(
                      'لا توجد ملفات أوفلاين بعد.\nحمّل من الفولدرات أو استورد ملف ZIP.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    itemCount: offlineTracks.length,
                    itemBuilder: (context, i) {
                      final track = offlineTracks[i];
                      final isCurrent = widget.player.currentTrack?.id == track.id;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          onTap: () {
                            widget.player
                                .playTrack(track, playlist: offlineTracks);
                          },
                          leading: Icon(
                            isCurrent && widget.player.isPlaying
                                ? Icons.graphic_eq_rounded
                                : Icons.offline_pin_rounded,
                            color: isCurrent
                                ? AppTheme.amberPrimary
                                : AppTheme.emeraldAccent,
                          ),
                          title: Text(
                            track.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: isCurrent
                                  ? AppTheme.amberLight
                                  : AppTheme.textPrimary,
                            ),
                          ),
                          subtitle: Text(
                            '${track.artist} • ${track.category.arabicTitle}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.play_circle_fill_rounded,
                                color: AppTheme.amberPrimary, size: 30),
                            onPressed: () {
                              widget.player
                                  .playTrack(track, playlist: offlineTracks);
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoritesTab() {
    final favs = widget.library.getFavoriteTracks();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Text(
              'المفضلة',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: favs.isEmpty
                ? const Center(
                    child: Text(
                      'لم تضف أي مقاطع إلى المفضلة بعد.\nاضغط على رمز القلب بجانب أي مقطع لحفظه هنا.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    itemCount: favs.length,
                    itemBuilder: (context, i) {
                      final track = favs[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          onTap: () =>
                              widget.player.playTrack(track, playlist: favs),
                          leading: const Icon(Icons.favorite_rounded,
                              color: AppTheme.roseAccent),
                          title: Text(track.title,
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text(track.artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 12, color: AppTheme.textSecondary)),
                          trailing: IconButton(
                            icon: const Icon(Icons.close_rounded,
                                color: AppTheme.textSecondary),
                            onPressed: () =>
                                widget.library.toggleFavorite(track.id),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniPlayer(AudioTrack track) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => NowPlayingScreen(
              player: widget.player,
              library: widget.library,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.surfaceElevated,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppTheme.amberPrimary.withValues(alpha: 0.45),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: track.category.gradientColors),
              ),
              child: Icon(track.category.icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    '${track.artist} • ${track.hasOfflineFile ? "أوفلاين" : "أونلاين"}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: widget.player.togglePlayPause,
              icon: widget.player.isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppTheme.amberPrimary,
                      ),
                    )
                  : Icon(
                      widget.player.isPlaying
                          ? Icons.pause_circle_filled_rounded
                          : Icons.play_circle_filled_rounded,
                      color: AppTheme.amberPrimary,
                      size: 36,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
