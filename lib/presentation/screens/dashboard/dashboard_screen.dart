import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:campus_companion_flutter/data/models/schedule.dart';
import 'package:campus_companion_flutter/data/models/wordpress_notice.dart';
import 'package:campus_companion_flutter/presentation/providers/auth_provider.dart';
import 'package:campus_companion_flutter/presentation/providers/schedule_provider.dart';
import 'package:campus_companion_flutter/presentation/providers/wordpress_notice_provider.dart';
import 'package:campus_companion_flutter/widgets/custom/schedule_card.dart';
import 'package:campus_companion_flutter/widgets/custom/notice_card.dart';
import 'package:campus_companion_flutter/core/themes/colors.dart';

class CampusImage {
  final String imageUrl;
  final String title;
  final String description;

  CampusImage({
    required this.imageUrl,
    required this.title,
    required this.description,
  });

  factory CampusImage.fromWordPressNotice(WordPressNotice notice) {
    return CampusImage(
      imageUrl: notice.featuredImageUrl ?? '',
      title: notice.title,
      description: notice.excerpt.isNotEmpty ? notice.excerpt : 'Campus Notice',
    );
  }
}

class MealTime {
  final String name;
  final String time;

  MealTime({
    required this.name,
    required this.time,
  });
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentImageIndex = 0;
  List<CampusImage> campusImages = [];
  String? _currentUserId;
  bool _isLoadingImages = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshData();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final authProvider = context.read<AuthProvider>();
    final currentUser = authProvider.currentUser;

    // Refresh data if user changed
    if (currentUser != null && _currentUserId != currentUser.id) {
      print('=== DASHBOARD: User changed from $_currentUserId to ${currentUser.id} ===');
      _currentUserId = currentUser.id;
      _refreshData();
    }
  }

  void _refreshData() {
    final authProvider = context.read<AuthProvider>();
    final scheduleProvider = context.read<ScheduleProvider>();
    final noticeProvider = context.read<WordPressNoticeProvider>();

    if (authProvider.isAuthenticated) {
      print('=== DASHBOARD: Refreshing data for user ${authProvider.currentUser?.id} ===');
      print('=== DASHBOARD: User details - ${authProvider.currentUser?.department}, ${authProvider.currentUser?.year}, ${authProvider.currentUser?.semester} ===');
      scheduleProvider.fetchUserSchedule(authProvider.currentUser);
    }

    // Fetch notices and then load images for carousel
    _loadWordPressImages();
  }

  void _loadWordPressImages() async {
    if (_isLoadingImages) return;

    setState(() {
      _isLoadingImages = true;
    });

    final noticeProvider = context.read<WordPressNoticeProvider>();

    print('=== DASHBOARD: Loading WordPress images ===');
    print('=== DASHBOARD: Fetching notices first ===');

    try {
      // First, fetch the latest notices
      await noticeProvider.fetchNotices();

      print('=== DASHBOARD: Notices fetched successfully ===');
      print('=== DASHBOARD: Total notices: ${noticeProvider.notices.length} ===');
      print('=== DASHBOARD: Notices with images: ${noticeProvider.noticesWithImages.length} ===');

      List<CampusImage> loadedImages = [];

      if (noticeProvider.hasNoticesWithImages) {
        // Use WordPress notices with images for carousel
        loadedImages = noticeProvider.noticesWithImages
            .take(5) // Limit to 5 images for carousel
            .where((notice) => notice.featuredImageUrl != null && notice.featuredImageUrl!.isNotEmpty)
            .map((notice) => CampusImage.fromWordPressNotice(notice))
            .toList();

        print('🖼️ Successfully loaded ${loadedImages.length} WordPress images for carousel');

        // Debug: Print each image URL
        for (var i = 0; i < loadedImages.length; i++) {
          print('🖼️ WordPress Image $i: ${loadedImages[i].title} - ${loadedImages[i].imageUrl}');
        }
      }

      // If we have WordPress images, use them
      if (loadedImages.isNotEmpty) {
        setState(() {
          campusImages = loadedImages;
        });
      } else {
        // If no WordPress images, show informative empty state
        print('🖼️ No WordPress images available for carousel');
        setState(() {
          campusImages = _getInformativePlaceholder();
        });
      }

    } catch (e) {
      print('❌ Error loading WordPress images: $e');
      setState(() {
        campusImages = _getInformativePlaceholder();
      });
    } finally {
      setState(() {
        _isLoadingImages = false;
      });
    }
  }

  List<CampusImage> _getInformativePlaceholder() {
    return [
      CampusImage(
        imageUrl: 'assets/image/cst.jpg', // Use your college logo as placeholder
        title: 'Campus Updates',
        description: 'Check back later for new notices and images',
      ),
      CampusImage(
        imageUrl: 'assets/image/cst.jpg',
        title: 'Stay Connected',
        description: 'Important announcements will appear here',
      ),
    ];
  }

  List<Schedule> _getTodaySchedules(List<Schedule> schedules) {
    final today = DateTime.now().weekday;
    final dayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    final todayName = dayNames[today - 1];

    return schedules
        .where((schedule) => schedule.dayOfWeek.toLowerCase() == todayName.toLowerCase())
        .toList();
  }

  List<Schedule> _getUpcomingSchedules(List<Schedule> schedules) {
    final now = DateTime.now();
    final currentTime = TimeOfDay.fromDateTime(now);

    return schedules.where((schedule) {
      final scheduleTime = _parseTime(schedule.time);
      return scheduleTime != null && scheduleTime.hour > currentTime.hour ||
          (scheduleTime!.hour == currentTime.hour && scheduleTime.minute > currentTime.minute);
    }).toList();
  }

  TimeOfDay? _parseTime(String timeString) {
    try {
      final parts = timeString.split('-').first.trim();
      final timeParts = parts.split(':');
      if (timeParts.length >= 2) {
        int hour = int.parse(timeParts[0]);
        int minute = int.parse(timeParts[1]);

        if (parts.toLowerCase().contains('pm') && hour < 12) {
          hour += 12;
        }
        if (parts.toLowerCase().contains('am') && hour == 12) {
          hour = 0;
        }

        return TimeOfDay(hour: hour, minute: minute);
      }
    } catch (e) {
      print('Error parsing time: $e');
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final scheduleProvider = context.watch<ScheduleProvider>();
    final noticeProvider = context.watch<WordPressNoticeProvider>();

    final user = authProvider.currentUser;
    final userName = user?.name?.split(' ').first ?? 'Student';
    final userDepartment = user?.department ?? '';
    final userYear = user?.year ?? '';

    final todaySchedules = _getTodaySchedules(scheduleProvider.schedules);
    final upcomingSchedules = _getUpcomingSchedules(todaySchedules);
    final recentNotices = noticeProvider.notices.take(3).toList();

    final mealTimes = [
      MealTime(name: 'Breakfast', time: '6:00 - 8:00 AM'),
      MealTime(name: 'Lunch', time: '12:15 - 1:15 PM'),
      MealTime(name: 'Dinner', time: '6:00 - 8:00 PM'),
    ];

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: RefreshIndicator(
        onRefresh: () async {
          _refreshData();
          await Future.delayed(const Duration(seconds: 1));
        },
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              title: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        'assets/image/cst.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.school,
                            color: AppColors.primaryColor,
                            size: 20,
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Campus Companion',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (userDepartment.isNotEmpty)
                        Text(
                          '$userDepartment • Year $userYear',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              elevation: 1,
              pinned: true,
              actions: [
                IconButton(
                  onPressed: _refreshData,
                  icon: const Icon(Icons.refresh_outlined),
                  tooltip: 'Refresh',
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.notifications_outlined),
                  tooltip: 'Notifications',
                ),
              ],
            ),
            SliverList(
              delegate: SliverChildListDelegate([
                _buildWelcomeHeader(userName, todaySchedules.length, recentNotices.length),
                const SizedBox(height: 24),
                _buildCampusGallerySection(),
                const SizedBox(height: 24),
                _buildScheduleSection(todaySchedules, upcomingSchedules),
                const SizedBox(height: 24),
                _buildNoticesSection(recentNotices),
                const SizedBox(height: 24),
                _buildCampusInfoSection(mealTimes),
                const SizedBox(height: 40),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader(String userName, int classCount, int noticeCount) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryColor,
            AppColors.primaryLight,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, $userName! 👋',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Welcome to Campus Companion',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildStatItem(Icons.schedule, '$classCount', 'Classes Today'),
                      const SizedBox(width: 20),
                      _buildStatItem(Icons.notifications, '$noticeCount', 'New Notices'),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(35),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(35),
                child: Image.asset(
                  'assets/image/cst.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      Icons.school,
                      color: Colors.white,
                      size: 30,
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 4),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildCampusGallerySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Campus Gallery',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        if (_isLoadingImages)
          _buildLoadingCarousel()
        else
          _buildCarouselContent(),
      ],
    );
  }

  Widget _buildLoadingCarousel() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 200,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              'Loading campus images...',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCarouselContent() {
    if (campusImages.isEmpty) {
      return _buildEmptyCarousel();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            CarouselSlider(
              options: CarouselOptions(
                height: 200,
                autoPlay: true,
                autoPlayInterval: const Duration(seconds: 5),
                autoPlayAnimationDuration: const Duration(milliseconds: 800),
                autoPlayCurve: Curves.fastOutSlowIn,
                enlargeCenterPage: true,
                enlargeFactor: 0.2,
                viewportFraction: 0.9,
                onPageChanged: (index, reason) {
                  setState(() {
                    _currentImageIndex = index;
                  });
                },
              ),
              items: campusImages.map((campusImage) {
                return Builder(
                  builder: (BuildContext context) {
                    return Container(
                      width: MediaQuery.of(context).size.width,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Stack(
                        children: [
                          // WordPress Image with proper loading and error handling
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: campusImage.imageUrl.startsWith('http')
                                ? CachedNetworkImage(
                              imageUrl: campusImage.imageUrl,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                              placeholder: (context, url) => Container(
                                color: AppColors.primaryColor.withOpacity(0.1),
                                child: const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                              errorWidget: (context, url, error) {
                                print('❌ Error loading WordPress image: $url');
                                return _buildImageErrorState(campusImage.title);
                              },
                            )
                                : Image.asset(
                              campusImage.imageUrl,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                              errorBuilder: (context, error, stackTrace) {
                                return _buildImageErrorState(campusImage.title);
                              },
                            ),
                          ),

                          // Gradient overlay
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  Colors.black.withOpacity(0.7),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),

                          // Text content
                          Positioned(
                            bottom: 16,
                            left: 16,
                            right: 16,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  campusImage.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  campusImage.description,
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.9),
                                    fontSize: 14,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              }).toList(),
            ),

            // Indicator dots
            Positioned(
              bottom: 8,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: campusImages.asMap().entries.map((entry) {
                  return Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(
                        _currentImageIndex == entry.key ? 0.9 : 0.4,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageErrorState(String title) {
    return Container(
      color: AppColors.primaryColor.withOpacity(0.1),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.photo_library,
            color: AppColors.primaryColor,
            size: 50,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              color: AppColors.primaryColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCarousel() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 200,
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.photo_library,
              color: Colors.grey[400],
              size: 48,
            ),
            const SizedBox(height: 12),
            const Text(
              'No Campus Images',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Check back later for updates',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _refreshData,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('Refresh Images'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleSection(List<Schedule> todaySchedules, List<Schedule> upcomingSchedules) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Today's Schedule",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (todaySchedules.isNotEmpty)
                TextButton(
                  onPressed: () {
                    // Navigate to full schedule
                  },
                  child: Text(
                    'View All',
                    style: TextStyle(
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (todaySchedules.isEmpty)
          _buildEmptyState(
            icon: Icons.schedule_outlined,
            title: 'No classes for today',
            subtitle: 'Use your time wisely',
          )
        else if (upcomingSchedules.isEmpty)
          _buildEmptyState(
            icon: Icons.done_all_outlined,
            title: 'Classes completed for today',
            subtitle: 'Great job!',
          )
        else
          Column(
            children: upcomingSchedules
                .take(3)
                .map((schedule) => ScheduleCard(schedule: schedule))
                .toList(),
          ),
      ],
    );
  }

  Widget _buildNoticesSection(List<WordPressNotice> recentNotices) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Notices',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (recentNotices.isNotEmpty)
                TextButton(
                  onPressed: () {
                    // Navigate to all notices
                  },
                  child: Text(
                    'View All',
                    style: TextStyle(
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (recentNotices.isEmpty)
          _buildEmptyState(
            icon: Icons.notifications_outlined,
            title: 'No notices',
            subtitle: 'Check back later for updates',
          )
        else
          Column(
            children: recentNotices
                .map((notice) => NoticeCard(notice: notice))
                .toList(),
          ),
      ],
    );
  }

  Widget _buildCampusInfoSection(List<MealTime> mealTimes) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Campus Information',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 12),

        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.restaurant, color: AppColors.primaryColor),
                    const SizedBox(width: 12),
                    const Text(
                      'Mess Timings',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...mealTimes.asMap().entries.map((entry) {
                  final index = entry.key;
                  final meal = entry.value;
                  return Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            meal.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            meal.time,
                            style: TextStyle(
                              fontSize: 15,
                              color: AppColors.primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      if (index < mealTimes.length - 1)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(height: 1),
                        ),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.contact_phone, color: AppColors.primaryColor),
                    const SizedBox(width: 12),
                    const Text(
                      'Quick Contacts',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildContactItem('Admin Office', '+975-XX-XXXXXX'),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(height: 1),
                ),
                _buildContactItem('Library', '+975-XX-XXXXXX'),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(height: 1),
                ),
                _buildContactItem('Emergency', '119'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContactItem(String department, String number) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          department,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          number,
          style: TextStyle(
            fontSize: 14,
            color: AppColors.primaryColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(
              icon,
              color: Colors.grey[400],
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}