/// أدخل بيانات مشروعك هنا. إن تُركت فارغة يعمل التطبيق ببيانات تجريبية.
/// Supabase → Project Settings → API (الرابط + مفتاح anon العام).
const String kSupabaseUrl = 'https://gnggqsluehfkhcmgftwg.supabase.co';
const String kSupabaseAnonKey =
    'sb_publishable_SlLTWL0e8_YMViaQ-kbHTg_MJrBmyN2';

/// رابط Cloudflare Worker الخاص برفع الصور إلى R2.
const String kUploadUrl = '';

bool get backendEnabled => kSupabaseUrl.isNotEmpty && kSupabaseAnonKey.isNotEmpty;
