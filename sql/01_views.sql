-- =====================================================================
-- SCOT National Dialysis Registry — Dashboard READ-ONLY Views
-- نفّذها DBA على سكيما السجل. كلها قراءة فقط (SELECT) — لا تعدّل أي بيانات.
-- راجع أسماء الأعمدة/الجداول وعدّلها إذا اختلفت في بيئتكم.
-- =====================================================================

-- 1) الإجماليات (البطاقة الكبيرة)
CREATE OR REPLACE VIEW V_DASH_SUMMARY AS
SELECT
  (SELECT COUNT(*) FROM SUBJECT)                                     AS total_registered,
  (SELECT COUNT(*) FROM DIALYSIS WHERE DIALYSIS_END_DATE IS NULL)    AS active_dialysis,
  (SELECT COUNT(*) FROM KIDNEY_WAITLIST)                             AS waitlist
FROM dual;

-- 2) المرضى النشطون حسب القطاع
CREATE OR REPLACE VIEW V_DASH_BY_SECTOR AS
SELECT s.SECTOR_ID,
       s.SECTOR_NAME,
       COUNT(*) AS active_patients
FROM   DIALYSIS d
JOIN   ESTABLISHMENT e ON TO_CHAR(e.HOSPITAL_ID) = TO_CHAR(d.DIALYSIS_UNIT_ID)
LEFT   JOIN SCOT_SECTOR s ON s.SECTOR_ID = e.SECTOR_ID
WHERE  d.DIALYSIS_END_DATE IS NULL
GROUP  BY s.SECTOR_ID, s.SECTOR_NAME;

-- 3) الاستفسارات حسب الربع (من جدول طلبات الدعم/الاستفسارات)
--    عدّل اسم الجدول/العمود حسب مصدر الاستفسارات لديكم.
CREATE OR REPLACE VIEW V_DASH_INQUIRIES AS
SELECT TO_CHAR(CREATED_ON,'Q')       AS quarter,
       TO_CHAR(CREATED_ON,'MM')      AS month,
       COUNT(*)                      AS cnt
FROM   SUPPORT_REQUESTS
WHERE  EXTRACT(YEAR FROM CREATED_ON) = EXTRACT(YEAR FROM SYSDATE)
GROUP  BY TO_CHAR(CREATED_ON,'Q'), TO_CHAR(CREATED_ON,'MM');

-- 4) حالة مسارات الترحيل (جدول متابعة تنشئونه، أو يُعبّأ يدويًا)
--    مقترح جدول: MIGRATION_TRACKS(sector_key, sector_name, track_name,
--                 has_officer CHAR(1) Y/N, stage NUMBER 0..4, note VARCHAR2)
CREATE OR REPLACE VIEW V_DASH_TRACKS AS
SELECT sector_key, sector_name, track_name, has_officer, stage, note
FROM   MIGRATION_TRACKS
ORDER  BY sector_key, stage DESC;
