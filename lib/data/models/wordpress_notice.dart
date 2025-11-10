class WordPressNotice {
  final int id;
  final String title;
  final String content;
  final String excerpt;
  final DateTime date;
  final String? featuredImageUrl;
  final String? author;
  final String? category;

  WordPressNotice({
    required this.id,
    required this.title,
    required this.content,
    required this.excerpt,
    required this.date,
    this.featuredImageUrl,
    this.author,
    this.category,
  });

  factory WordPressNotice.fromJson(Map<String, dynamic> json) {
    // Enhanced featured image extraction
    String? featuredImageUrl;

    print('🔄 Processing WordPress notice: ${json['title']?['rendered']}');

    // Method 1: Check _embedded->wp:featuredmedia (Primary method)
    try {
      final embedded = json['_embedded'];
      if (embedded != null && embedded['wp:featuredmedia'] != null) {
        final mediaList = embedded['wp:featuredmedia'];
        if (mediaList is List && mediaList.isNotEmpty) {
          final media = mediaList[0];

          // Try source_url first
          if (media['source_url'] != null) {
            featuredImageUrl = media['source_url'];
            print('✅ Found image via _embedded->source_url: $featuredImageUrl');
          }

          // If no source_url, check media_details for different sizes
          if (featuredImageUrl == null && media['media_details'] != null) {
            final mediaDetails = media['media_details'];
            if (mediaDetails['sizes'] != null) {
              final sizes = mediaDetails['sizes'];

              // Try different sizes in order of preference
              if (sizes['large'] != null && sizes['large']['source_url'] != null) {
                featuredImageUrl = sizes['large']['source_url'];
              } else if (sizes['medium_large'] != null && sizes['medium_large']['source_url'] != null) {
                featuredImageUrl = sizes['medium_large']['source_url'];
              } else if (sizes['medium'] != null && sizes['medium']['source_url'] != null) {
                featuredImageUrl = sizes['medium']['source_url'];
              } else if (sizes['full'] != null && sizes['full']['source_url'] != null) {
                featuredImageUrl = sizes['full']['source_url'];
              }

              if (featuredImageUrl != null) {
                print('✅ Found image via media_details: $featuredImageUrl');
              }
            }
          }
        }
      }
    } catch (e) {
      print('⚠️ Error extracting from _embedded: $e');
    }

    // Method 2: Check jetpack_featured_media_url (WordPress.com specific)
    if (featuredImageUrl == null) {
      try {
        if (json['jetpack_featured_media_url'] != null && json['jetpack_featured_media_url'].toString().isNotEmpty) {
          featuredImageUrl = json['jetpack_featured_media_url'];
          print('✅ Found image via jetpack: $featuredImageUrl');
        }
      } catch (e) {
        print('⚠️ Error extracting from jetpack: $e');
      }
    }

    // Method 3: Extract from content as final fallback
    if (featuredImageUrl == null) {
      featuredImageUrl = _extractFirstImageFromContent(json['content']['rendered'] ?? '');
      if (featuredImageUrl != null) {
        print('✅ Found image from content: $featuredImageUrl');
      } else {
        print('❌ No featured image found for this post');
      }
    }

    // Extract author
    String? authorName;
    try {
      final embedded = json['_embedded'];
      if (embedded != null && embedded['author'] != null) {
        final authorList = embedded['author'];
        if (authorList is List && authorList.isNotEmpty) {
          authorName = authorList[0]['name'];
        }
      }
    } catch (e) {
      print('⚠️ Error extracting author: $e');
    }

    // Clean HTML
    String cleanHtml(String htmlString) {
      return htmlString
          .replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), '')
          .replaceAll('[&hellip;]', '...')
          .trim();
    }

    return WordPressNotice(
      id: json['id'] ?? 0,
      title: cleanHtml(json['title']['rendered'] ?? ''),
      content: json['content']['rendered'] ?? '',
      excerpt: cleanHtml(json['excerpt']['rendered'] ?? ''),
      date: DateTime.parse(json['date'] ?? DateTime.now().toString()),
      featuredImageUrl: featuredImageUrl,
      author: authorName,
    );
  }

  static String? _extractFirstImageFromContent(String htmlContent) {
    try {
      RegExp exp = RegExp(r'<img[^>]+src="([^">]+)"');
      RegExpMatch? match = exp.firstMatch(htmlContent);
      if (match != null) {
        return match.group(1);
      }
    } catch (e) {
      print('Error extracting image from content: $e');
    }
    return null;
  }

  // Getters
  String get formattedDate => '${date.day}/${date.month}/${date.year}';
  String get description => excerpt;
  bool get hasImage => featuredImageUrl != null && featuredImageUrl!.isNotEmpty;
}