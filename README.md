# Kiss or Slap (Godot 4.3, Android, Offline)

لعبة كوميدية خيالية بين شخصيتين بالغتين وبموافقة متبادلة، بمنظور الشخص الأول.
الصفعات كرتونية وخفيفة (بدون إصابات أو دماء أو إذلال)، وردود الفعل مرحة ومبالغ فيها.

## طريقة اللعب
- اسحب بإصبعك على النصف الأيسر/الأيمن من الشاشة لتحريك اليد اليسرى/اليمنى (للأمام = اسحب للأعلى).
- **KISS**: قبلة فورية (اليدان تلمسان الخدين).
- **SLAP**: اضغط الزر ثم اسحب يداً للأمام بسرعة خلال 5 ثوانٍ. قوة الصفعة = سرعة السحب (خفيفة / متوسطة / قوية).
- مزاج الشخصية يتغير (Romantic / Playful / Teasing) ويحدد الاختيار الأنسب. الوصول إلى 100% = فوز بالجولة، والوصول إلى 0% = Game Over.
- كل القواعد والأرقام في `scripts/game_rules.gd`.

## الهيكل
`scripts/` main (سير اللعبة) - character (الشخصية والتعابير) - hand (اليدان) - game_ui - meter_bar - sfx (أصوات مولّدة برمجياً) - gfx - game_rules.

الشخصية واليدان والغرفة مجسمات مؤقتة مبنية بالكود (ملابس محتشمة). للاستبدال بنموذج GLB لاحقاً حافظ على دوال `character.gd` (`set_expression`, `react_slap`, `kiss_anim`).

## بناء APK عبر GitHub Actions
1. ارفع المشروع إلى مستودع GitHub (الفرع `main`).
2. تبويب **Actions** > `Android Build` > يعمل تلقائياً عند الـ push أو يدوياً (Run workflow).
3. بعد انتهائه نزّل الـ artifact `KissOrSlap-debug-apk`.
الـ APK يستخدم مفتاح debug مؤقتاً يُنشأ أثناء البناء، ولا توجد أسرار في الملفات. الصلاحيات: بدون إنترنت.

## من Termux
```
pkg install git gh
cd KissOrSlap
git init && git add . && git commit -m "Kiss or Slap v1"
git branch -M main
gh auth login
gh repo create KissOrSlap --private --source=. --push
gh workflow run "Android Build"
gh run watch
gh run download -n KissOrSlap-debug-apk
```
## اختبار على الحاسوب
افتح المشروع في Godot 4.3 وفعّل `Input Devices > Pointing > Emulate Touch From Mouse`.
