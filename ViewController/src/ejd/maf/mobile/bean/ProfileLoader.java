package ejd.maf.mobile.bean;

import ejd.maf.mobile.entities.*;

import java.util.ArrayList;
import java.util.List;

import javax.el.ValueExpression;

import oracle.adfmf.framework.api.AdfmfJavaUtilities;
import oracle.adfmf.framework.api.GenericTypeBeanSerializationHelper;
import oracle.adfmf.framework.exception.AdfException;
import oracle.adfmf.util.GenericType;


public class ProfileLoader {
    public ProfileLoader() {
    }    

    public void GetProfile(String userName) {
        List pNames = new ArrayList();
        List pValues = new ArrayList();
        List pTypes = new ArrayList();
        
        GetProfileBody body = new GetProfileBody();
        
        body.setLOGIN_NAME(userName);
        
        SOAHeader header = new SOAHeader();  
        
        pNames.add("SOAHeader");
        pValues.add(header);
        pTypes.add(SOAHeader.class);
        
        pNames.add("body");
        pValues.add(body);
        pTypes.add(GetProfileBody.class);     
        
        GetProfileResult res;
        
        try {
            GenericType result =
                  (GenericType) AdfmfJavaUtilities.invokeDataControlMethod(
                    "PROFILE_DC", null, "GET_USER_PROFILE", pNames, pValues, pTypes);
            
            
            GenericType gt = (GenericType) result.getAttribute(0);
            
            res = (GetProfileResult) GenericTypeBeanSerializationHelper.fromGenericType(GetProfileResult.class, gt);
        }
        catch(Exception ex){
            throw new AdfException(ex.getLocalizedMessage(), AdfException.ERROR);
        }
        
        // put profile in pageflowscope.        
        ValueExpression ex = AdfmfJavaUtilities.getValueExpression(
            "#{pageFlowScope.EmpNo}", String.class);
        ex.setValue(AdfmfJavaUtilities.getAdfELContext(), res.getEMPLOYEE_NUMBER());

    }
}
