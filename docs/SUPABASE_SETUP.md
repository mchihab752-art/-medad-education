# إعداد قاعدة بيانات مداد

## مشروع Supabase المعتمد
- الاسم: MEDAD
- المنطقة: Frankfurt (eu-central-1)
- Project Ref: `zksvzyhsxaafsdqfhwrb`
- Project URL: `https://zksvzyhsxaafsdqfhwrb.supabase.co`

## ملفات قاعدة البيانات
تم تطبيق ملفات الترحيل التالية على مشروع MEDAD:
1. `supabase/migrations/0001_initial_schema.sql` — الجداول الأساسية وسياسات RLS.
2. `supabase/migrations/0002_security_hardening.sql` — تقييد تنفيذ دوال الصلاحيات، وحماية تصحيح العلامات، وفهارس.
3. `supabase/migrations/0003_auth_profile_trigger.sql` — إنشاء ملف مستخدم pending تلقائياً عند التسجيل في Supabase Auth.

## ربط تطبيق Next.js
أنشئ ملف `.env.local` محلياً اعتماداً على `.env.example`، ثم أدخل:
- `NEXT_PUBLIC_SUPABASE_URL`: رابط المشروع أعلاه.
- `NEXT_PUBLIC_SUPABASE_ANON_KEY`: مفتاح publishable الحالي من إعدادات Supabase API Keys.

لا تضع مفاتيح الخدمة السرية `service_role` أو `sb_secret_*` في المتصفح أو GitHub. لا تحفظ أي مفتاح حقيقي داخل المستودع.

## تدفق التسجيل والموافقة
- صفحات `/register` و`/login` جاهزة مبدئياً.
- عند التسجيل ينشئ trigger ملفاً في `profiles` بدور مسموح وحالة `pending`.
- لا يستطيع التسجيل العام إنشاء حساب مدير.
- صفحة `/pending` تعرض انتظار موافقة الإدارة.
- لم تُنفّذ بعد لوحة المدير لتفعيل الحسابات، ولا تدفق استعادة كلمة المرور، ولا middleware لحماية المسارات؛ لذلك هذه الصفحات لا تمثل إطلاقاً إنتاجياً كاملاً.

## فحص الأمان
كل الجداول الأساسية الثمانية عليها RLS. أُضيف تقييد لدوال SECURITY DEFINER حتى لا ينفذها مستخدم anon، وحماية إضافية تمنع الأستاذ من تصحيح تسليمات لا تتبع واجباته. ما زالت هناك تحذيرات أداء من Supabase Advisor حول بعض سياسات RLS؛ راجعها قبل الإطلاق العام.
