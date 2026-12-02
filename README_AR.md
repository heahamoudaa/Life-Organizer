# Life Organizer

تطبيق Android لتنظيم الأفكار والمهام والعادات. المشروع مُجهز ليُرفع على GitHub ويُبنى APK عبر GitHub Actions.

## مهم قبل الاستخدام
- التطبيق يحفظ العناصر محلياً على الهاتف حالياً.
- تحليل AI الحقيقي لا يعمل إلا بعد إعداد Supabase Edge Function ومفتاح Gemini.
- شاشة الحساب حالياً توضيحية؛ تسجيل الدخول والمزامنة السحابية لم يتم تفعيلهما بعد.
- Google Calendar مُخطط للتطوير القادم وليس مفعلاً في هذه النسخة.
- التذكيرات المجدولة لم تُفعّل بعد؛ تم تجهيز حزمة الإشعارات فقط.

## بناء APK
1. ارفع محتويات هذا المجلد إلى مستودع GitHub جديد.
2. افتح تبويب Actions.
3. اختر `Build Life Organizer APK`.
4. اضغط `Run workflow`.
5. بعد نجاح العملية افتح نتيجة التشغيل وانزل إلى Artifacts.
6. نزّل `Life-Organizer-APK` واستخرج ملف APK وثبّته على هاتف Android.

## إعداد AI (اختياري حالياً)
1. أنشئ مشروعاً في Supabase.
2. من SQL Editor شغّل محتوى `supabase/schema.sql` عند الحاجة للمزامنة مستقبلاً.
3. ثبّت Supabase CLI أو استخدم محرر الدوال في لوحة Supabase، وأنشئ Edge Function باسم `organize-thought` بمحتوى `supabase/functions/organize-thought/index.ts`. عند النشر عبر CLI استخدم `supabase functions deploy organize-thought --no-verify-jwt` لأن استدعاء النسخة الأولية لا يرسل جلسة مستخدم.
4. أضف Secret باسم `GEMINI_API_KEY` في إعدادات Edge Functions.
5. انسخ رابط الدالة.
6. في GitHub افتح Settings > Secrets and variables > Actions وأضف:
   - `AI_FUNCTION_URL` = رابط الدالة
   - `SUPABASE_URL` = رابط مشروع Supabase (اختياري حالياً)
   - `SUPABASE_ANON_KEY` = المفتاح العام anon (اختياري حالياً)
7. أعد تشغيل GitHub Action.

لا تضع مفتاح Gemini داخل ملفات Flutter أو GitHub repository.

## ملاحظات النسخة الحالية
هذه نسخة تأسيسية قابلة للبناء وليست المنتج النهائي. لا تدّعي تفعيل تسجيل الحساب أو مزامنة البيانات أو Google Calendar أو جدولة التنبيهات قبل تنفيذ مراحلها التالية.
