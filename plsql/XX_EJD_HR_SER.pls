CREATE OR REPLACE PACKAGE xx_ejd_hr_ser AUTHID CURRENT_USER AS
/* $Header: XX_EJD_HR_SER.pls 120.0.0 2015/03/01 $ */
/*#
 * Vacation balance service used by the MAF app (VACATIONS_DC data control)
 * on the Vacation Balance screen.
 * @rep:scope public
 * @rep:product PER
 * @rep:displayname HCM Mobile Vacation Balance
 * @rep:category BUSINESS_ENTITY PER_EMPLOYEE
 */

  /*#
   * Returns the net entitlement of the employee's vacation accrual plan
   * (accrual category V) on a date, through
   * PER_ACCRUAL_CALC_FUNCTIONS.GET_NET_ACCRUAL. Returns 0 when the employee
   * has no active assignment or is not enrolled in a vacation plan.
   * @param P_PERSON_ID Person ID
   * @param P_EFFECTIVE_DATE Calculation date, today when empty
   * @param P_BUSINESS_GROUP_ID Business group ID
   * @param P_LEAVE_ENTITLEMENT Net entitlement in days
   * @rep:scope public
   * @rep:lifecycle active
   * @rep:displayname Get Leave Entitlement
   */
  PROCEDURE get_leave_entitlement (
    p_person_id         IN  NUMBER,
    p_effective_date    IN  DATE,
    p_business_group_id IN  NUMBER,
    p_leave_entitlement OUT NUMBER
  );

END xx_ejd_hr_ser;
/
