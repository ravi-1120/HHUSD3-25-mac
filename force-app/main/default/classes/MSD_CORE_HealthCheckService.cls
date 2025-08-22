@RestResource(urlMapping='/healthChcek/*')
global with sharing class MSD_CORE_HealthCheckService {

//Response body to send license info
 global class OrgInfo{
        global List<UserLicense> usrLienceList;
        global List<PermissionSetLicense> permLienceList;
        global Map<String,String> limitsMapResult;
        global Map<String,String> AdditionalDetails;
        List<ActiveFeatureLicenseMetric > featureLienceList;
    }       
  
@HttpGet
global static OrgInfo getItem(){
    RestRequest req = RestContext.request;
    RestResponse res = new RestResponse();
    RestContext.response = res;
    List<PermissionSetLicense> permLienceList;
    List<UserLicense> usrLienceList;
    Map<String,String> limitsMapResult;
    Map<String,String> otherDetails;
    List<ActiveFeatureLicenseMetric > featureLienceList;
    
    OrgInfo orgInfo=new OrgInfo();
    try{
       permLienceList=MSD_CORE_HealthCheckHelper.getPermLienceInfo();
       usrLienceList=MSD_CORE_HealthCheckHelper.getUserLienceInfo();
       limitsMapResult=MSD_CORE_HealthCheckHelper.getOrgLimits();
       featureLienceList=MSD_CORE_HealthCheckHelper.getFeatureLienceInfo();
       otherDetails = MSD_CORE_HealthCheckHelper.getadditionalORGdetails();
       orgInfo.permLienceList=permLienceList;
       orgInfo.usrLienceList=usrLienceList;
       orgInfo.limitsMapResult=limitsMapResult;
       orgInfo.featureLienceList=featureLienceList;
       orgInfo.AdditionalDetails=otherDetails;
       
       res.responseBody = Blob.valueOf(JSON.serialize(orgInfo));
       System.debug('Returning:  ' +orgInfo);
    } catch(Exception e){
        System.debug('Error:  ' + e.getMessage());
    }
    return orgInfo;
}  
    
}