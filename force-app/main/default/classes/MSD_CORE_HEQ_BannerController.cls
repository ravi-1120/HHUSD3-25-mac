public with sharing class MSD_CORE_HEQ_BannerController {
    
    @AuraEnabled(cacheable=true)
    public static List<BannerMetadataWrapper> getBannerConfig() {
        try {
            // Retrieve the current user's ID
            Id userId = UserInfo.getUserId();
            
            // Fetch the current user's profile
            List<User> lstOfUsers = [SELECT Id, Profile.Name FROM User WHERE Id = :userId];
            User currentUser = (lstOfUsers.size() > 0) ? lstOfUsers[0] : null;
             
            // Determine if the user has a 'Customer' profile
            Boolean isCustomerProfile = (currentUser != null && currentUser.Profile.Name == System.Label.MSD_CORE_HEQ_CustomerProfile);
            
            List<MSD_CORE_HEQ_Banner__mdt> metadataRecords = new List<MSD_CORE_HEQ_Banner__mdt>();
            
            metadataRecords = [
                SELECT MasterLabel, Redirect_URL__c, MSD_CORE_Banner_Alt_Text__c, 
                MSD_CORE_Banner_Image_Name__c, MSD_CORE_Is_Active__c, 
                MSD_CORE_User_Group__c, MSD_CORE_Order__c, MSD_CORE_Banner_Image_Tab__c
                FROM MSD_CORE_HEQ_Banner__mdt
                WHERE MSD_CORE_Is_Active__c = true
                AND MSD_CORE_Is_Customer__c = :isCustomerProfile 
                ORDER BY MSD_CORE_Order__c ASC
            ];
            
            // Initialize the wrapper list to hold banner configurations for the UI
            List<BannerMetadataWrapper> configList = new List<BannerMetadataWrapper>();
            
            // Populate the wrapper list with metadata records
            for (MSD_CORE_HEQ_Banner__mdt record : metadataRecords) {
                // Retrieve the custom label if specified; otherwise, use the master label
                String label = record.MSD_CORE_Banner_Alt_Text__c != null 
                    ? System.Label.get('', record.MSD_CORE_Banner_Alt_Text__c, '') 
                    : '';
                
                // Add the record to the wrapper list with necessary fields
                configList.add(new BannerMetadataWrapper(
                    label, 
                    record.Redirect_URL__c, 
                    record.MSD_CORE_Banner_Image_Name__c,
                    record.MSD_CORE_Banner_Image_Tab__c
                ));
            }
            
            return configList;
            
        } catch (Exception e) {
            System.debug('Error retrieving banner configurations: ' + e.getMessage());
            throw new AuraHandledException('Error retrieving banner configurations');
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static List<String> getHomeWidgets() {
        try {
            Id userId = UserInfo.getUserId();
            
            String profileName = [
                SELECT Profile.Name
                FROM User
                WHERE Id = :userId
            ].Profile.Name;
            
            if (profileName == LABEL.MSD_CORE_HEQ_CustomerProfile) {
                return new List<String>();
            }
            
            /* Fetch matching group names for the current user from the helper */
            List<String> userGroups = MSD_CORE_HEQ_Utility.getMatchingGroupNames(userId);
            
            if (userGroups.isEmpty()) {
                return new List<String>();
            }
            
            /* Query only the required custom field `MSD_CORE_Widget__c` from metadata */
            List<MSD_CORE_HEQ_HomePage_Config__mdt> metadataRecords = [
                SELECT MSD_CORE_Widget__c
                FROM MSD_CORE_HEQ_HomePage_Config__mdt
                WHERE MSD_CORE_Display_on_UI__c = true
                AND MSD_CORE_User_Group__c IN :userGroups
            ];
            
            /* Extract the `MSD_CORE_Widget__c` values into a list */
            List<String> featureNames = new List<String>();
            for (MSD_CORE_HEQ_HomePage_Config__mdt record : metadataRecords) {
                if (record.MSD_CORE_Widget__c != null) {
                    featureNames.add(record.MSD_CORE_Widget__c);
                }
            }
            
            return featureNames;
            
        } catch (Exception e) {
            System.debug('Error retrieving feature names: ' + e.getMessage());
            throw new AuraHandledException('Error retrieving feature names');
        }
    }
    
    /* Wrapper class for banner metadata to send necessary fields to the UI */
    public class BannerMetadataWrapper {
        @AuraEnabled public String MasterLabel { get; set; }
        @AuraEnabled public String RedirectURL { get; set; }
        @AuraEnabled public String ImageName { get; set; }
        @AuraEnabled public String TabVersionImageName { get; set; }
        
        /* Constructor for initializing wrapper properties */
        public BannerMetadataWrapper(String label, String url, String imageName, String imageNameTab) {
            this.MasterLabel = label;
            this.RedirectURL = url;
            this.ImageName = imageName;
            this.TabVersionImageName = imageNameTab; 
        }
    }
    
}