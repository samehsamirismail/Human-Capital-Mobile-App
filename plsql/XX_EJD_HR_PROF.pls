CREATE OR REPLACE PACKAGE xx_ejd_hr_prof AUTHID CURRENT_USER AS
/* $Header: XX_EJD_HR_PROF.pls 120.0.0 2015/03/01 $ */
/*#
 * Employee profile service used by the MAF app (PROFILE_DC data control)
 * right after sign-in. The app keeps P_PERSON_ID and ATTRIBUTE1 (the
 * business group ID) in page flow scope and sends them to the vacation
 * balance and absence history services.
 * @rep:scope public
 * @rep:product PER
 * @rep:displayname HCM Mobile Employee Profile
 * @rep:category BUSINESS_ENTITY PER_EMPLOYEE
 */

  /*#
   * Returns the profile of the employee linked to an EBS user.
   * ATTRIBUTE1 is the business group ID, ATTRIBUTE2 the full name,
   * ATTRIBUTE3 the job and ATTRIBUTE4 the supervisor's name.
   * All outputs are empty when the user has no active employee record.
   * @param LOGIN_NAME EBS user name
   * @param P_PERSON_ID Person ID
   * @param USER_NAME EBS user name in upper case
   * @param EMPLOYEE_NUMBER Employee number
   * @param EMAIL_ADDRESS Email address
   * @param POSITION Position name
   * @param EMP_ORGANIZATION Department name
   * @param PHONE_NUMBER Work phone
   * @param ATTRIBUTE1 Business group ID
   * @param ATTRIBUTE2 Full name
   * @param ATTRIBUTE3 Job name
   * @param ATTRIBUTE4 Supervisor name
   * @rep:scope public
   * @rep:lifecycle active
   * @rep:displayname Get User Profile
   */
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
  );

END xx_ejd_hr_prof;
/
