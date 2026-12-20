-- =====================================================================
-- ORDS REST endpoints فوق الـ Views (قراءة فقط, GET فقط)
-- يُرجِع JSON جاهز للوحة. نفّذه بنفس سكيما الـ Views.
-- الرابط الناتج: https://registry.scot.gov.sa/ords/<schema>/dash/summary
-- =====================================================================
BEGIN
  -- فعّل REST للسكيما إن لم يكن مفعّلًا (مرة واحدة)
  -- ORDS.ENABLE_SCHEMA(p_enabled => TRUE, p_schema => 'ASCOT_DEV1', p_url_mapping_pattern => 'scot_dev1');

  ORDS.DEFINE_MODULE(p_module_name => 'dash', p_base_path => '/dash/');

  -- نقطة واحدة تُرجِع كل ملخص اللوحة ككائن JSON
  ORDS.DEFINE_TEMPLATE(p_module_name => 'dash', p_pattern => 'summary');
  ORDS.DEFINE_HANDLER(
    p_module_name => 'dash',
    p_pattern     => 'summary',
    p_method      => 'GET',
    p_source_type => ORDS.source_type_query_one_row,
    p_source      => q'[
      SELECT JSON_OBJECT(
        'total'   VALUE TO_CHAR((SELECT total_registered FROM V_DASH_SUMMARY), 'FM999,999'),
        'active'  VALUE (SELECT active_dialysis FROM V_DASH_SUMMARY),
        'waitlist'VALUE (SELECT waitlist FROM V_DASH_SUMMARY),
        'sectors' VALUE (
            SELECT JSON_ARRAYAGG(JSON_OBJECT('name' VALUE SECTOR_NAME, 'active' VALUE active_patients))
            FROM V_DASH_BY_SECTOR)
      ) AS data FROM dual
    ]');

  COMMIT;
END;
/
-- ملاحظة: احمِ الوحدة بصلاحية (OAuth2 / الدور الحالي للمنصة) — لا تتركها عامة.
-- ORDS.DEFINE_PRIVILEGE + ORDS.CREATE_ROLE حسب سياسة الوصول لديكم.
