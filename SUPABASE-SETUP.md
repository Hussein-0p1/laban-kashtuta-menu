# تشغيل لوحة إدارة المنيو

## الملفات
- `admin.html`: لوحة الإدارة.
- `supabase-config.js`: رابط Supabase ومفتاح Publishable المخصص للاستخدام في المتصفح.
- `supabase-setup.sql`: جدول المنتجات وسياسات RLS ومخزن الصور.

## إعداد Supabase
1. أنشئ مشروع Supabase.
2. من Project Settings → API انسخ Project URL وPublishable key وضعهما في `supabase-config.js`.
3. لا تستخدم `service_role` في الواجهة أو في مستودع GitHub؛ استخدم Publishable key فقط، واترك الحماية لسياسات RLS.
4. نفّذ `supabase-setup.sql` مرة واحدة من SQL Editor.

## حساب المدير
1. أنشئ المستخدم من Authentication → Users.
2. امنحه الدور `admin` في `app_metadata` عبر SQL، مع استبدال البريد:
```sql
UPDATE auth.users
SET raw_app_meta_data =
  COALESCE(raw_app_meta_data, '{}'::jsonb)
  || '{"role":"admin"}'::jsonb
WHERE email = 'YOUR-ADMIN-EMAIL';
```
3. عطّل التسجيل العام إذا كانت اللوحة مخصصة لمديرين ينشئهم صاحب المشروع فقط.

## صلاحيات الصور
- القراءة العامة مسموحة فقط لكائنات مخزن `menu-products`.
- رفع الصور وتعديلها وحذفها يتطلب حساباً مسجلاً يحمل `role=admin`.
- يقبل المخزن JPG وPNG وWEBP حتى 5MB.

## الاختبار قبل النشر
1. سجّل الدخول إلى `/admin.html`.
2. اختبر إضافة منتج وتعديل سعره وحذفه.
3. ارفع صورة وتأكد من ظهورها في المنيو العام دون تسجيل دخول.
4. اختبر إخفاء المنتج عند ضبط `is_available=false`.
5. اختبر الطلب إلى واتساب من هاتف حقيقي قبل الإطلاق التجاري.

ملاحظة: المنيو العام يستخدم بيانات Supabase عند نجاح الاتصال، ويحتفظ بالبيانات المحلية كخيار احتياطي عند تعذر الاتصال.
