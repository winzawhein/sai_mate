import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/subscription_repository.dart';
import '../shop_controller.dart';

enum BillingConfigTab { plans, paymentAccounts }

final subscriptionRepositoryProvider = Provider((ref) {
  ref.watch(signedInUserProvider);
  return SubscriptionRepository(Supabase.instance.client);
});
final subscriptionOverviewProvider = FutureProvider(
  (ref) => ref.watch(subscriptionRepositoryProvider).load(),
);

// Each tab owns its async state. Rows from one schema are never rendered as the other.
final billingConfigProvider = FutureProvider.autoDispose
    .family<List<BillingRow>, BillingConfigTab>(
      (ref, tab) => ref
          .watch(subscriptionRepositoryProvider)
          .config(tab == BillingConfigTab.plans),
    );
