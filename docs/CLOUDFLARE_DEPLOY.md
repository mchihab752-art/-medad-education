# نشر منصة مداد على Cloudflare Workers

يستخدم هذا المستودع Cloudflare Workers مع OpenNext لتشغيل تطبيق Next.js بخدمات الخادم، وليس Pages static export.

## إعداد GitHub Actions

من GitHub افتح المستودع ثم:
Settings → Secrets and variables → Actions → New repository secret

أضف هذه الأسرار الثلاثة:

- `CLOUDFLARE_API_TOKEN`: رمز Cloudflare API جديد بصلاحية Account / Workers Scripts / Edit، ومقيّد بحساب Cloudflare الذي يستضيف مداد. لا ترسله في المحادثات ولا تضعه في ملفات المستودع.
- `NEXT_PUBLIC_SUPABASE_URL`: رابط مشروع Supabase الخاص بمداد: `https://zksvzyhsxaafsdqfhwrb.supabase.co`.
- `NEXT_PUBLIC_SUPABASE_ANON_KEY`: مفتاح Supabase publishable/anon العام الخاص بمشروع مداد. لا تستخدم service_role أو أي مفتاح secret.

معرّف Cloudflare Account المستخدم في Workflow موجود في الملف نفسه. اسم Worker المستهدف هو `medad-platform` وهو منفصل عن أي Worker قديم.

## تشغيل النشر

بعد إضافة الأسرار، افتح:
GitHub → Actions → Deploy MEDAD to Cloudflare Workers → Run workflow.

يتم التثبيت والبناء ثم النشر. أي تعديل لاحق يحتاج إلى تشغيل workflow يدوياً إلى أن نقرر تفعيل النشر التلقائي.

## ملفات إعداد النشر

- `wrangler.jsonc`: إعداد Worker والملفات الثابتة.
- `open-next.config.ts`: إعداد OpenNext.
- `.github/workflows/deploy-cloudflare.yml`: Workflow للنشر.
- `package.json`: إصدارات Next.js وReact وOpenNext وWrangler وأوامر النشر.

## الأمان

لا تضف `service_role` أو `sb_secret_*` إلى `NEXT_PUBLIC_*` أو إلى المستودع. لا تشارك Cloudflare API Token. إعدادات RLS في Supabase تبقى خط الدفاع الأساسي لبيانات المستخدمين.
