import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routing/app_router.dart';
import '../../core/utils/app_exceptions.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/map_preview_card.dart';
import '../../core/widgets/primary_button.dart';
import '../../models/user_profile_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/service_providers.dart';

class DeliveryAddressScreen extends ConsumerStatefulWidget {
  const DeliveryAddressScreen({super.key});

  @override
  ConsumerState<DeliveryAddressScreen> createState() =>
      _DeliveryAddressScreenState();
}

class _DeliveryAddressScreenState extends ConsumerState<DeliveryAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _houseCtrl = TextEditingController();
  final _streetCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _fullAddressCtrl = TextEditingController();

  double? _latitude;
  double? _longitude;
  bool _locating = false;
  List<DeliveryAddressModel> _savedAddresses = [];

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    final draft = ref.read(cartProvider).addressDraft;

    _nameCtrl.text = draft?.customerName.isNotEmpty == true
        ? draft!.customerName
        : (user?.name ?? '');
    _phoneCtrl.text =
        draft?.phone.isNotEmpty == true ? draft!.phone : (user?.phone ?? '');
    _houseCtrl.text = draft?.houseNo ?? '';
    _streetCtrl.text = draft?.street ?? '';
    _areaCtrl.text = draft?.area ?? '';
    _cityCtrl.text = draft?.city ?? '';
    _fullAddressCtrl.text = draft?.fullAddress.isNotEmpty == true
        ? draft!.fullAddress
        : (user?.defaultAddress ?? '');
    _latitude = draft?.latitude;
    _longitude = draft?.longitude;

    _loadSavedAddresses();
  }

  Future<void> _loadSavedAddresses() async {
    final uid = ref.read(authProvider).user?.firebaseUid;
    if (uid == null || uid.isEmpty) return;
    final list =
        await ref.read(customerRepositoryProvider).loadSavedAddresses(uid);
    if (mounted) {
      setState(() => _savedAddresses = list);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _houseCtrl.dispose();
    _streetCtrl.dispose();
    _areaCtrl.dispose();
    _cityCtrl.dispose();
    _fullAddressCtrl.dispose();
    super.dispose();
  }

  void _syncFullAddressFromParts() {
    final parts = [
      _houseCtrl.text.trim(),
      _streetCtrl.text.trim(),
      _areaCtrl.text.trim(),
      _cityCtrl.text.trim(),
    ].where((p) => p.isNotEmpty).toList();
    if (parts.isNotEmpty) {
      _fullAddressCtrl.text = parts.join(', ');
    }
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _locating = true);
    try {
      final result =
          await ref.read(locationServiceProvider).getCurrentLocation();
      if (!mounted) return;
      setState(() {
        _latitude = result.latitude;
        _longitude = result.longitude;
        if (result.street.isNotEmpty) _streetCtrl.text = result.street;
        if (result.area.isNotEmpty) _areaCtrl.text = result.area;
        if (result.city.isNotEmpty) _cityCtrl.text = result.city;
        if (_fullAddressCtrl.text.trim().isEmpty ||
            result.formattedAddress.isNotEmpty) {
          _fullAddressCtrl.text = result.formattedAddress;
        }
        _locating = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Current location captured. You can refine house/street details below.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _locating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ErrorMapper.toUserMessage(e)),
          backgroundColor: AppColors.warningAmber,
        ),
      );
    }
  }

  Future<void> _confirmAndContinue() async {
    if (!_formKey.currentState!.validate()) return;

    final fullAddress = _fullAddressCtrl.text.trim();
    final draft = CheckoutAddressDraft(
      customerName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      houseNo: _houseCtrl.text.trim(),
      street: _streetCtrl.text.trim(),
      area: _areaCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      fullAddress: fullAddress,
      latitude: _latitude,
      longitude: _longitude,
    );

    ref.read(cartProvider.notifier).setAddressDraft(draft);

    final uid = ref.read(authProvider).user?.firebaseUid;
    if (uid != null && uid.isNotEmpty) {
      await ref.read(customerRepositoryProvider).saveAddress(
            uid,
            DeliveryAddressModel(
              id: const Uuid().v4(),
              label: _areaCtrl.text.trim().isNotEmpty
                  ? _areaCtrl.text.trim()
                  : 'Delivery Address',
              houseNo: draft.houseNo,
              street: draft.street,
              area: draft.area,
              city: draft.city,
              fullAddress: fullAddress,
              latitude: _latitude,
              longitude: _longitude,
            ),
          );
    }

    if (!mounted) return;
    context.push(AppRoutes.orderConfirmation);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(title: const Text('Delivery Address')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MapPreviewCard(
                  latitude: _latitude,
                  longitude: _longitude,
                  addressText: _fullAddressCtrl.text.trim(),
                  onOpenMap: (_latitude != null && _longitude != null)
                      ? () => ref.read(whatsappServiceProvider).openGoogleMaps(
                            latitude: _latitude,
                            longitude: _longitude,
                          )
                      : null,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _locating ? null : _useCurrentLocation,
                    icon: _locating
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.deepBurgundy,
                            ),
                          )
                        : const Icon(Icons.my_location_rounded),
                    label: Text(
                      _locating
                          ? 'Fetching GPS Location...'
                          : 'Use Current Location',
                    ),
                  ),
                ),
                if (_savedAddresses.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Saved Addresses',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 42,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _savedAddresses.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, idx) {
                        final addr = _savedAddresses[idx];
                        return ActionChip(
                          avatar: const Icon(
                            Icons.bookmark_outline_rounded,
                            size: 16,
                          ),
                          label: Text(addr.label),
                          onPressed: () {
                            setState(() {
                              _houseCtrl.text = addr.houseNo;
                              _streetCtrl.text = addr.street;
                              _areaCtrl.text = addr.area;
                              _cityCtrl.text = addr.city;
                              _fullAddressCtrl.text = addr.fullAddress;
                              _latitude = addr.latitude;
                              _longitude = addr.longitude;
                            });
                          },
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                const Text(
                  'Receiver & Address Details',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameCtrl,
                  validator: AppValidators.fullName,
                  decoration: const InputDecoration(
                    labelText: 'Customer Name',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  validator: AppValidators.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    hintText: '03XXXXXXXXX',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _houseCtrl,
                        onChanged: (_) => _syncFullAddressFromParts(),
                        decoration: const InputDecoration(
                          labelText: 'House / Flat No.',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _streetCtrl,
                        onChanged: (_) => _syncFullAddressFromParts(),
                        decoration: const InputDecoration(
                          labelText: 'Street / Lane',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _areaCtrl,
                        onChanged: (_) => _syncFullAddressFromParts(),
                        decoration: const InputDecoration(
                          labelText: 'Area / Sector',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _cityCtrl,
                        onChanged: (_) => _syncFullAddressFromParts(),
                        decoration: const InputDecoration(
                          labelText: 'City',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _fullAddressCtrl,
                  maxLines: 2,
                  validator: (v) => AppValidators.requiredField(
                    v,
                    fieldName: 'Complete delivery address',
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Complete Delivery Address',
                    hintText: 'House 10, Street 5, Sector / Area, City',
                    prefixIcon: Icon(Icons.home_outlined),
                  ),
                ),
                const SizedBox(height: 22),
                PrimaryButton(
                  label: 'Continue to Confirmation',
                  onPressed: _confirmAndContinue,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
