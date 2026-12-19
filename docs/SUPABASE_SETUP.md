# إعداد قاعدة بيانات مداد

## إنشاء مشروع Supabase
أنشئ مشروعاً مستقلاً باسم MEDAD. لا تستخدم مشروع WALAA أو مفاتيحه.

## تطبيق مخطط قاعدة البيانات
1. افتح مشروع Supabase ثم SQL Editor.
2. افتح الملف `supabase/migrations/0001_initial_schema.sql` في GitHub.
3. انسخ محتواه كاملاً إلى SQL Editor وشغّله.
4. تحقق من ظهور الجداول: profiles, guardian_student_links, courses, lessons, assignments, submissions, grades, announcements.

## إعداد الموقع
انسخ `.env.example` إلى `.env.local` في بيئة تشغيل Next.js، ثم أدخل رابط مشروع Supabase ومفتاح النشر (anon/publishable) من إعدادات API.

لا تضع مفتاح service_role في المتصفح أو GitHub، ولا ترسل أي مفتاح سري في المحادثة.

## حدود الأمان
حسابات الأستاذ والتلميذ وولي الأمر تبدأ بحالة pending. لا يمكن إنشاء مدير من التسجيل العام. يجب إنشاء أول مدير يدوياً من جلسة SQL موثوقة ثم إدارة الموافقات من لوحة المدير.

## الحالة
المخطط وملفات ربط Supabase محفوظة في GitHub، لكنها لا تصبح فعالة حتى تنشئ مشروع Supabase وتطبق SQL. واجهات تسجيل الدخول والتسجيل ولوحة الموافقات لم تُنفّذ بعد.
