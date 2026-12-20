# بناء اللوحة في Power BI (بنفس هوية SCOT)

## 1) الثيم
Power BI Desktop → View → Themes → **Browse for themes** → اختاري `scot-theme.json`.
(يضبط ألوان التيل والخلفية الداكنة والحدود الخضراء.)

## 2) ربط البيانات (Oracle)
Home → Get Data → **Oracle database** → Server = خادم قاعدة السجل.
اختاري الـ Views الجاهزة (قراءة فقط):
- `V_DASH_SUMMARY`  → الإجماليات (البطاقات الكبيرة)
- `V_DASH_BY_SECTOR` → المرضى حسب القطاع
- `V_DASH_INQUIRIES` → الاستفسارات حسب الربع
- `V_DASH_TRACKS`   → حالة مسارات الترحيل
> وضع الاتصال: **DirectQuery** (لايف) أو **Import + تحديث مجدول** عبر Gateway.

## 3) الـ Visuals (كل جزء ويش يقابله)
| جزء اللوحة | Visual في Power BI | الحقول |
|---|---|---|
| 24,179 إجمالي المسجّلين | **Card** | V_DASH_SUMMARY[total_registered] |
| غسيل/فشل نشط · الانتظار | **Card** ×2 | active_dialysis / waitlist |
| المرضى حسب القطاع | **Bar chart (أفقي)** | SECTOR_NAME × active_patients |
| الاستفسارات حسب الربع | **Clustered column** | quarter × cnt |
| حالة المسارات (كروت القطاعات) | **Matrix** أو **Cards متعددة** | sector_name, has_officer, stage, note |
| شريط المراحل | **Stacked bar** أو مؤشرات | COUNT per stage |

## 4) التفاعل (الكروت كفلاتر)
استخدمي **Slicer** على `sector_name`، أو فعّلي **Cross-filtering** بين Visual القطاعات وبقية الصفحة (Format → Edit interactions). الضغط على قطاع يصفّي الباقي تلقائيًا.

## 5) الفلاتر العلوية
Slicers: السنة (الفترة)، القطاع، نوع الغسيل.

## 6) اللوجو والعنوان
أضيفي شعار المركز (Insert → Image)، والعنوان نص: «تحديث بيانات السجل الوطني لمرضى الفشل العضوي»، والفوتر: www.scot.gov.sa.

## 7) النشر والتحديث اللايف
Publish → Power BI Service → ثبّتي **On-premises Data Gateway** على خادم داخلي يوصل Oracle → اضبطي **Scheduled refresh** (أو DirectQuery للّحظي).
> أمنيًا: قراءة فقط، وداخل الشبكة، وصلاحيات على مستوى الصف إن لزم.
