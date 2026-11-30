import 'package:flutter/material.dart';
import '../models/audio_models.dart';

class LibraryCatalog {
  static const List<String> surahNames = [
    'الفاتحة', 'البقرة', 'آل عمران', 'النساء', 'المائدة', 'الأنعام', 'الأعراف',
    'الأنفال', 'التوبة', 'يونس', 'هود', 'يوسف', 'الرعد', 'إبراهيم', 'الحجر',
    'النحل', 'الإسراء', 'الكهف', 'مريم', 'طه', 'الأنبياء', 'الحج', 'المؤمنون',
    'النور', 'الفرقان', 'الشعراء', 'النمل', 'القصص', 'العنكبوت', 'الروم',
    'لقمان', 'السجدة', 'الأحزاب', 'سبأ', 'فاطر', 'يس', 'الصافات', 'ص', 'الزمر',
    'غافر', 'فصلت', 'الشورى', 'الزخرف', 'الدخان', 'الجاثية', 'الأحقاف', 'محمد',
    'الفتح', 'الحجرات', 'ق', 'الذاريات', 'الطور', 'النجم', 'القمر', 'الرحمن',
    'الواقعة', 'الحديد', 'المجادلة', 'الحشر', 'الممتحنة', 'الصف', 'الجمعة',
    'المنافقون', 'التغابن', 'الطلاق', 'التحريم', 'الملك', 'القلم', 'الحاقة',
    'المعارج', 'نوح', 'الجن', 'المزمل', 'المدثر', 'القيامة', 'الإنسان',
    'المرسلات', 'النبأ', 'النازعات', 'عبس', 'التكوير', 'الانفطار', 'المطففين',
    'الانشقاق', 'البروج', 'الطارق', 'الأعلى', 'الغاشية', 'الفجر', 'البلد',
    'الشمس', 'الليل', 'الضحى', 'الشرح', 'التين', 'العلق', 'القدر', 'البينة',
    'الزلزلة', 'العاديات', 'القارعة', 'التكاثر', 'العصر', 'الهمزة', 'الفيل',
    'قريش', 'الماعون', 'الكوثر', 'الكافرون', 'النصر', 'المسد', 'الإخلاص',
    'الفلق', 'الناس',
  ];

  static const Set<int> preloadedSurahNumbers = {
    1, 36, 55, 56, 67, 93, 94, 95, 96, 97, 98, 99, 100, 101, 102, 103, 104,
    105, 106, 107, 108, 109, 110, 111, 112, 113, 114,
  };

  static List<AudioTrack> _buildMp3QuranTracks({
    required String folderId,
    required String reciterName,
    required String serverBaseUrl,
  }) {
    return List.generate(surahNames.length, (index) {
      final num = index + 1;
      final padded = num.toString().padLeft(3, '0');
      return AudioTrack(
        id: '${folderId}_$padded',
        folderId: folderId,
        title: 'سورة ${surahNames[index]}',
        artist: reciterName,
        category: MediaCategory.quran,
        onlineUrl: '$serverBaseUrl$padded.mp3',
        subtitle: 'سورة رقم $num • حفص عن عاصم',
        isPreloaded: preloadedSurahNumbers.contains(num),
      );
    });
  }

  static List<AudioTrack> _buildShuaishaTracks() {
    const base = 'https://archive.org/download/sheikh-abu-al-ainain-shuaisha/';
    const items = <List<String>>[
      ['سورة آل عمران (33-50)', 'Alemran 33-50 - 30 Min.mp3'],
      ['سورة آل عمران (93-112)', 'Alemran 93-112 - 30 Min.mp3'],
      ['سورة آل عمران (153-166)', 'Alemran 153-166 - 30 Min.mp3'],
      ['سورة الأنعام (26-58)', 'Anam 26-58 - 30 Min.mp3'],
      ['سورة الأنعام (127-143)', 'Anam 127-143 - 30 Min.mp3'],
      ['سورة الأنفال (10-29)', 'Anfal 10-29 - 30 Min.mp3'],
      ['سورة الرعد (1-19) - تسجيل نادر', 'Alraad 1-19 -Philipes Recordes.mp3'],
      ['سورة الأنبياء (29-65)', 'Anbiya 29-65 - 30 Min.mp3'],
      ['سورة الأنبياء (76-95)', 'Anbiya 76-95 - 30 Min.mp3'],
      ['سورة الأحزاب (1-17)', 'Ahzab 1-17 - 30 Min.mp3'],
      ['سورة العلق والقدر - تسجيل فيليبس', 'Alaq & Qader -Philipes Recordes.mp3'],
    ];
    return List.generate(items.length, (i) {
      final title = items[i][0];
      final file = Uri.encodeComponent(items[i][1]);
      return AudioTrack(
        id: 'shuaisha_${i + 1}',
        folderId: 'shuaisha',
        title: title,
        artist: 'الشيخ أبو العينين شعيشع',
        category: MediaCategory.quran,
        onlineUrl: '$base$file',
        subtitle: 'تلاوة إذاعية نادرة • الأرشيف العام',
      );
    });
  }

  static List<AudioTrack> _buildCuratedPlaceholderTracks({
    required String folderId,
    required String artist,
    required MediaCategory category,
    required List<String> titles,
  }) {
    return List.generate(titles.length, (i) {
      return AudioTrack(
        id: '${folderId}_curated_${i + 1}',
        folderId: folderId,
        title: titles[i],
        artist: artist,
        category: category,
        subtitle: 'قائمة مقترحة • استورد ملفاتك MP3/ZIP أو أضف رابطاً للتشغيل أوفلاين',
      );
    });
  }

  static final List<AudioFolder> allFolders = [
    // ================= القرآن الكريم =================
    AudioFolder(
      id: 'minshawi',
      name: 'محمد صديق المنشاوي',
      description: 'المصحف المرتل كامل (114 سورة) + 27 سورة جاهزة أوفلاين',
      category: MediaCategory.quran,
      icon: Icons.auto_stories_rounded,
      matchKeywords: ['منشاوي', 'المنشاوي', 'minshawi'],
      defaultTracks: _buildMp3QuranTracks(
        folderId: 'minshawi',
        reciterName: 'الشيخ محمد صديق المنشاوي',
        serverBaseUrl: 'https://cdn.mp3quran.net/audio/muhammad-minshawi/r1/',
      ),
    ),
    AudioFolder(
      id: 'husary',
      name: 'محمود خليل الحصري',
      description: 'المصحف المرتل كامل (114 سورة) + 27 سورة جاهزة أوفلاين',
      category: MediaCategory.quran,
      icon: Icons.auto_stories_rounded,
      matchKeywords: ['حصري', 'الحصري', 'husary'],
      defaultTracks: _buildMp3QuranTracks(
        folderId: 'husary',
        reciterName: 'الشيخ محمود خليل الحصري',
        serverBaseUrl: 'https://cdn.mp3quran.net/audio/mahmoud-husary/r1/',
      ),
    ),
    AudioFolder(
      id: 'shuaisha',
      name: 'أبو العينين شعيشع',
      description: 'تلاوات إذاعية نادرة من الأرشيف العام (قابلة للتحميل أوفلاين)',
      category: MediaCategory.quran,
      icon: Icons.radio_rounded,
      matchKeywords: ['شعيشع', 'العينين', 'shuaisha'],
      defaultTracks: _buildShuaishaTracks(),
    ),
    AudioFolder(
      id: 'mustafa_ismail',
      name: 'مصطفى إسماعيل',
      description: 'المصحف المرتل كامل (114 سورة) + 27 سورة جاهزة أوفلاين',
      category: MediaCategory.quran,
      icon: Icons.auto_stories_rounded,
      matchKeywords: ['مصطفى اسماعيل', 'مصطفى إسماعيل', 'mustafa'],
      defaultTracks: _buildMp3QuranTracks(
        folderId: 'mustafa_ismail',
        reciterName: 'الشيخ مصطفى إسماعيل',
        serverBaseUrl: 'https://cdn.mp3quran.net/audio/mustafa-ismail/r1/',
      ),
    ),
    AudioFolder(
      id: 'muaiqly',
      name: 'ماهر المعيقلي',
      description: 'المصحف المرتل كامل (114 سورة) + 27 سورة جاهزة أوفلاين',
      category: MediaCategory.quran,
      icon: Icons.auto_stories_rounded,
      matchKeywords: ['معيقلي', 'المعيقلي', 'muaiqly'],
      defaultTracks: _buildMp3QuranTracks(
        folderId: 'muaiqly',
        reciterName: 'الشيخ ماهر المعيقلي',
        serverBaseUrl: 'https://cdn.mp3quran.net/audio/maher-muaiqly/r1/',
      ),
    ),
    AudioFolder(
      id: 'ghamdi',
      name: 'سعد الغامدي',
      description: 'المصحف المرتل كامل (114 سورة) + 27 سورة جاهزة أوفلاين',
      category: MediaCategory.quran,
      icon: Icons.auto_stories_rounded,
      matchKeywords: ['غامدي', 'الغامدي', 'ghamdi'],
      defaultTracks: _buildMp3QuranTracks(
        folderId: 'ghamdi',
        reciterName: 'الشيخ سعد الغامدي',
        serverBaseUrl: 'https://cdn.mp3quran.net/audio/saad-ghamdi/r1/',
      ),
    ),
    AudioFolder(
      id: 'nufais',
      name: 'أحمد النفيس (مرتل)',
      description: 'المصحف المرتل كامل (114 سورة) + 52 سورة جاهزة أوفلاين (جزء عمّ وتبارك + يس والرحمن)',
      category: MediaCategory.quran,
      icon: Icons.auto_stories_rounded,
      matchKeywords: ['نفيس', 'النفيس', 'nufais'],
      defaultTracks: _buildMp3QuranTracks(
        folderId: 'nufais',
        reciterName: 'الشيخ أحمد النفيس',
        serverBaseUrl: 'https://cdn.mp3quran.net/audio/ahmad-nufais/r1/',
      ),
    ),
    AudioFolder(
      id: 'minshawi_mujawwad',
      name: 'المنشاوي (المصحف المجود)',
      description: 'المصحف المجود كامل (114 سورة) + 10 سور مجودة جاهزة أوفلاين',
      category: MediaCategory.quran,
      icon: Icons.auto_stories_rounded,
      matchKeywords: ['المنشاوي مجود', 'منشاوي مجود', 'minshawi mujawwad'],
      defaultTracks: _buildMp3QuranTracks(
        folderId: 'minshawi_mujawwad',
        reciterName: 'الشيخ محمد صديق المنشاوي (مجود)',
        serverBaseUrl: 'https://cdn.mp3quran.net/audio/muhammad-minshawi/r2/',
      ),
    ),
    AudioFolder(
      id: 'husary_mujawwad',
      name: 'الحصري (المصحف المجود)',
      description: 'المصحف المجود كامل (114 سورة) قابل للتحميل أوفلاين',
      category: MediaCategory.quran,
      icon: Icons.auto_stories_rounded,
      matchKeywords: ['الحصري مجود', 'حصري مجود', 'husary mujawwad'],
      defaultTracks: _buildMp3QuranTracks(
        folderId: 'husary_mujawwad',
        reciterName: 'الشيخ محمود خليل الحصري (مجود)',
        serverBaseUrl: 'https://cdn.mp3quran.net/audio/mahmoud-husary/r2/',
      ),
    ),
    AudioFolder(
      id: 'mustafa_ismail_mujawwad',
      name: 'مصطفى إسماعيل (المصحف المجود)',
      description: 'المصحف المجود كامل (114 سورة) قابل للتحميل أوفلاين',
      category: MediaCategory.quran,
      icon: Icons.auto_stories_rounded,
      matchKeywords: ['مصطفى اسماعيل مجود', 'mustafa mujawwad'],
      defaultTracks: _buildMp3QuranTracks(
        folderId: 'mustafa_ismail_mujawwad',
        reciterName: 'الشيخ مصطفى إسماعيل (مجود)',
        serverBaseUrl: 'https://cdn.mp3quran.net/audio/mustafa-ismail/r2/',
      ),
    ),
    AudioFolder(
      id: 'muaiqly_mujawwad',
      name: 'ماهر المعيقلي (المصحف المجود)',
      description: 'المصحف المجود كامل (114 سورة) قابل للتحميل أوفلاين',
      category: MediaCategory.quran,
      icon: Icons.auto_stories_rounded,
      matchKeywords: ['المعيقلي مجود', 'معيقلي مجود', 'muaiqly mujawwad'],
      defaultTracks: _buildMp3QuranTracks(
        folderId: 'muaiqly_mujawwad',
        reciterName: 'الشيخ ماهر المعيقلي (مجود)',
        serverBaseUrl: 'https://cdn.mp3quran.net/audio/maher-muaiqly/r3/',
      ),
    ),

    // ================= التواشيح والابتهالات =================
    AudioFolder(
      id: 'naqshbandi',
      name: 'الشيخ سيد النقشبندي',
      description: 'أروع التواشيح والابتهالات الرمضانية',
      category: MediaCategory.tawasheeh,
      icon: Icons.mosque_rounded,
      matchKeywords: ['نقشبندي', 'النقشبندي', 'naqshbandi'],
      defaultTracks: _buildCuratedPlaceholderTracks(
        folderId: 'naqshbandi',
        artist: 'الشيخ سيد النقشبندي',
        category: MediaCategory.tawasheeh,
        titles: const [
          'مولاي إني ببابك',
          'أشرق المعصوم',
          'يا رب إن عظمت ذنوبي',
          'أغيب وذو اللطائف لا يغيب',
          'أنشودة التوحيد',
          'يا ليلة القدر',
          'رمضان أهلاً',
          'سبحانك يا غفار',
        ],
      ),
    ),
    AudioFolder(
      id: 'tobar',
      name: 'الشيخ نصر الدين طوبار',
      description: 'ابتهالات وتواشيح خاشعة مختارة',
      category: MediaCategory.tawasheeh,
      icon: Icons.mosque_rounded,
      matchKeywords: ['طوبار', 'نصر الدين', 'tobar'],
      defaultTracks: _buildCuratedPlaceholderTracks(
        folderId: 'tobar',
        artist: 'الشيخ نصر الدين طوبار',
        category: MediaCategory.tawasheeh,
        titles: const [
          'يا سالكين إليه الدرب',
          'جل المنادي',
          'الحوت والعنكبوت',
          'إليك يا رب',
          'يا بارئ الكون',
          'سبحانك يا من له الدوام',
          'قف خاشعاً',
        ],
      ),
    ),

    // ================= الأناشيد الإسلامية =================
    AudioFolder(
      id: 'maher_zain',
      name: 'ماهر زين',
      description: 'أجمل الأناشيد الروحانية والعالمية',
      category: MediaCategory.anasheed,
      icon: Icons.graphic_eq_rounded,
      matchKeywords: ['ماهر زين', 'maher zain', 'maherzain'],
      defaultTracks: _buildCuratedPlaceholderTracks(
        folderId: 'maher_zain',
        artist: 'ماهر زين',
        category: MediaCategory.anasheed,
        titles: const [
          'يا نبي سلام عليك',
          'إن شاء الله',
          'رمضان',
          'مولاي صلي وسلم',
          'أنت السلام',
          'رحمة للعالمين',
          'رضيت بالله رباً',
        ],
      ),
    ),
    AudioFolder(
      id: 'sami_yusuf',
      name: 'سامي يوسف',
      description: 'مختارات من أشهر الأناشيد الهادفة',
      category: MediaCategory.anasheed,
      icon: Icons.graphic_eq_rounded,
      matchKeywords: ['سامي يوسف', 'sami yusuf', 'samiyusuf'],
      defaultTracks: _buildCuratedPlaceholderTracks(
        folderId: 'sami_yusuf',
        artist: 'سامي يوسف',
        category: MediaCategory.anasheed,
        titles: const [
          'المعلم (Al-Muallim)',
          'حسبي ربي (Hasbi Rabbi)',
          'يا مصطفى',
          'أمي (Mother)',
          'أسماء الله الحسنى',
          'شفاي (Healing)',
        ],
      ),
    ),
    AudioFolder(
      id: 'mesut_kurtis',
      name: 'مسعود كرتس',
      description: 'أناشيد روحانية ومدائح نبوية',
      category: MediaCategory.anasheed,
      icon: Icons.graphic_eq_rounded,
      matchKeywords: ['مسعود كرتس', 'كرتس', 'mesut', 'kurtis'],
      defaultTracks: _buildCuratedPlaceholderTracks(
        folderId: 'mesut_kurtis',
        artist: 'مسعود كرتس',
        category: MediaCategory.anasheed,
        titles: const [
          'البردة (Al-Burdah)',
          'روحي فداك',
          'يا إله الكون',
          'تبعثرت',
          'مولاي',
        ],
      ),
    ),
    AudioFolder(
      id: 'hamza_namira',
      name: 'حمزة نمرة',
      description: 'مختارات هادئة وإنسانية مميزة',
      category: MediaCategory.anasheed,
      icon: Icons.graphic_eq_rounded,
      matchKeywords: ['حمزة نمرة', 'نمرة', 'hamza', 'namira'],
      defaultTracks: _buildCuratedPlaceholderTracks(
        folderId: 'hamza_namira',
        artist: 'حمزة نمرة',
        category: MediaCategory.anasheed,
        titles: const [
          'داري يا قلبي',
          'فاضي شوية',
          'رياح الحياة',
          'إنسان',
          'تذكرتي',
          'يا مظلوم',
        ],
      ),
    ),
    AudioFolder(
      id: 'islamic_variety',
      name: 'منوعات إسلامية مختارة',
      description: 'باقة أناشيد هادئة ومميزة منوعات',
      category: MediaCategory.anasheed,
      icon: Icons.auto_awesome_rounded,
      matchKeywords: ['منوعات اسلامية', 'منوعات إسلامية', 'اناشيد', 'islamic'],
      defaultTracks: _buildCuratedPlaceholderTracks(
        folderId: 'islamic_variety',
        artist: 'منوعات إسلامية',
        category: MediaCategory.anasheed,
        titles: const [
          'قمر سيدنا النبي',
          'طلع البدر علينا',
          'كن أنت',
          'لغات العالم',
          'سوف نبقى هنا',
          'يا طيبة',
        ],
      ),
    ),

    // ================= الأغاني والطرب =================
    AudioFolder(
      id: 'abdel_halim',
      name: 'عبدالحليم حافظ',
      description: 'أفضل وأشهر كلاسيكيات العندليب الأسمر',
      category: MediaCategory.songs,
      icon: Icons.music_note_rounded,
      matchKeywords: ['عبدالحليم', 'عبد الحليم', 'العندليب', 'halim'],
      defaultTracks: _buildCuratedPlaceholderTracks(
        folderId: 'abdel_halim',
        artist: 'عبدالحليم حافظ',
        category: MediaCategory.songs,
        titles: const [
          'أهواك',
          'قارئة الفنجان',
          'زي الهوا',
          'سواح',
          'جبار',
          'موعود',
          'أول مرة تحب يا قلبي',
          'بتلوموني ليه',
          'رسالة من تحت الماء',
          'نبتدي منين الحكاية',
          'مداح القمر',
          'حاول تفتكرني',
          'توبة',
          'جانى الهوى',
          'على قد الشوق',
          'يا مالكاً قلبي',
        ],
      ),
    ),
    AudioFolder(
      id: 'umm_kulthum',
      name: 'أم كلثوم',
      description: 'روائع كوكب الشرق الخالدة',
      category: MediaCategory.songs,
      icon: Icons.music_note_rounded,
      matchKeywords: ['ام كلثوم', 'أم كلثوم', 'كوكب الشرق', 'kulthum'],
      defaultTracks: _buildCuratedPlaceholderTracks(
        folderId: 'umm_kulthum',
        artist: 'أم كلثوم',
        category: MediaCategory.songs,
        titles: const [
          'أنت عمري',
          'الأطلال',
          'سيرة الحب',
          'ألف ليلة وليلة',
          'فات الميعاد',
          'أمل حياتي',
          'بعيد عنك',
          'فكروني',
          'دارت الأيام',
          'هذه ليلتي',
          'أنساك يا سلام',
          'حب إيه',
          'القلب يعشق كل جميل',
          'لسه فاكر',
        ],
      ),
    ),
    AudioFolder(
      id: 'warda',
      name: 'وردة الجزائرية',
      description: 'أجمل أغاني أميرة الطرب العربي',
      category: MediaCategory.songs,
      icon: Icons.music_note_rounded,
      matchKeywords: ['وردة', 'وردة الجزائرية', 'warda'],
      defaultTracks: _buildCuratedPlaceholderTracks(
        folderId: 'warda',
        artist: 'وردة الجزائرية',
        category: MediaCategory.songs,
        titles: const [
          'بتونس بيك',
          'في يوم وليلة',
          'حرمت أحبك',
          'العيون السود',
          'لولا الملامة',
          'أكذب عليك',
          'اسمعوني',
          'وحشتوني',
          'خليك هنا',
          'طب وأنا مالي',
          'مالي وأنا مالي',
        ],
      ),
    ),
    AudioFolder(
      id: 'farid_atrash',
      name: 'فريد الأطرش',
      description: 'روائع ملك العود والألحان الشرقية',
      category: MediaCategory.songs,
      icon: Icons.music_note_rounded,
      matchKeywords: ['فريد الأطرش', 'فريد الاطرش', 'farid', 'atrash'],
      defaultTracks: _buildCuratedPlaceholderTracks(
        folderId: 'farid_atrash',
        artist: 'فريد الأطرش',
        category: MediaCategory.songs,
        titles: const [
          'الربيع',
          'أول همسة',
          'يا زهرة في خيالي',
          'حكاية غرامي',
          'الحياة حلوة',
          'نجوم الليل',
          'بنادي عليك',
          'يا جميل يا جميل',
          'عش أنت',
          'نورا يا نورا',
          'تقاسيم عود فريد الأطرش',
        ],
      ),
    ),
    AudioFolder(
      id: 'turkish_songs',
      name: 'أغاني تركية مختارة',
      description: 'مختارات تركية هادئة ومميزة',
      category: MediaCategory.songs,
      icon: Icons.public_rounded,
      matchKeywords: ['تركية', 'تركي', 'turkish', 'turk'],
      defaultTracks: _buildCuratedPlaceholderTracks(
        folderId: 'turkish_songs',
        artist: 'منوعات تركية',
        category: MediaCategory.songs,
        titles: const [
          'مختارات تركية رومانسية 1',
          'مختارات تركية هادئة 2',
          'أغاني تركية كلاسيكية 3',
          'أغاني تركية حديثة 4',
        ],
      ),
    ),

    // ================= موسيقى هادئة وعالمية =================
    AudioFolder(
      id: 'calm_music',
      name: 'موسيقى هادئة وعالمية',
      description: 'لونلي شيفرد، كيني جي، مونامور، موسيقى تركية هادئة ومنوعات',
      category: MediaCategory.music,
      icon: Icons.piano_rounded,
      matchKeywords: [
        'موسيقى',
        'music',
        'lonely shepherd',
        'لونلي شيفرد',
        'kenny g',
        'كيني جي',
        'mon amour',
        'مونامور',
        'instrumental',
        'هادئة',
      ],
      defaultTracks: _buildCuratedPlaceholderTracks(
        folderId: 'calm_music',
        artist: 'موسيقى عالمية وهادئة',
        category: MediaCategory.music,
        titles: const [
          'The Lonely Shepherd - لونلي شيفرد (Gheorghe Zamfir)',
          'Kenny G - Forever in Love (كيني جي)',
          'Kenny G - Songbird (كيني جي)',
          'Kenny G - Silhouette (كيني جي)',
          'Mon Amour - مونامور (موسيقى هادئة)',
          'موسيقى تركية هادئة - ناي وعود 1',
          'موسيقى تركية هادئة - كمان حزين 2',
          'موسيقى تركية هادئة للاسترخاء 3',
          'موسيقى بيانو كلاسيكية هادئة',
          'منوعات موسيقية عالمية هادئة',
        ],
      ),
    ),
    AudioFolder(
      id: 'dj_mix',
      name: 'تراكات ودي جي ميكس (DJ Mix)',
      description: 'تراكات DJ Mix إلكترونية محمّلة أوفلاين جاهزة للتشغيل فوراً',
      category: MediaCategory.music,
      icon: Icons.album_rounded,
      matchKeywords: ['dj', 'mix', 'دي جي', 'تراكات', 'ريمكس', 'remix'],
      defaultTracks: const [
        AudioTrack(
          id: 'dj_mix_dj_1',
          folderId: 'dj_mix',
          title: 'DJ Alvin - The Beach (Extended House Mix)',
          artist: 'Gianluca Luppi • DJ Mix',
          category: MediaCategory.music,
          onlineUrl:
              'https://archive.org/download/jamendo-362238/01-1805766-Gianluca%20Luppi-DJ%20Alvin%20-%20The%20Beach%20_Extended%20Mix_.mp3',
          subtitle: 'ميكس هاوس إلكتروني • Creative Commons',
          isPreloaded: true,
        ),
        AudioTrack(
          id: 'dj_mix_dj_2',
          folderId: 'dj_mix',
          title: 'Aden Electronic DJ Session (Full Non-Stop Mix)',
          artist: 'DJ Aden • Non-Stop Mix',
          category: MediaCategory.music,
          onlineUrl:
              'https://archive.org/download/AdenBlenkinsoppAdensMix2/adensmix2_64kb.mp3',
          subtitle: 'جلسة دي جي متواصلة • Creative Commons',
          isPreloaded: true,
        ),
      ],
    ),
    AudioFolder(
      id: 'kids_songs',
      name: 'أغاني وأناشيد للأطفال',
      description: '5 أغاني أطفال محمّلة أوفلاين جاهزة للتشغيل فوراً بدون إنترنت',
      category: MediaCategory.songs,
      icon: Icons.child_care_rounded,
      matchKeywords: ['اطفال', 'أطفال', 'kids', 'nursery', 'طيور الجنة'],
      defaultTracks: const [
        AudioTrack(
          id: 'kids_songs_kids_1',
          folderId: 'kids_songs',
          title: 'Baa, Baa, Black Sheep (أغنية أطفال)',
          artist: 'أغاني أطفال مرحة',
          category: MediaCategory.songs,
          onlineUrl:
              'https://archive.org/download/sing-a-song-series-nursery-rhymes-childrens-songs-volume-2/01%20Baa%2C%20Baa%2C%20Black%20Sheep.mp3',
          subtitle: 'أغنية أطفال تعليمية • محمّلة أوفلاين',
          isPreloaded: true,
        ),
        AudioTrack(
          id: 'kids_songs_kids_2',
          folderId: 'kids_songs',
          title: 'Come On, My Dear Pussy Cat (أغنية أطفال)',
          artist: 'أغاني أطفال مرحة',
          category: MediaCategory.songs,
          onlineUrl:
              'https://archive.org/download/sing-a-song-series-nursery-rhymes-childrens-songs-volume-2/02%20Come%20On%2C%20My%20Dear%20Pussy%20Cat.mp3',
          subtitle: 'أغنية أطفال مرحة • محمّلة أوفلاين',
          isPreloaded: true,
        ),
        AudioTrack(
          id: 'kids_songs_kids_3',
          folderId: 'kids_songs',
          title: 'Old MacDonald Had a Farm (مزرعة ماكدونالد)',
          artist: 'أغاني أطفال مرحة',
          category: MediaCategory.songs,
          onlineUrl:
              'https://archive.org/download/sing-a-song-series-nursery-rhymes-childrens-songs-volume-2/03%20Old%20MacDonald%20Had%20a%20Farm.mp3',
          subtitle: 'أغنية أطفال شهيرة • محمّلة أوفلاين',
          isPreloaded: true,
        ),
        AudioTrack(
          id: 'kids_songs_kids_4',
          folderId: 'kids_songs',
          title: 'Calendar Song (أغنية شهور السنة)',
          artist: 'أغاني أطفال تعليمية',
          category: MediaCategory.songs,
          onlineUrl:
              'https://archive.org/download/sing-a-song-series-nursery-rhymes-childrens-songs-volume-2/04%20Calendar%20Song.mp3',
          subtitle: 'أغنية أطفال تعليمية • محمّلة أوفلاين',
          isPreloaded: true,
        ),
        AudioTrack(
          id: 'kids_songs_kids_5',
          folderId: 'kids_songs',
          title: 'Humpty Dumpty (همبتي دمبتي)',
          artist: 'أغاني أطفال مرحة',
          category: MediaCategory.songs,
          onlineUrl:
              'https://archive.org/download/sing-a-song-series-nursery-rhymes-childrens-songs-volume-2/05%20Humpty%20Dumpty.mp3',
          subtitle: 'أغنية أطفال كلاسيكية • محمّلة أوفلاين',
          isPreloaded: true,
        ),
      ],
    ),
  ];

  static AudioFolder? findById(String id) {
    for (final f in allFolders) {
      if (f.id == id) return f;
    }
    return null;
  }

  /// Smart auto-matching for ZIP subfolder names or file names.
  static AudioFolder? matchFolderByText(String text) {
    final normalized = text.toLowerCase();
    for (final folder in allFolders) {
      for (final kw in folder.matchKeywords) {
        if (normalized.contains(kw.toLowerCase())) {
          return folder;
        }
      }
    }
    return null;
  }
}
