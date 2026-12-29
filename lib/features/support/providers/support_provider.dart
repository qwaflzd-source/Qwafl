import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:razin_commerce_seller_flutter/features/profile/providers/profile_provider.dart';

final supportUserEmailProvider = Provider<String>((ref) {
  final profileAsync = ref.watch(profileDetailsServiceProvider);
  return profileAsync.value?.email ?? '';
});
