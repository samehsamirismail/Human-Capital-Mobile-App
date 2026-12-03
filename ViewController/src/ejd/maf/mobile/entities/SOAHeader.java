package ejd.maf.mobile.entities;

public class SOAHeader {
    public SOAHeader() {
        super();
    }
    
    private String Responsibility = "SA_HRMS_MANAGER";
    private String RespApplication = "PER";

    public void setResponsibility(String Responsibility) {
        this.Responsibility = Responsibility;
    }

    public String getResponsibility() {
        return Responsibility;
    }

    public void setRespApplication(String RespApplication) {
        this.RespApplication = RespApplication;
    }

    public String getRespApplication() {
        return RespApplication;
    }

    public void setSecurityGroup(String SecurityGroup) {
        this.SecurityGroup = SecurityGroup;
    }

    public String getSecurityGroup() {
        return SecurityGroup;
    }

    public void setNLSLanguage(String NLSLanguage) {
        this.NLSLanguage = NLSLanguage;
    }

    public String getNLSLanguage() {
        return NLSLanguage;
    }

    public void setOrg_Id(String Org_Id) {
        this.Org_Id = Org_Id;
    }

    public String getOrg_Id() {
        return Org_Id;
    }
    private String SecurityGroup = "STANDARD";
    private String NLSLanguage = "AMERICAN";
    private String Org_Id = "0";
}
