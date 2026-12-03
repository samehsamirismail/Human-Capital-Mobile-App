# Human-Capital-Mobile-App

These are the integration files for a proof of concept of a Human Capital mobile app for the Organization, built in 2015. Employees could use the app to sign in, view their profile, request vacation, track requests and check their vacation balance. Managers could approve or reject requests. All of it ran against Oracle E-Business Suite (EBS) HRMS.

The app was built with Oracle Mobile Application Framework (OMAF) in Java. It talked to EBS through SOAP web services, which Oracle's Integrated SOA Gateway generated from standard and custom PL/SQL APIs.

This repository holds the whole solution: the MAF app (a JDeveloper workspace), the custom PL/SQL packages behind its screens, a script that registers them as web services, the SoapUI test project, sample requests for each service, and a step-by-step guide to publishing a custom PL/SQL package as a web service.

## Repository layout

```
Human-Capital-Mobile-App/
├── HRDEMO_SOAP01.jws                        # JDeveloper workspace for the MAF app
├── .adf/META-INF/                           # maf-application.xml, connections.xml (service endpoints)
├── src/META-INF/                            # maf.properties, jps-config.xml, credential wallet
├── ApplicationController/                   # App-level lifecycle code and resources
├── ViewController/
│   ├── public_html/                         # AMX pages and the adfc-mobile-config.xml task flow
│   ├── adfmsrc/ejd/maf/mobile/              # Data controls (DataControls.dcx) and page definitions
│   ├── ejd.maf.mobile/                      # WSDL and XSD files of the five EBS services
│   └── src/ejd/maf/mobile/                  # Java: data controls, SOAP header provider, beans
├── resources/                               # Android and iOS icons, splash screens, cacerts
├── Create Custom WS.docx                    # Guide: publish a custom PL/SQL API as a SOAP service
├── plsql/
│   ├── XX_EJD_HR_PROF.pls / .plb            # GET_USER_PROFILE, used by the app after sign-in
│   ├── XX_EJD_HR_SER.pls / .plb             # GET_LEAVE_ENTITLEMENT, the vacation balance
│   ├── XX_EJD_HR_ABSENCE_HSTRY.pls / .plb   # GET_ABSENCE_HISTORY, the work list
│   ├── XX_HCM_MOBILE_WS.pls / .plb          # Absence types, manager worklist, approve or reject
│   └── register_irep.sh                     # Compiles and registers the packages (the guide's "Session Action Script")
└── SOAPUI webservices/
    ├── apps-vis-soapui-project.xml          # SoapUI project with the three standard service bindings
    ├── VALIDATE_LOGIN/                      # Standard: sign-in check
    │   ├── URL.txt                          # Endpoint
    │   ├── request.xml                      # Sample request
    │   └── response.xml                     # Sample response
    ├── CREATE_ABSENCE_API/                  # Standard: create a vacation request
    ├── GET_EMPLOYEE_PROFILE/                # Custom services from XX_HCM_MOBILE_WS,
    ├── GET_ABSENCE_TYPES/                   # each with URL.txt and request.xml
    ├── GET_VACATION_BALANCE/
    ├── GET_EMPLOYEE_ABSENCES/
    ├── GET_MANAGER_WORKLIST/
    └── DECIDE_ABSENCE/
```

## Architecture

```mermaid
flowchart LR
    A[OMAF mobile app<br/>Java] -->|SOAP over HTTP| B[Oracle Integrated SOA Gateway]
    B --> C[FND_WEB_SEC<br/>login check]
    B --> D[HR_PERSON_ABSENCE_API<br/>create, update, delete absence]
    B --> E[FND_USER_PKG<br/>user maintenance]
    B --> H[XX_EJD_HR_PROF, XX_EJD_HR_SER,<br/>XX_EJD_HR_ABSENCE_HSTRY<br/>profile, balance, history]
    B --> F[XX_HCM_MOBILE_WS<br/>absence types, manager worklist, approval]
    C & D & E & F & H --> G[(Oracle EBS HRMS)]
```

Each SOAP call carries an `SOAHeader` that sets the EBS session context: responsibility, application, security group, NLS language and org ID. For example, the login check runs as `SYSTEM_ADMINISTRATOR` / `SYSADMIN`, and the absence API runs as an HRMS manager responsibility in the `PER` application.

## The mobile app

The app is an Oracle MAF 2.1 project, built in JDeveloper 12.1.3 with the MAF extension. It deploys to Android and iOS.

### Screens and services

The task flow in `ViewController/public_html/adfc-mobile-config.xml` runs from the login page to a main menu, and from there to each screen:

| Screen (AMX page) | Data control | EBS service and operation |
|---|---|---|
| Sign in (`LoginView`) | `Login_DC` | `FND_WEB_SEC.VALIDATE_LOGIN` |
| Main menu and profile (`MainView`, `TestView1`) | `PROFILE_DC` | `XX_EJD_HR_PROF.GET_USER_PROFILE` |
| New vacation (`Create_Absense`, `Abs_Resp`) | `HR_Absense` | `HR_PERSON_ABSENCE_API.CREATE_PERSON_ABSENCE` |
| Vacation balance (`Vacview1`) | `POJO_DC`, `VACATIONS_DC` | `XX_EJD_HR_SER.GET_LEAVE_ENTITLEMENT` |
| Work list (`WorkListView`) | `VAC_HSTR_DC` | `XX_EJD_HR_ABSENCE_HSTRY.GET_ABSENCE_HISTORY` |

After sign-in, `MainView` keeps the person ID and the business group ID (returned in `ATTRIBUTE1` of the profile) in page flow scope. The balance and history calls send both.

### The three app packages

The app's WSDLs were generated from three custom packages. Their source is in `plsql/`, written to match the WSDL and XSD signatures in `ViewController/ejd.maf.mobile/`:

- `XX_EJD_HR_PROF.GET_USER_PROFILE` returns the person ID, user name, employee number, email, position, department and work phone. `ATTRIBUTE1` is the business group ID, `ATTRIBUTE2` the full name, `ATTRIBUTE3` the job and `ATTRIBUTE4` the supervisor.
- `XX_EJD_HR_SER.GET_LEAVE_ENTITLEMENT` returns the net entitlement of the employee's vacation accrual plan on the given date, or 0 when there is no plan.
- `XX_EJD_HR_ABSENCE_HSTRY.GET_ABSENCE_HISTORY` returns the employee's absences, newest first, as a table of records. Field names and lengths match the XSD. The approval status uses the same `ATTRIBUTE1` convention as `XX_HCM_MOBILE_WS` (see Approval status below).

### Pointing the app at your instance

1. Install the packages and deploy their services (see Installing the custom packages below).
2. In `.adf/META-INF/connections.xml`, change the host `192.168.1.8:8000` in all five connections to your EBS web entry point.
3. In `ViewController/src/ejd/maf/mobile/provider/EBSSOAPProvider.java`, set the WS-Security user and password, and the responsibility, application, security group and org ID of the `SOAHeader`. The defaults are the Vision demo values (`SA_HRMS_MANAGER`, `PER`, `STANDARD`, org 0).
4. If the WSDLs you deployed differ, refresh the web service data controls in JDeveloper.

### Build and deploy

1. Install JDeveloper 12.1.3 and the MAF 2.1 extension, plus the Android SDK (and Xcode for iOS).
2. Open `HRDEMO_SOAP01.jws`.
3. Choose Application > Deploy, pick the Android or iOS profile and deploy to an emulator, a device or a package.

The build writes to `deploy/`, `*/deploy/`, `*/classes/` and `.data/`. These folders are in `.gitignore`.

## Services

| Binding | Operations in the SoapUI project | Used for |
|---|---|---|
| `FND_WEB_SEC_Binding` | `VALIDATE_LOGIN` | Signing in with EBS user name and password |
| `HR_PERSON_ABSENCE_API_Binding` | `CREATE_PERSON_ABSENCE`, `UPDATE_PERSON_ABSENCE`, `DELETE_PERSON_ABSENCE` | Submitting and managing vacation requests |
| `FND_USER_PKG_Binding` | `VALIDATE_USER_NAME`, `CHANGE_USER_NAME`, `LDAP_WRAPPER_CREATE_USER`, `LDAP_WRAPPER_UPDATE_USER`, `DERIVE_PERSON_PARTY_ID` and 7 more | User account checks and maintenance |

The custom package `XX_HCM_MOBILE_WS` adds operations for later screens, such as the type picker and the manager's approval:

| Operation | App screen | What it returns or does |
|---|---|---|
| `GET_EMPLOYEE_PROFILE` | My Profile | Name, employee number, email, work phone, department, position, job and supervisor for an EBS user |
| `GET_ABSENCE_TYPES` | New Vacation | Active absence types of the business group, for the type picker |
| `GET_VACATION_BALANCE` | Vacation Balance | Net entitlement from the employee's vacation accrual plan, through `PER_ACCRUAL_CALC_FUNCTIONS.GET_NET_ACCRUAL` |
| `GET_EMPLOYEE_ABSENCES` | My Vacations | The employee's requests with their status, newest first |
| `GET_MANAGER_WORKLIST` | Approval work list | Pending requests of the manager's direct reports |
| `DECIDE_ABSENCE` | Vacation View | Approves or rejects a pending request through `HR_PERSON_ABSENCE_API.UPDATE_PERSON_ABSENCE`, after checking the caller is the employee's supervisor |

Every operation returns `X_RETURN_STATUS` (`S` or `E`) and `X_MESSAGE`, so the app can show a clear error.

### Approval status

EBS doesn't track approval on an absence created through the API, so the package keeps the status in `ATTRIBUTE1` of the absence descriptive flexfield: `PENDING`, `APPROVED` or `REJECTED`. The app sends `P_ATTRIBUTE1 = PENDING` when it creates a request (see `CREATE_ABSENCE_API/request.xml`), and `DECIDE_ABSENCE` changes it. Requests without a status, such as ones keyed in by HR, count as approved.

If `ATTRIBUTE1` is already used on your instance, pick a free segment and change it in the package body and in the create request.

### Login

`VALIDATE_LOGIN` takes `P_USER` and `P_PWD` and returns `Y` or `N`:

```xml
<OutputParameters>
   <VALIDATE_LOGIN>Y</VALIDATE_LOGIN>
</OutputParameters>
```

### Create a vacation request

`CREATE_PERSON_ABSENCE` takes the person, business group, absence type, start and end dates, and number of days:

```xml
<cre:P_VALIDATE>0</cre:P_VALIDATE>
<cre:P_EFFECTIVE_DATE>2015-03-02T00:00:00</cre:P_EFFECTIVE_DATE>
<cre:P_PERSON_ID>18701</cre:P_PERSON_ID>
<cre:P_BUSINESS_GROUP_ID>5461</cre:P_BUSINESS_GROUP_ID>
<cre:P_ABSENCE_ATTENDANCE_TYPE_ID>932</cre:P_ABSENCE_ATTENDANCE_TYPE_ID>
<cre:P_DATE_START>2015-03-02T00:00:00</cre:P_DATE_START>
<cre:P_DATE_END>2015-03-02T00:00:00</cre:P_DATE_END>
<cre:P_ABSENCE_DAYS>1</cre:P_ABSENCE_DAYS>
```

The response returns the new `P_ABSENCE_ATTENDANCE_ID` and object version number. It also returns the API's warning flags, such as overlapping absences or exceeding the PTO entitlement. The app can show those flags to the employee.

## Publishing a custom PL/SQL API as a web service

`Create Custom WS.docx` covers the steps with screenshots. In short:

1. Write the PL/SQL package and add the annotation comments the Integration Repository needs.
2. Register the package in the Integration Repository and load it.
3. Open the package in Integrated SOA Gateway, select the procedure and click Create Grant.
4. Click Generate WSDL, choose Username Token authentication and click Deploy.
5. Open View WSDL and save it as an XML file.
6. In SoapUI, create a new project from that WSDL and test the call.
7. If the call fails, check the SOA Monitor for details. A known fix is to download the generated WSDL from the server, remove the `IRepOverloadSeq` line, upload it back to the same location and call again.

## Installing the custom packages

1. Copy the `plsql` folder to the EBS application tier.
2. Source the EBS environment file and run `./register_irep.sh`. It asks for the APPS password, then compiles each package, parses its annotations with `irep_parser.pl` and uploads the result with `FNDLOAD`. To install one package, pass its name, for example `./register_irep.sh XX_EJD_HR_PROF`.
3. Log in as SYSADMIN, open Integrated SOA Gateway > Integration Repository and find each package under Human Resources Suite > PL/SQL.
4. Follow steps 3 to 6 above to grant, generate, deploy and test each operation.

The packages haven't been compiled against a live instance from this repository, so run them on a test or Vision instance first.

## Testing with SoapUI

1. Install [SoapUI](https://www.soapui.org/) 5.x.
2. Import `SOAPUI webservices/apps-vis-soapui-project.xml`.
3. Change the endpoint host in each binding to your EBS instance. The samples point to an Oracle Vision demo instance on port 8000.
4. Set the WS-Security username token on the request to an EBS user who has the right responsibility.
5. Run the request and compare it with the sample response in the matching folder.

For the custom operations, add the WSDL you deployed for `XX_HCM_MOBILE_WS` to the SoapUI project and paste the sample requests from the matching folders.

## Tech stack

Oracle E-Business Suite R12 HRMS, Oracle Integrated SOA Gateway, PL/SQL, SOAP and XML, SoapUI, Java and Oracle Mobile Application Framework.

## Notes

- The guide refers to a `Session Action Script.txt` file for registering packages. `plsql/register_irep.sh` does the same job.
- The sample requests and `EBSSOAPProvider.java` use Oracle Vision demo data and credentials. Never commit real EBS user names, passwords or employee IDs.
- `src/META-INF/cwallet.sso` is the MAF credential store wallet that JDeveloper generates. Don't commit one that holds real credentials.

## Outcome

The proof of concept covered sign-in, the employee profile, new vacation requests, the request worklist, the manager's approve or reject view and the vacation balance. The company was awarded the full HCM mobile app project after it.
