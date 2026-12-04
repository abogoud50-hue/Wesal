import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/backend/backend_config.dart';

/// نقطة التهيئة الوحيدة قبل تشغيل التطبيق.
Future<void> bootstrap() async {
  if (backendEnabled) {
    await Supabase.initialize(url: kSupabaseUrl, anonKey: kSupabaseAnonKey);
  }
}
