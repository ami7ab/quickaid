import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/app_colors.dart';

class PostAlertPage extends StatefulWidget {
  const PostAlertPage({super.key});

  @override
  State<PostAlertPage> createState() => _PostAlertPageState();
}

class _PostAlertPageState extends State<PostAlertPage> {
  final textController = TextEditingController();
  XFile? selectedImage;
  bool isUrgent = false;
  bool isPosting = false;

  @override
  void dispose() {
    textController.dispose();
    super.dispose();
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();

    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image == null) return;

    setState(() {
      selectedImage = image;
    });
  }

  Future<void> submitPost() async {
    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) return;

    final content = textController.text.trim();

    if (content.isEmpty && selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Write something or add a photo')),
      );
      return;
    }

    setState(() => isPosting = true);

    try {
      String? mediaUrl;

      if (selectedImage != null) {
        final bytes = await selectedImage!.readAsBytes();

        final filePath =
            '${user.id}/alert_${DateTime.now().millisecondsSinceEpoch}.jpg';

        await Supabase.instance.client.storage
            .from('alert-media')
            .uploadBinary(
          filePath,
          bytes,
          fileOptions: const FileOptions(
            upsert: true,
            contentType: 'image/jpeg',
          ),
        );

        mediaUrl = Supabase.instance.client.storage
            .from('alert-media')
            .getPublicUrl(filePath);
      }

      final metadata = user.userMetadata ?? {};

      await Supabase.instance.client.from('alerts').insert({
        'user_id': user.id,
        'user_name': metadata['full_name'] ?? 'QuickAid User',
        'user_avatar': metadata['avatar_url'],
        'user_phone': metadata['phone'],
        'content': content,
        'media_url': mediaUrl,
        'is_urgent': isUrgent,
      });

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Post failed: $error')),
      );
    } finally {
      if (mounted) setState(() => isPosting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final metadata = user?.userMetadata ?? {};
    final avatarUrl = metadata['avatar_url'];
    final name = metadata['full_name'] ?? 'Help';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.darkNavy,
                    size: 28,
                  ),
                ),
                const Expanded(
                  child: Center(
                    child: Text(
                      'Post Alert',
                      style: TextStyle(
                        color: AppColors.darkNavy,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: isPosting ? null : submitPost,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5F8D83),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: isPosting
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Text(
                    'Post',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                CircleAvatar(
                  radius: 23,
                  backgroundColor: const Color(0xFFE9E9E9),
                  backgroundImage:
                  avatarUrl != null ? NetworkImage(avatarUrl) : null,
                  child: avatarUrl == null
                      ? const Icon(Icons.person, color: AppColors.mutedGray)
                      : null,
                ),
                const SizedBox(width: 12),
                Text(
                  name,
                  style: const TextStyle(
                    color: AppColors.darkNavy,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            TextField(
              controller: textController,
              maxLines: 6,
              decoration: const InputDecoration(
                hintText: 'What safety alert do you want to share?',
                border: InputBorder.none,
                hintStyle: TextStyle(
                  color: AppColors.mutedGray,
                  fontSize: 18,
                ),
              ),
            ),
            if (selectedImage != null) ...[
              const SizedBox(height: 18),
              Stack(
                children: [
                  FutureBuilder(
                    future: selectedImage!.readAsBytes(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const SizedBox(
                          height: 160,
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      return ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Image.memory(
                          snapshot.data!,
                          width: double.infinity,
                          height: 180,
                          fit: BoxFit.cover,
                        ),
                      );
                    },
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedImage = null;
                        });
                      },
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.45),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 22),
            Row(
              children: [
                _OptionPill(
                  icon: Icons.image_outlined,
                  label: 'PHOTO',
                  active: selectedImage != null,
                  onTap: pickImage,
                ),
                const SizedBox(width: 12),
                _OptionPill(
                  icon: Icons.warning_amber_rounded,
                  label: 'URGENT',
                  active: isUrgent,
                  onTap: () {
                    setState(() {
                      isUrgent = !isUrgent;
                    });
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _OptionPill({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFE4F3EF) : const Color(0xFFF6F7F8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? const Color(0xFF5F8D83) : const Color(0xFFE1E5E8),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: active ? const Color(0xFF5F8D83) : AppColors.darkNavy,
              size: 18,
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                color: active ? const Color(0xFF5F8D83) : AppColors.darkNavy,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.7,
              ),
            ),
          ],
        ),
      ),
    );
  }
}