# مصحف المدينة (QCF V2)

تُشغَّل من مجلد المشروع. التطبيق يعرض أميري ما لم تتوفر الخطوتان.

1. الخطوط (مرة على كل جهاز، لا تُرفع على Git):

       powershell -ExecutionPolicy Bypass -File tool\fetch_qcf_fonts.ps1

2. التخطيط (مرة واحدة، والناتج يُرفع على Git). نزّل بصيغة SQLite بحساب مجاني، وفك الضغط:
   - https://qul.tarteel.ai/resources/mushaf-layout/kfgqpc-v2-layout-1421h-print (CC BY 4.0)
   - https://qul.tarteel.ai/resources/quran-script/qpc-v2-glyph-word-by-word (شروط مصحف المجمع)

       flutter pub get
       dart run tool/build_qcf_layout.dart <layout.db> <words.db>

3. `flutter analyze` ثم `flutter test`.
