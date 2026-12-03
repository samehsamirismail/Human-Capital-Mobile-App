CREATE OR REPLACE PACKAGE BODY xx_ejd_hr_absence_hstry AS
/* $Header: XX_EJD_HR_ABSENCE_HSTRY.plb 120.0.0 2015/03/01 $ */

  PROCEDURE get_absence_history (
    p_business_group_id IN  NUMBER,
    p_person_id         IN  NUMBER,
    p_absence_array     OUT absence_tbl
  ) IS
  BEGIN
    SELECT NVL(paa.date_start, paa.date_projected_start),
           NVL(paa.date_end, paa.date_projected_end),
           SUBSTR(paat.name, 1, 20),
           paat.absence_attendance_type_id,
           SUBSTR(NVL(cat.meaning, paat.absence_category), 1, 20),
           SUBSTR(paat.absence_category, 1, 20),
           paa.absence_hours,
           SUBSTR(INITCAP(NVL(paa.attribute1, 'APPROVED')), 1, 20),
           SUBSTR(NVL(paa.attribute1, 'APPROVED'), 1, 20),
           CASE WHEN paa.date_start IS NULL THEN 'Planned' ELSE 'Confirmed' END,
           CASE WHEN paa.date_start IS NULL THEN 'PLANNED' ELSE 'CONFIRMED' END,
           NULL,                                   -- supporting_documents
           NULL, NULL, NULL, NULL,                 -- icons, set by the app
           paa.absence_attendance_id,
           NULL,                                   -- transaction_id (SSHR only)
           NULL,                                   -- supportingdockey
           paa.absence_days,
           SUBSTR(ppf.full_name, 1, 100)
      BULK COLLECT INTO p_absence_array
      FROM per_absence_attendances      paa,
           per_absence_attendance_types paat,
           per_all_people_f             ppf,
           hr_lookups                   cat
     WHERE paa.person_id = p_person_id
       AND paa.business_group_id = p_business_group_id
       AND paat.absence_attendance_type_id = paa.absence_attendance_type_id
       AND ppf.person_id = paa.person_id
       AND TRUNC(SYSDATE) BETWEEN ppf.effective_start_date AND ppf.effective_end_date
       AND cat.lookup_type (+) = 'ABSENCE_CATEGORY'
       AND cat.lookup_code (+) = paat.absence_category
     ORDER BY NVL(paa.date_start, paa.date_projected_start) DESC;
  END get_absence_history;

END xx_ejd_hr_absence_hstry;
/
