import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../screens/home_page.dart';
import '../screens/call_page.dart';
import '../screens/first_aid_page.dart';
import '../screens/profile_page.dart';
import '../screens/safety_feed_page.dart';
import '../theme/app_colors.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int currentIndex = 0;
  bool hasNewFeedPost = false;

  final pages = const [
    HomePage(),
    CallPage(),
    FirstAidPage(),
    ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    checkNewFeedPosts();
  }

  Future<void> checkNewFeedPosts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastSeenFeedAt = prefs.getString('last_seen_feed_at');

      final latestPosts = await Supabase.instance.client
          .from('alerts')
          .select('created_at')
          .order('created_at', ascending: false)
          .limit(1);

      if (latestPosts.isEmpty) {
        if (!mounted) return;
        setState(() {
          hasNewFeedPost = false;
        });
        return;
      }

      final latestPostTime = DateTime.parse(latestPosts.first['created_at']);

      if (lastSeenFeedAt == null) {
        if (!mounted) return;
        setState(() {
          hasNewFeedPost = true;
        });
        return;
      }

      final lastSeenTime = DateTime.parse(lastSeenFeedAt);

      if (!mounted) return;
      setState(() {
        hasNewFeedPost = latestPostTime.isAfter(lastSeenTime);
      });
    } catch (error) {
      debugPrint('Feed red dot check failed: $error');
    }
  }

  void changeTab(int index) {
    setState(() {
      currentIndex = index;
    });
  }

  Future<void> openSafetyFeed() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SafetyFeedPage(),
      ),
    );

    if (result == true) {
      setState(() {
        hasNewFeedPost = true;
      });
    }

    await checkNewFeedPosts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: pages[currentIndex],
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Stack(
        clipBehavior: Clip.none,
        children: [
          FloatingActionButton(
            backgroundColor: AppColors.sageGreen,
            elevation: 4,
            shape: const CircleBorder(),
            onPressed: openSafetyFeed,
            child: const Icon(
              Icons.article_outlined,
              color: AppColors.white,
              size: 28,
            ),
          ),
          if (hasNewFeedPost)
            Positioned(
              right: 2,
              top: 2,
              child: Container(
                width: 13,
                height: 13,
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.white,
                    width: 2,
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        color: AppColors.white,
        elevation: 12,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: SizedBox(
          height: 76,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_outlined,
                label: 'Home',
                index: 0,
                currentIndex: currentIndex,
                onTap: changeTab,
              ),
              _NavItem(
                icon: Icons.phone_outlined,
                label: 'Call',
                index: 1,
                currentIndex: currentIndex,
                onTap: changeTab,
              ),
              const SizedBox(width: 52),
              _NavItem(
                icon: Icons.medical_services_outlined,
                label: 'First Aid',
                index: 2,
                currentIndex: currentIndex,
                onTap: changeTab,
              ),
              _NavItem(
                icon: Icons.person_outline_rounded,
                label: 'Profile',
                index: 3,
                currentIndex: currentIndex,
                onTap: changeTab,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index;
  final int currentIndex;
  final Function(int) onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.index,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = index == currentIndex;

    return GestureDetector(
      onTap: () => onTap(index),
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isActive ? AppColors.sageGreen : AppColors.mutedGray,
              size: 25,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isActive ? AppColors.darkNavy : AppColors.mutedGray,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            Container(
              width: 18,
              height: 3,
              decoration: BoxDecoration(
                color: isActive ? AppColors.sageGreen : Colors.transparent,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}