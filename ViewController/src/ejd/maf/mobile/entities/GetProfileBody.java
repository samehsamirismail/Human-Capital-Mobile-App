package ejd.maf.mobile.entities;

public class GetProfileBody {
    public GetProfileBody() {
        super();
    }
    
    private String LOGIN_NAME;

    public void setLOGIN_NAME(String LOGIN_NAME) {
        this.LOGIN_NAME = LOGIN_NAME;
    }

    public String getLOGIN_NAME() {
        return LOGIN_NAME;
    }
}
