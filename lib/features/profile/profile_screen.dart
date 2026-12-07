import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routing/app_router.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/primary_button.dart';
import '../../models/user_profile_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/menu_provider.dart';
import '../../providers/service_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _showEditProfileDialog(
    BuildContext context,
    WidgetRef ref,
    UserProfileModel user,
  ) async {
    final nameCtrl = TextEditingController(text: user.name);
    final phoneCtrl = TextEditingController(text: user.phone);
    final addrCtrl = TextEditingController(text: user.defaultAddress);
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profile'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  validator: AppValidators.fullName,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneCtrl,
                  validator: AppValidators.phone,
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: addrCtrl,
                  maxLines: 2,
                  decoration:
                      const InputDecoration(labelText: 'Default Address'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final ok = await ref.read(authProvider.notifier).updateProfile(
                    name: nameCtrl.text,
                    phone: phoneCtrl.text,
                    defaultAddress: addrCtrl.text,
                  );
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ok
                          ? 'Profile updated successfully.'
                          : (ref.read(authProvider).errorMessage ??
                              'Update failed.'),
                    ),
                  ),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _showSavedAddressesSheet(
    BuildContext context,
    WidgetRef ref,
    String uid,
  ) async {
    final repo = ref.read(customerRepositoryProvider);
    var addresses = await repo.loadSavedAddresses(uid);
    if (!context.mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          if (addresses.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(28),
              child: Text(
                'No saved addresses yet. Addresses used during checkout will appear here.',
                textAlign: TextAlign.center,
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            itemCount: addresses.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (_, idx) {
              final addr = addresses[idx];
              return ListTile(
                leading: const Icon(
                  Icons.location_on_outlined,
                  color: AppColors.deepBurgundy,
                ),
                title: Text(addr.label),
                subtitle: Text(addr.fullAddress),
                trailing: IconButton(
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.errorRed,
                  ),
                  onPressed: () async {
                    await repo.deleteAddress(uid, addr.id);
                    addresses = await repo.loadSavedAddresses(uid);
                    setSheetState(() {});
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showPolicyDialog(BuildContext context, String title, String content) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(content)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final user = auth.user;
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(title: const Text('My Profile')),
      body: user == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor:
                              AppColors.deepBurgundy.withValues(alpha: 0.12),
                          child: Text(
                            user.name.isNotEmpty
                                ? user.name[0].toUpperCase()
                                : 'F',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                              color: AppColors.deepBurgundy,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          user.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user.email,
                          style: const TextStyle(color: AppColors.mutedText),
                        ),
                        if (user.phone.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            user.phone,
                            style: const TextStyle(color: AppColors.mutedText),
                          ),
                        ],
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () =>
                              _showEditProfileDialog(context, ref, user),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Edit Profile'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.location_on_outlined,
                          color: AppColors.deepBurgundy,
                        ),
                        title: const Text('Saved Addresses'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _showSavedAddressesSheet(
                          context,
                          ref,
                          user.firebaseUid,
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(
                          Icons.receipt_long_outlined,
                          color: AppColors.deepBurgundy,
                        ),
                        title: const Text('My Orders'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push(AppRoutes.myOrders),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(
                          Icons.chat_outlined,
                          color: AppColors.whatsAppGreen,
                        ),
                        title: const Text('WhatsApp Support'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () async {
                          if (settings.whatsappNumber.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Restaurant WhatsApp number is not configured yet.',
                                ),
                              ),
                            );
                            return;
                          }
                          await ref
                              .read(whatsappServiceProvider)
                              .openSupportChat(
                                restaurantPhone: settings.whatsappNumber,
                                restaurantName: settings.restaurantName,
                              );
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(
                          Icons.privacy_tip_outlined,
                          color: AppColors.deepBurgundy,
                        ),
                        title: const Text('Privacy Policy'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _showPolicyDialog(
                          context,
                          'Privacy Policy',
                          settings.privacyPolicy,
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(
                          Icons.description_outlined,
                          color: AppColors.deepBurgundy,
                        ),
                        title: const Text('Terms and Conditions'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _showPolicyDialog(
                          context,
                          'Terms and Conditions',
                          settings.termsAndConditions,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'Logout',
                  icon: Icons.logout_rounded,
                  onPressed: () => ref.read(authProvider.notifier).signOut(),
                ),
                const SizedBox(height: 24),
              ],
            ),
    );
  }
}
