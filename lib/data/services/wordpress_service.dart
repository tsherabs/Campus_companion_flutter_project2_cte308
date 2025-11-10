import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:campus_companion_flutter/data/models/wordpress_notice.dart';

class WordPressService {
  final String baseUrl;

  WordPressService({required this.baseUrl});

  // Get all notices with featured images using WordPress.com API
  Future<List<WordPressNotice>> getNotices({
    int perPage = 20,
    int page = 1,
    String? category,
    String? search,
  }) async {
    print('🔄 Starting WordPress.com API call');

    try {
      // Use WordPress.com official API for free sites
      String url = 'https://public-api.wordpress.com/wp/v2/sites/notices5.wordpress.com/posts';

      // Build query parameters
      final Map<String, String> queryParams = {
        '_embed': 'true', // This is crucial for getting featured images
        'per_page': perPage.toString(),
        'page': page.toString(),
        'status': 'publish',
      };

      if (category != null && category.isNotEmpty) {
        queryParams['categories'] = category;
      }

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      // Build URL with query parameters
      final uri = Uri.parse(url).replace(queryParameters: queryParams);

      print('🔗 Fetching from WordPress.com API: $uri');

      final response = await http.get(
        uri,
        headers: {
          'User-Agent': 'CampusCompanion/1.0',
          'Accept': 'application/json',
        },
      );

      print('🔍 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        print('✅ SUCCESS: Found ${data.length} posts from WordPress.com');

        if (data.isEmpty) {
          print('ℹ️ No posts found on the WordPress site');
          return [];
        }

        // Debug the first post structure
        _debugPostStructure(data[0]);

        final notices = data.map((json) => WordPressNotice.fromJson(json)).toList();

        // Count and log images
        int imagesFound = 0;
        for (var notice in notices) {
          if (notice.hasImage) {
            print('🖼️ Image found: "${notice.title}" - ${notice.featuredImageUrl}');
            imagesFound++;
          } else {
            print('❌ No image: "${notice.title}"');
          }
        }

        print('📊 Summary: $imagesFound/${notices.length} notices have featured images');
        return notices;

      } else {
        print('❌ WordPress.com API Error: ${response.statusCode}');
        print('❌ Response body: ${response.body}');
        throw Exception('WordPress.com API returned ${response.statusCode}');
      }

    } catch (e) {
      print('❌ WordPress Service Error: $e');
      throw Exception('Failed to connect to WordPress: $e');
    }
  }

  // Enhanced debug method to check post structure
  void _debugPostStructure(dynamic post) {
    print('\n=== 🐛 POST STRUCTURE ANALYSIS ===');
    print('📝 Title: ${post['title']?['rendered'] ?? 'No title'}');
    print('🆔 ID: ${post['id']}');
    print('📅 Date: ${post['date']}');

    // Check featured_media field
    final featuredMediaId = post['featured_media'];
    print('🎯 Featured Media ID: $featuredMediaId');

    // Check _embedded structure in detail
    if (post['_embedded'] != null) {
      print('📦 _embedded keys: ${post['_embedded'].keys.toList()}');

      // Check wp:featuredmedia
      if (post['_embedded']['wp:featuredmedia'] != null) {
        final mediaList = post['_embedded']['wp:featuredmedia'];
        print('🖼️ wp:featuredmedia type: ${mediaList.runtimeType}');

        if (mediaList is List) {
          print('🖼️ Number of media items: ${mediaList.length}');

          if (mediaList.isNotEmpty) {
            final firstMedia = mediaList[0];
            print('🖼️ First media item keys: ${firstMedia.keys.toList()}');
            print('🖼️ Media type: ${firstMedia['media_type']}');
            print('🖼️ MIME type: ${firstMedia['mime_type']}');
            print('🖼️ Source URL: ${firstMedia['source_url']}');
            print('🖼️ Media details URL: ${firstMedia['media_details']?['file']}');

            // Check all available image sizes
            if (firstMedia['media_details'] != null && firstMedia['media_details']['sizes'] != null) {
              print('🖼️ Available image sizes: ${firstMedia['media_details']['sizes'].keys.toList()}');
            }
          } else {
            print('❌ wp:featuredmedia list is empty');
          }
        }
      } else {
        print('❌ No wp:featuredmedia in _embedded');
      }

      // Check author
      if (post['_embedded']['author'] != null) {
        final authorList = post['_embedded']['author'];
        if (authorList is List && authorList.isNotEmpty) {
          print('👤 Author: ${authorList[0]['name']}');
        }
      }

    } else {
      print('❌ No _embedded data at all');
    }

    // Check Jetpack fields (WordPress.com specific)
    if (post['jetpack_featured_media_url'] != null) {
      print('🚀 Jetpack Featured Media URL: ${post['jetpack_featured_media_url']}');
    } else {
      print('❌ No jetpack_featured_media_url');
    }

    // Check for any other image fields
    final keys = post.keys.toList();
    final imageRelatedKeys = keys.where((key) =>
    key.toString().toLowerCase().contains('image') ||
        key.toString().toLowerCase().contains('media') ||
        key.toString().toLowerCase().contains('thumbnail')
    ).toList();
    print('🔍 Image-related keys: $imageRelatedKeys');

    print('=== DEBUG END ===\n');
  }

  // Get single notice
  Future<WordPressNotice> getNotice(int id) async {
    try {
      final url = 'https://public-api.wordpress.com/wp/v2/sites/notices5.wordpress.com/posts/$id?_embed';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        return WordPressNotice.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to load notice: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load notice: $e');
    }
  }

  // Test API connectivity
  Future<bool> testConnection() async {
    try {
      final response = await http.get(Uri.parse('https://public-api.wordpress.com/wp/v2/sites/notices5.wordpress.com/posts?per_page=1'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}