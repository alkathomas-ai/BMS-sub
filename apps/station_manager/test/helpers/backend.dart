import 'package:bms_shared/bms_shared.dart';

/// Zero-latency mock backend signed in as Sneha (no scenario director).
BmsMockBackend snehaBackend() => BmsMockBackend(latency: Duration.zero)..currentUser = People.sneha;

/// Lets stream listeners and zero-delay futures run.
Future<void> flush() => Future<void>.delayed(const Duration(milliseconds: 20));
