CREATE OR REPLACE PACKAGE BODY xx_ejd_hr_ser AS
/* $Header: XX_EJD_HR_SER.plb 120.0.0 2015/03/01 $ */

  PROCEDURE get_leave_entitlement (
    p_person_id         IN  NUMBER,
    p_effective_date    IN  DATE,
    p_business_group_id IN  NUMBER,
    p_leave_entitlement OUT NUMBER
  ) IS
    l_date             DATE := TRUNC(NVL(p_effective_date, SYSDATE));
    l_assignment_id    NUMBER;
    l_payroll_id       NUMBER;
    l_plan_id          NUMBER;
    l_start_date       DATE;
    l_end_date         DATE;
    l_accrual_end_date DATE;
    l_accrual          NUMBER;
  BEGIN
    p_leave_entitlement := 0;

    SELECT paf.assignment_id, paf.payroll_id
      INTO l_assignment_id, l_payroll_id
      FROM per_all_assignments_f paf
     WHERE paf.person_id = p_person_id
       AND paf.business_group_id = p_business_group_id
       AND paf.primary_flag = 'Y'
       AND paf.assignment_type = 'E'
       AND l_date BETWEEN paf.effective_start_date AND paf.effective_end_date;

    -- Vacation accrual plan the assignment is enrolled in, through its element entry.
    SELECT pap.accrual_plan_id
      INTO l_plan_id
      FROM pay_accrual_plans     pap,
           pay_element_links_f   pel,
           pay_element_entries_f pee
     WHERE pee.assignment_id = l_assignment_id
       AND l_date BETWEEN pee.effective_start_date AND pee.effective_end_date
       AND pel.element_link_id = pee.element_link_id
       AND l_date BETWEEN pel.effective_start_date AND pel.effective_end_date
       AND pap.accrual_plan_element_type_id = pel.element_type_id
       AND pap.accrual_category = 'V'
       AND ROWNUM = 1;

    per_accrual_calc_functions.get_net_accrual (
      p_assignment_id          => l_assignment_id,
      p_plan_id                => l_plan_id,
      p_payroll_id             => l_payroll_id,
      p_business_group_id      => p_business_group_id,
      p_assignment_action_id   => -1,
      p_calculation_date       => l_date,
      p_accrual_start_date     => NULL,
      p_accrual_latest_balance => NULL,
      p_calling_point          => 'FRM',
      p_start_date             => l_start_date,
      p_end_date               => l_end_date,
      p_accrual_end_date       => l_accrual_end_date,
      p_accrual                => l_accrual,
      p_net_entitlement        => p_leave_entitlement);

    p_leave_entitlement := NVL(p_leave_entitlement, 0);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      p_leave_entitlement := 0;
  END get_leave_entitlement;

END xx_ejd_hr_ser;
/
