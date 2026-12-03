CREATE OR REPLACE PACKAGE xx_ejd_hr_absence_hstry AUTHID CURRENT_USER AS
/* $Header: XX_EJD_HR_ABSENCE_HSTRY.pls 120.0.0 2015/03/01 $ */
/*#
 * Absence history service used by the MAF app (VAC_HSTR_DC data control)
 * on the Work List and vacation screens. Integrated SOA Gateway turns the
 * record and table types below into SQL object types when the WSDL is
 * generated. Field names and lengths match the app's XSD, so keep them.
 * @rep:scope public
 * @rep:product PER
 * @rep:displayname HCM Mobile Absence History
 * @rep:category BUSINESS_ENTITY PER_EMPLOYEE
 */

  TYPE absence_rec IS RECORD (
    start_date                 DATE,
    end_date                   DATE,
    absence_type               VARCHAR2(20),
    absence_attendance_type_id NUMBER,
    absence_category           VARCHAR2(20),
    absence_category_code      VARCHAR2(20),
    absence_hours              NUMBER,
    approval_status            VARCHAR2(20),
    approval_status_code       VARCHAR2(20),
    absence_status             VARCHAR2(20),
    absence_status_code        VARCHAR2(20),
    supporting_documents       VARCHAR2(20),
    cancel_icon                VARCHAR2(50),
    confirm_icon               VARCHAR2(50),
    update_icon                VARCHAR2(50),
    details_icon               VARCHAR2(50),
    absence_attendance_id      NUMBER,
    transaction_id             VARCHAR2(50),
    supportingdockey           VARCHAR2(50),
    absence_days               NUMBER,
    full_name                  VARCHAR2(100)
  );
  TYPE absence_tbl IS TABLE OF absence_rec INDEX BY BINARY_INTEGER;

  /*#
   * Returns the employee's absences, newest first. The approval status is
   * read from ATTRIBUTE1 of the absence flexfield (PENDING, APPROVED or
   * REJECTED), the same convention as XX_HCM_MOBILE_WS. An absence without
   * a status counts as approved.
   * @param P_BUSINESS_GROUP_ID Business group ID
   * @param P_PERSON_ID Person ID
   * @param P_ABSENCE_ARRAY Absence rows
   * @rep:scope public
   * @rep:lifecycle active
   * @rep:displayname Get Absence History
   */
  PROCEDURE get_absence_history (
    p_business_group_id IN  NUMBER,
    p_person_id         IN  NUMBER,
    p_absence_array     OUT absence_tbl
  );

END xx_ejd_hr_absence_hstry;
/
