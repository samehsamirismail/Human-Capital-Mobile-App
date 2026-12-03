package ejd.maf.mobile.provider;

import oracle.adfinternal.model.adapter.webservice.provider.soap.SOAPProvider;
import oracle.adfinternal.model.adapter.webservice.provider.soap.SoapHeader;

public class EBSSOAPProvider extends SOAPProvider {
    public EBSSOAPProvider() {
        super();
    }
    
    public SoapHeader[] getAdditionalSoapHeaders() {
       SoapHeader header[] = new SoapHeader[2]; 
       SoapHeader token = null; 
       SoapHeader user = null; 
       SoapHeader pass = null; 

       header[0] = new SoapHeader("http://xmlns.oracle.com/apps/fnd/soaprovider/plsql/fnd_user_pkg/",
                                  "SOAHeader"); 
       header[0].addChild(new SoapHeader(
                                  "http://xmlns.oracle.com/apps/fnd/soaprovider/plsql/fnd_user_pkg/",
                                  "Responsibility",
                                  "SA_HRMS_MANAGER"));
       header[0].addChild(new SoapHeader(
                                  "http://xmlns.oracle.com/apps/fnd/soaprovider/plsql/fnd_user_pkg/",
                                  "RespApplication",
                                  "PER")); 
       header[0].addChild(new SoapHeader(
                                  "http://xmlns.oracle.com/apps/fnd/soaprovider/plsql/fnd_user_pkg/",
                                  "SecurityGroup",
                                  "STANDARD"));
       header[0].addChild(new SoapHeader(
                                  "http://xmlns.oracle.com/apps/fnd/soaprovider/plsql/fnd_user_pkg/",
                                  "NLSLanguage", 
                                  "AMERICAN")); 
       header[0].addChild(new SoapHeader(
                                  "http://xmlns.oracle.com/apps/fnd/soaprovider/plsql/fnd_user_pkg/",
                                  "Org_Id", 
                                  "0"));

       header[1] = new SoapHeader(
                   "http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-wssecurity-secext-1.0.xsd",
                   "Security");
       token = new SoapHeader(
                  "http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-wssecurity-secext-1.0.xsd",
                  "UsernameToken");
       user = new SoapHeader(
                  "http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-wssecurity-secext-1.0.xsd",
                  "Username",
                  "operations");
       pass = new SoapHeader(
                  "http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-wssecurity-secext-1.0.xsd",
                  "Password",
                  "welcome");

       header[1].addChild(token);
       token.addChild(user);
       token.addChild(pass); 

       return header;
       }
}
