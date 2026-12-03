package ejd.maf.mobile.datacontrol;

import ejd.maf.mobile.entities.GetProfileBody;
import ejd.maf.mobile.entities.GetProfileResult;
import ejd.maf.mobile.entities.SOAHeader;

import java.math.BigDecimal;

import java.text.SimpleDateFormat;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import javax.el.ValueExpression;

import oracle.adfmf.framework.api.AdfmfJavaUtilities;
import oracle.adfmf.framework.api.GenericTypeBeanSerializationHelper;
import oracle.adfmf.framework.exception.AdfException;
import oracle.adfmf.util.GenericType;

public class POJO_DC {
    public POJO_DC() {
        super();
    }
    
    private BigDecimal VacationBalance =BigDecimal.ZERO;
    

    public void setVacationBalance(BigDecimal VacationBalance) {
        this.VacationBalance = VacationBalance;
    }

    public BigDecimal getVacationBalance() {
        return VacationBalance;
    }

    public void CalcVacationBalance() {
     
        List pNames = new ArrayList();
        List pValues = new ArrayList();
        List pTypes = new ArrayList();
        String Prsn_id="";
        String Bgrp_id="";
       // String Dt_eff="";
        
        pNames.add("P_PERSON_ID");
      /*  pValues.add("18701");   //should be taken from #{pageFlowScope.PersonID}*/
        
      ValueExpression exp = AdfmfJavaUtilities.getValueExpression(
          "#{pageFlowScope.PersonID}", String.class);
     Prsn_id=  (String)exp.getValue(AdfmfJavaUtilities.getAdfELContext());
      
        pValues.add(Prsn_id); 
        
        pTypes.add(String.class);  
        
        
        pNames.add("P_BUSINESS_GROUP_ID");
       
       // pValues.add("5461");   //should be taken from #{pageFlowScope.BusGroupID}
       ValueExpression exp1 = AdfmfJavaUtilities.getValueExpression(
           "#{pageFlowScope.BusGroupID}", String.class);
        Bgrp_id=  (String)exp1.getValue(AdfmfJavaUtilities.getAdfELContext());
       
         pValues.add(Bgrp_id); 
       
        pTypes.add(String.class);   
        
        pNames.add("P_EFFECTIVE_DATE");
        // Balance as of today, in the xsd:dateTime format the service expects
        pValues.add(new SimpleDateFormat("yyyy-MM-dd'T'00:00:00").format(new Date()));
        pTypes.add(String.class);   
        
       
        
        
        
        
     
        try {
           VacationBalance =
                                (BigDecimal) AdfmfJavaUtilities.invokeDataControlMethod(
                    "VACATIONS_DC", null, "GET_LEAVE_ENTITLEMENT", pNames, pValues, pTypes);  
            
            
            ValueExpression exp2 = AdfmfJavaUtilities.getValueExpression(
                "#{pageFlowScope.balance}", String.class);
             exp2.setValue(AdfmfJavaUtilities.getAdfELContext(),VacationBalance.toString() );
       
            
        }
        catch(Exception ex){
            VacationBalance = BigDecimal.ONE;
            throw new AdfException(ex.getLocalizedMessage(), AdfException.ERROR);            
        }        
    }
}
