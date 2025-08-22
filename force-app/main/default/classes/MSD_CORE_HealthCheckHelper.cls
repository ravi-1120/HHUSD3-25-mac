public class MSD_CORE_HealthCheckHelper {

    Private static String tooling_query_endPointSufix='/services/data/v53.0/tooling/query/?q=';
    @AuraEnabled(cacheable=true)
    public static  List<HighRiskItems> getHighRiskSettings(){ 
      List<HighRiskItems> highItm=getRiskSettings('HIGH_RISK');
        system.debug('highItm:'+highItm);
        return highItm;
   }
     @AuraEnabled(cacheable=true)
    public static  List<HighRiskItems> getMediumRiskSettings(){ 
      List<HighRiskItems> mdmItm=getRiskSettings('MEDIUM_RISK');
        system.debug('mdmItm:'+mdmItm);
        return mdmItm;
   }
    
    @AuraEnabled(cacheable=true)
    public static  List<HighRiskItems> getLowRiskSettings(){ 
      List<HighRiskItems> lowItm=getRiskSettings('LOW_RISK');
        system.debug('lowItm:'+lowItm);
        return lowItm;
   }
    
    public static List<HighRiskItems> getRiskSettings(String risktype){       
        List<HighRiskItems> highRiskItmList= new List<HighRiskItems>();
        String tooling_query_endPoint= URL.getSalesforceBaseUrl().toExternalForm()+ tooling_query_endPointSufix;
        String queryToSeachHighRiskItems='SELECT+RiskType,+Setting,+SettingGroup,+OrgValue,+StandardValue+FROM+SecurityHealthCheckRisks+where+SettingRiskCategory+=+\'HIGH_RISK\'';
        queryToSeachHighRiskItems=queryToSeachHighRiskItems.replace('HIGH_RISK', risktype);
        system.debug('queryToSeachHighRiskItems:'+queryToSeachHighRiskItems);
        try{
            HttpRequest req = new HttpRequest();
           //req.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionID());
           req.setHeader('Authorization', 'Bearer ' + UtilsGetSessionId.getSessionIdFromVFPage(Page.GetSessionId));
            req.setHeader('Content-Type', 'application/json');  
            req.setEndpoint(tooling_query_endPoint +queryToSeachHighRiskItems);
            
            req.setMethod('GET');
            Http h = new Http();
            HttpResponse res = h.send(req);
            if (res.getStatusCode() == 200 ) { 
                HighRiskItemsResponse rj= new HighRiskItemsResponse();
                System.debug('Response is:'+res.getBody());
                HighRiskItemsResponse insStatus=rj.parse(res.getBody());
                for(HighRiskItems rec:insStatus.records){
                  System.debug('high Risk Item:'+rec.toString());
                    highRiskItmList.add(rec);
                }
            }else{
                System.debug(' httpResponse ' + res.getBody() ); 
                throw new CalloutException( res.getBody() );  
            } 
        }catch( System.Exception e) { 
            System.debug('ERROR: '+ e); 
            throw e; 
        }
       
        return highRiskItmList;
    }
   Public class HighRiskItemsResponse {
        public List<HighRiskItems> records;
        
        public HighRiskItemsResponse parse(String json) {
            return (HighRiskItemsResponse) System.JSON.deserialize(json, HighRiskItemsResponse.class);
        }
    }   
    
  
  Public class HighRiskItems {
       @AuraEnabled
       public Attributes attributes {get;set;}
       @AuraEnabled
        public String RiskType  {get;set;}
       @AuraEnabled
        public String Setting {get;set;}
       @AuraEnabled
        public String SettingGroup  {get;set;}
       @AuraEnabled
        public String OrgValue  {get;set;}
       @AuraEnabled
        public String StandardValue  {get;set;}
       
        
        public HighRiskItems parse(String json) {
            return (HighRiskItems) System.JSON.deserialize(json, HighRiskItems.class);
        }
    }  
     Public class Attributes {
          @AuraEnabled
        public String type  {get;set;}
          @AuraEnabled
        public String url  {get;set;}
    }
    
    
     
     @AuraEnabled(cacheable=true)
   public static  Map<String,String> getOrgLimits(){       
        Map<String,System.OrgLimit> limitsMap = OrgLimits.getMap();
        Map<String,String> limitsMapResult = new Map<String,String>();
       
       System.OrgLimit apiRequestsLimit = limitsMap.get('DailyApiRequests');
       limitsMapResult.put(apiRequestsLimit.getName(), apiRequestsLimit.getValue()+':'+apiRequestsLimit.getLimit());
       
       System.OrgLimit dataStorageLimit = limitsMap.get('DataStorageMB');
       limitsMapResult.put(dataStorageLimit.getName(), dataStorageLimit.getValue()+':'+dataStorageLimit.getLimit());
       
       System.OrgLimit fileStorageLimit = limitsMap.get('FileStorageMB');
       limitsMapResult.put(fileStorageLimit.getName(), fileStorageLimit.getValue()+':'+fileStorageLimit.getLimit());
       
       System.OrgLimit permsetLimit = limitsMap.get('PermissionSets');
       limitsMapResult.put(permsetLimit.getName(), permsetLimit.getValue()+':'+permsetLimit.getLimit());
       
       System.OrgLimit pEventLimit = limitsMap.get('DailyStandardVolumePlatformEvents');
       limitsMapResult.put(pEventLimit.getName(), pEventLimit.getValue()+':'+pEventLimit.getLimit());
       
       System.OrgLimit SingleEmailLimit = limitsMap.get('SingleEmail');
       limitsMapResult.put(SingleEmailLimit.getName(), SingleEmailLimit.getValue()+':'+SingleEmailLimit.getLimit());
       
       
       System.debug('Limit metrics are:'+limitsMapResult.keySet());
       System.debug('Limit values are:'+limitsMapResult.values());
       System.debug('System.OrgLimit permsetLimit'+permsetLimit);
       

       return limitsMapResult;
    } 
      @AuraEnabled(cacheable=true)
     public static List<UserLicense> getUserLienceInfo(){       
       List<UserLicense> usrLienceList=[SELECT MasterLabel,Status,TotalLicenses,UsedLicenses,UsedLicensesLastUpdated FROM UserLicense];
       return usrLienceList;
     }
      @AuraEnabled(cacheable=true)
     public static List<PermissionSetLicense> getPermLienceInfo(){       
       List<PermissionSetLicense> permLienceList=[SELECT MasterLabel,Status, ExpirationDate,TotalLicenses, UsedLicenses FROM PermissionSetLicense];
       return permLienceList;
     }
    
    @AuraEnabled(cacheable=true)
    public static String getOrgId() {
        return UserInfo.getOrganizationId().substring(0,15);
    }
    
    @AuraEnabled(cacheable=true)
     public static map<string,string>  getadditionalORGdetails(){       
     
        map<string,string> toreturn = new map<string,string>();
        
        Organization thisOrg = [select id,CreatedDate,InstanceName,OrganizationType,TimeZoneSidKey from Organization];
        
        toreturn.put('type', thisOrg.OrganizationType);
        toreturn.put('instance' , thisOrg.InstanceName);
        toreturn.put('tzone' , thisOrg.TimeZoneSidKey);
        toreturn.put('createdon' , ''+thisOrg.CreatedDate.date());
        
        return toreturn;
     }
    
   @AuraEnabled(cacheable=true)
     public static List<ActiveFeatureLicenseMetric> getFeatureLienceInfo(){       
       List<ActiveFeatureLicenseMetric> allfeatureLienceList=[SELECT FeatureType,TotalLicenseCount,ActiveUserCount,AssignedUserCount,metricsDate FROM ActiveFeatureLicenseMetric ORDER BY SystemModstamp desc];
         List<ActiveFeatureLicenseMetric> featureLienceList=new List<ActiveFeatureLicenseMetric>();
         Set<String> accountSet = new Set<String>();
         for(ActiveFeatureLicenseMetric itm:allfeatureLienceList){
             if(accountSet.add(itm.FeatureType)){
                 featureLienceList.add(itm);
             }
         }
       return featureLienceList;
     } 
}