/**
 * Component Name:      MSD_CORE_Dashboard
 * Created By:          Focal CXM
 * Created Date:        21st October 2022
 * Description:         Server side controller for mSD_CORE_Dashboard LWC component
 * Test Class:          MSD_CORE_DashboardTest
 */

public without sharing class MSD_CORE_Dashboard {
    public static string className = 'MSD_CORE_Dashboard';
    
    /**
     * @description Method used to get the list  of Primary Executives
     * @return User
    */
    @AuraEnabled(cacheable=true)
    public static List<User> getPrimaryExecutive(String userId){
        //Mukesh
        
        try {
            User usr = [SELECT Id, ContactId from User WHERE  Id=: userId LIMIT 1];
            Contact con = [SELECT Id, Name, MSD_CORE_Medical_AE__c, MSD_CORE_Oncology_AE__c FROM Contact WHERE Id =: usr.ContactId LIMIT 1];
            if (con != null) {
                return [SELECT Id, Name, FirstName, LastName, Phone, CommunityNickname, FullPhotoUrl,MediumPhotoUrl, Email, Title FROM User where Id=:con.MSD_CORE_Oncology_AE__c OR Id=:con.MSD_CORE_Medical_AE__c ORDER BY Title DESC];
            }
            return null;
        } catch (Exception e) {
            MHEEExceptionHandler.logException(e, className, 'getPrimaryExecutive', 'Get Primary Executive');return null;
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<MSD_Core_MHEE_Configurations__mdt> getAllConfigurations() {
        return [
            
            SELECT Id, DeveloperName, MasterLabel, Resource_Type_Explore_Header__c, MSD_Core_MHEE_Description__c, MSD_Core_Mhee_Mobile_Image_link__c, MSD_Core_MHEE_Detailed_Description__c, MSD_Core_MHEE_Explore_header__c, MSD_Core_MHEE_View_Resource_link__c, MSD_Core_MHEE_Sequence__c, MSD_Core_MHEE_Image_link__c, MSD_Core_MHEE_Resource_Type_Image_Link__c, MSD_Core_MHEE_Hover_Text__c  FROM MSD_Core_MHEE_Configurations__mdt WHERE MSD_CORE_Type__c = 'Dashboard Banner' ORDER BY MSD_Core_MHEE_Sequence__c ASC
            
        ];
    }

    @AuraEnabled(cacheable=true)
    public static List<MSD_Core_MHEE_Configurations__mdt> getAlllearnmoreConfigurations() {
        return [
            
            select id, DeveloperName, MSD_Core_MHEE_Image_link__c, MSD_CORE_MFR_Learn_More_info__c, MSD_CORE_Type__c, MSD_Core_MHEE_Sequence__c from MSD_Core_MHEE_Configurations__mdt WHERE MSD_CORE_Type__c = 'MFR Learn More'  ORDER BY MSD_Core_MHEE_Sequence__c ASC
            
        ];
    }

    @AuraEnabled(cacheable=true)
    public static List<HeadingWrapper> getHeadingsWithCounts() {
        List<HeadingWrapper> resultList = new List<HeadingWrapper>();

        // Step 1: Fetch Headings, including dynamic query
        List<MSD_Core_MHEE_Configurations__mdt> headings = [select id, DeveloperName, MSD_Core_MHEE_Explore_header__c, MSD_CORE_MHEE_Catalog_hover_class__c, MSD_CORE_MHEE_Catalog_hover_image__c, MSD_Core_MHEE_Image_link__c, MSD_CORE_Type__c, MSD_Core_MHEE_Dynamic_catalog_query__c from MSD_Core_MHEE_Configurations__mdt WHERE MSD_CORE_Type__c = 'Catalog'];

        for (MSD_Core_MHEE_Configurations__mdt heading : headings) {
            Integer count = 0;

            // Step 2: Execute the dynamic query if it exists
            if (String.isNotBlank(heading.MSD_Core_MHEE_Dynamic_catalog_query__c)) {
                try {
                    // Dynamic Query Execution
                    List<AggregateResult> countResult = Database.query(heading.MSD_Core_MHEE_Dynamic_catalog_query__c);
                    System.debug('countResult>>>' + countResult);
                    // Step 3: Extract count from AggregateResult
                    if (!countResult.isEmpty()) {
                        count = (Integer) countResult[0].get('countRecords');
                        System.debug('éntered loop');
                    }
                } catch (Exception e) {
                    System.debug('Error executing query: ' + e.getMessage());
                }
            }

            // Step 4: Add to wrapper list
            resultList.add(new HeadingWrapper(heading.Id, heading.MSD_Core_MHEE_Explore_header__c, heading.MSD_Core_MHEE_Image_link__c, count, heading.MSD_CORE_MHEE_Catalog_hover_class__c, heading.MSD_CORE_MHEE_Catalog_hover_image__c));
        }

        return resultList;
    }

    public class HeadingWrapper {
        @AuraEnabled public String Id;
        @AuraEnabled public String Name;
        @AuraEnabled public String ImageLink;
        @AuraEnabled public Integer RecordCount;
        @AuraEnabled public String Hovercls;
        @AuraEnabled public String Hoverimagelink;

        public HeadingWrapper(String Id, String Name, String ImageLink, Integer RecordCount, String Hovercls, String Hoverimagelink) {
            this.Id = Id;
            this.Name = Name;
            this.ImageLink = ImageLink;
            this.RecordCount = RecordCount;
            this.Hovercls = Hovercls;
            this.Hoverimagelink = Hoverimagelink;
        }
    }   

    /**
     * @description Method used to get the list of Other Merck Sites
     * @return MSD_CORE_OtherMerck__mdt
    */
    @AuraEnabled(cacheable=true)
    public static List<MSD_CORE_OtherMerck__mdt> getMerckSites(){

        try {
            List<MSD_CORE_OtherMerck__mdt> merckSites =[SELECT Id, MSD_CORE_Description__c, MSD_CORE_Header1__c, MSD_CORE_Header2__c,MSD_CORE_Header1_Index1__c,MSD_CORE_Header1_Index2__c,MSD_CORE_Site__c, MSD_CORE_Index__C FROM  MSD_CORE_OtherMerck__mdt ORDER By MSD_CORE_Index__C ASC];
            return merckSites;
        } catch (Exception e) {
            MHEEExceptionHandler.logException(e, className, 'getMerckSites', 'Get Merck Sites');return null;
        }
    }
    /**
     * @description getEnableDisease
     * @return Boolean
    */
   @AuraEnabled(cacheable=true)
    public static Boolean getEnableDisease(){
       List<MHEE_site__mdt> siteSetting = [Select Id,Enable_Disease_Info_Menu__c From MHEE_site__mdt];
        //return siteSetting;
        if(siteSetting.size()>0){
            return siteSetting[0].Enable_Disease_Info_Menu__c;
        }
        else{
            return false;
        }
    }
}