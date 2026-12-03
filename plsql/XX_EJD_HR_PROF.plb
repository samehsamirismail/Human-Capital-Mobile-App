CREATE OR REPLACE PACKAGE BODY xx_ejd_hr_prof AS
/* $Header: XX_EJD_HR_PROF.plb 120.0.0 2015/03/01 $ */

  PROCEDURE get_user_profile (
    login_name       IN  VARCHAR2,
    p_person_id      OUT NUMBER,
    user_name        OUT VARCHAR2,
    employee_number  OUT VARCHAR2,
    email_address    OUT VARCHAR2,
    position         OUT VARCHAR2,
    emp_organization OUT VARCHAR2,
    phone_number     OUT VARCHAR2,
    attribute1       OUT VARCHAR2,
    attribute2       OUT VARCHAR2,
    attribute3       OUT VARCHAR2,
    attribute4       OUT VARCHAR2
  ) IS
    l_today DATE := TRUNC(SYSDATE);
  BEGIN
    SELECT ppf.person_id,
           fu.user_name,
           ppf.employee_number,
           NVL(ppf.email_address, fu.email_address),
           pos.name,
           hou.name,
           (SELECT ph.phone_number
              FROM per_phones ph
             WHERE ph.parent_id = ppf.person_id
               AND ph.parent_table = 'PER_ALL_PEOPLE_F'
               AND ph.phone_type = 'W1'
               AND l_today BETWEEN ph.date_from AND NVL(ph.date_to, l_today)
               AND ROWNUM = 1),
           TO_CHAR(ppf.business_group_id),
           ppf.full_name,
           pj.name,
           sup.full_name
      INTO p_person_id,
           user_name,
           employee_number,
           email_address,
           position,
           emp_organization,
           phone_number,
           attribute1,
           attribute2,
           attribute3,
           attribute4
      FROM fnd_user                  fu,
           per_all_people_f          ppf,
           per_all_assignments_f     paf,
           hr_all_organization_units hou,
           hr_all_positions_f        pos,
           per_jobs                  pj,
           per_all_people_f          sup
     WHERE fu.user_name = UPPER(login_name)
       AND l_today BETWEEN fu.start_date AND NVL(fu.end_date, l_today)
       AND ppf.person_id = fu.employee_id
       AND l_today BETWEEN ppf.effective_start_date AND ppf.effective_end_date
       AND paf.person_id = ppf.person_id
       AND paf.primary_flag = 'Y'
       AND paf.assignment_type = 'E'
       AND l_today BETWEEN paf.effective_start_date AND paf.effective_end_date
       AND hou.organization_id (+) = paf.organization_id
       AND pos.position_id (+) = paf.position_id
       AND l_today BETWEEN pos.effective_start_date (+) AND pos.effective_end_date (+)
       AND pj.job_id (+) = paf.job_id
       AND sup.person_id (+) = paf.supervisor_id
       AND l_today BETWEEN sup.effective_start_date (+) AND sup.effective_end_date (+);
  EXCEPTION
    -- The app treats an empty P_PERSON_ID as "no employee record".
    WHEN NO_DATA_FOUND THEN
      p_person_id := NULL;
  END get_user_profile;

END xx_ejd_hr_prof;
/
