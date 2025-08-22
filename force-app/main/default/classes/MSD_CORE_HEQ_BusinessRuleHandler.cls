public without sharing class MSD_CORE_HEQ_BusinessRuleHandler {
    
    @AuraEnabled
    public static List<MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptionsMain> getResourceOptions() {
        List<MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptionsMain> lstToBeReturned = new List<MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptionsMain>();
        lstToBeReturned = getOptions(UserInfo.getUserId());
        return lstToBeReturned;
        
    } 
    
    public static List<MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptionsMain> getOptions(Id userId) {
        List<MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptionsMain> lstToBeReturnedFinal = new List<MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptionsMain>();
        
        try {
            List<GroupMember> lstOfPublicGroupUsers = [SELECT id, Group.DeveloperName, UserOrGroup.Name, UserOrGroupId 
                                                       FROM GroupMember
                                                       WHERE UserOrGroupId =:userId];
            System.debug('### lstOfPublicGroupUsers '+lstOfPublicGroupUsers);
            if(lstOfPublicGroupUsers.size()>0) {
                
                List<String> lstOfPublicGroupNames = new List<String>();
                for(GroupMember rec : lstOfPublicGroupUsers) {
                    lstOfPublicGroupNames.add(rec.Group.DeveloperName);                
                }
                
                List<Business_Rule__mdt> lstOfBusinessRules = [SELECT Id, MSD_CORE_HEQ_Add_To_Collection__c, MSD_CORE_HEQ_Customize__c,
                                                               MSD_CORE_HEQ_Download__c, MSD_CORE_HEQ_Email_To_Customer__c, MSD_CORE_HEQ_Print_Read_Only__c,
                                                               MSD_CORE_HEQ_Open__c, MSD_CORE_HEQ_Preview_and_Details__c, MSD_CORE_HEQ_Print_To_Customer__c,
                                                               Resource_Type__c, MSD_CORE_HEQ_Shared_Group_API_Name__c
                                                               FROM Business_Rule__mdt 
                                                               WHERE MSD_CORE_HEQ_Shared_Group_API_Name__c IN:lstOfPublicGroupNames];
                
                System.debug('### lstOfBusinessRules '+lstOfBusinessRules);
                
                
                for(Business_Rule__mdt recIterate : lstOfBusinessRules ) {
                    
                    MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptionsMain recToBeCreated = new MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptionsMain();
                    recToBeCreated.resourceType = recIterate.Resource_Type__c;
                    
                    List<MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions> lstToBeReturned = new List<MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions>();
                    
                    if(recIterate.MSD_CORE_HEQ_Preview_and_Details__c == true) {
                        MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions rec = new MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions();
                        rec.action = 'preview';
                        rec.label = 'Preview & Details';
                        rec.downloadActive = FALSE;
                        rec.externalLinkURL = '';
                        rec.isModelBox = FALSE;
                        lstToBeReturned.add(rec);
                    }
                    if(recIterate.MSD_CORE_HEQ_Download__c == true) {
                        MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions rec = new MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions();
                        rec.action = 'download';
                        rec.label = 'Download';
                        rec.downloadActive = TRUE;
                        rec.externalLinkURL = '';
                        rec.isModelBox = FALSE;
                        lstToBeReturned.add(rec);
                    }                    
                    if(recIterate.MSD_CORE_HEQ_Open__c == true) {
                        MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions rec = new MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions();
                        rec.action = 'openlink';
                        rec.label = 'Open';
                        rec.downloadActive = FALSE;
                        rec.externalLinkURL = '<URL to BE Inserted>';
                        rec.isModelBox = FALSE;
                        lstToBeReturned.add(rec);
                    }
                    if(recIterate.MSD_CORE_HEQ_Email_To_Customer__c == true) {
                        MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions rec = new MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions();
                        rec.action = 'email';
                        rec.label = 'Email to customer';
                        rec.downloadActive = FALSE;
                        rec.externalLinkURL = '';
                        rec.isModelBox = FALSE;
                        lstToBeReturned.add(rec);
                    }
                    if(recIterate.MSD_CORE_HEQ_Customize__c == true) {
                        MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions rec = new MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions();
                        rec.action = 'Customizable';
                        rec.label = 'Customize';
                        rec.downloadActive = FALSE;
                        rec.externalLinkURL = '';
                        rec.isModelBox = FALSE;
                        lstToBeReturned.add(rec);
                    }
                    if(recIterate.MSD_CORE_HEQ_Add_To_Collection__c == true) {
                        MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions rec = new MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions();
                        rec.action = 'addToCollection';
                        rec.label = 'Add to collection';
                        rec.downloadActive = FALSE;
                        rec.externalLinkURL = '<URL to BE Inserted>';
                        rec.isModelBox = TRUE;
                        lstToBeReturned.add(rec);
                    }
                    if(recIterate.MSD_CORE_HEQ_Print_To_Customer__c == true) {
                        MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions rec = new MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions();
                        rec.action = 'print';
                        rec.label = 'Print to customer';
                        rec.downloadActive = FALSE;
                        rec.externalLinkURL = '';
                        rec.isModelBox = FALSE;
                        lstToBeReturned.add(rec);
                    }                 
                    recToBeCreated.lstOfBusinessRuleOptions = lstToBeReturned;
                    lstToBeReturnedFinal.add(recToBeCreated);
                }
            }
        } catch (Exception ex) {
            System.debug('error:'+ ex.getMessage());
            System.debug('errorStackTrace:'+ ex.getStackTraceString());
        }
        
        return lstToBeReturnedFinal;
    }
    
    
    @AuraEnabled
    public static List<MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions> getResourceOptions1(String resId, String resType) {
        List<MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions> lstToBeReturned = new List<MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions>();
        lstToBeReturned = getOptions1(resId, resType, UserInfo.getUserId());
        return lstToBeReturned;
        
    }
    
    public static List<MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions> getOptions1(String resId, String resType, Id userId) {
        
        List<MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions> lstToBeReturnedFinal = new List<MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions>();
        List<ContentVersion> lstOfResources = new List<ContentVersion>();
        
        try {
            lstOfResources = [SELECT id, MSD_CORE_Resource_Type__c, MSD_CORE_HEQ_URL__c 
                              FROM ContentVersion 
                              WHERE Id =:resId AND IsMajorVersion = TRUE AND IsLatest  = TRUE];
            
            List<GroupMember> lstOfPublicGroupUsers = [SELECT id, Group.DeveloperName, UserOrGroup.Name, UserOrGroupId 
                                                       FROM GroupMember
                                                       WHERE UserOrGroupId =:userId];
            
            System.debug('### lstOfPublicGroupUsers '+lstOfPublicGroupUsers);
            if(lstOfPublicGroupUsers.size()>0) {
                
                List<String> lstOfPublicGroupNames = new List<String>();
                for(GroupMember rec : lstOfPublicGroupUsers) {
                    lstOfPublicGroupNames.add(rec.Group.DeveloperName);                
                }
                
                List<Business_Rule__mdt> lstOfBusinessRules = [SELECT Id, MSD_CORE_HEQ_Add_To_Collection__c, MSD_CORE_HEQ_Customize__c,
                                                               MSD_CORE_HEQ_Download__c, MSD_CORE_HEQ_Email_To_Customer__c, 
                                                               MSD_CORE_HEQ_Open__c, MSD_CORE_HEQ_Preview_and_Details__c, MSD_CORE_HEQ_Print_To_Customer__c,
                                                               Resource_Type__c, MSD_CORE_HEQ_Shared_Group_API_Name__c
                                                               FROM Business_Rule__mdt 
                                                               WHERE MSD_CORE_HEQ_Shared_Group_API_Name__c IN:lstOfPublicGroupNames
                                                               AND Resource_Type__c =:resType];
                
                System.debug('### lstOfBusinessRules '+lstOfBusinessRules);
                
                if(lstOfBusinessRules.size()>0) {
                    Business_Rule__mdt recIterate = lstOfBusinessRules[0];
                    
                    if(recIterate.MSD_CORE_HEQ_Download__c == true) {
                        MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions rec = new MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions();
                        rec.action = 'download';
                        rec.label = 'Download';
                        rec.downloadActive = TRUE;
                        rec.externalLinkURL = '';
                        rec.isModelBox = FALSE;
                        lstToBeReturnedFinal.add(rec);
                    }
                    if(recIterate.MSD_CORE_HEQ_Preview_and_Details__c == true) {
                        MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions rec = new MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions();
                        rec.action = 'preview';
                        rec.label = 'Preview & details';
                        rec.downloadActive = FALSE;
                        rec.externalLinkURL = '';
                        rec.isModelBox = FALSE;
                        lstToBeReturnedFinal.add(rec);
                    }
                    if(recIterate.MSD_CORE_HEQ_Open__c == true) {
                        MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions rec = new MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions();
                        rec.action = 'openlink';
                        rec.label = 'Open';
                        rec.downloadActive = FALSE;
                        rec.externalLinkURL = lstOfResources.size()>0?lstOfResources[0].MSD_CORE_HEQ_URL__c:'';
                        rec.isModelBox = FALSE;
                        lstToBeReturnedFinal.add(rec);
                    }
                    if(recIterate.MSD_CORE_HEQ_Email_To_Customer__c == true) {
                        MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions rec = new MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions();
                        rec.action = 'email';
                        rec.label = 'Email to customer';
                        rec.downloadActive = FALSE;
                        rec.externalLinkURL = '';
                        rec.isModelBox = FALSE;
                        lstToBeReturnedFinal.add(rec);
                    }
                    if(recIterate.MSD_CORE_HEQ_Customize__c == true) {
                        MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions rec = new MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions();
                        rec.action = 'Customizable';
                        rec.label = 'Customize';
                        rec.downloadActive = FALSE;
                        rec.externalLinkURL = '';
                        rec.isModelBox = FALSE;
                        lstToBeReturnedFinal.add(rec);
                    }
                    if(recIterate.MSD_CORE_HEQ_Add_To_Collection__c == true) {
                        MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions rec = new MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions();
                        rec.action = 'addToCollection';
                        rec.label = 'Add to collection';
                        rec.downloadActive = FALSE;
                        rec.externalLinkURL = '';
                        rec.isModelBox = TRUE;
                        lstToBeReturnedFinal.add(rec);
                    }
                    if(recIterate.MSD_CORE_HEQ_Print_To_Customer__c == true) {
                        MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions rec = new MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions();
                        rec.action = 'print';
                        rec.label = 'Print to customer';
                        rec.downloadActive = FALSE;
                        rec.externalLinkURL = '';
                        rec.isModelBox = FALSE;
                        lstToBeReturnedFinal.add(rec);
                    }
                }
            }
        } catch (Exception ex) {
            System.debug('error:'+ ex.getMessage());
            System.debug('errorStackTrace:'+ ex.getStackTraceString());
        }
        
        return lstToBeReturnedFinal;
    }

    @AuraEnabled
    public static List<MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions> getMenuOption() {
        List<MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions> lstToBeReturnedFinal = new List<MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions>();
    
        try {
            Id userId = UserInfo.getUserId();
            System.debug('User ID==> ' + userId);
            List<User> lstOfUsers = [SELECT Id, Profile.Name, Username FROM User WHERE Id = :userId];
            System.debug('Queried Users==> ' + lstOfUsers);
            User currentUser = (lstOfUsers.size() > 0) ? lstOfUsers[0] : null;
            System.debug('Current User==> ' + currentUser);

            // Determine if the user has a 'Customer' profile
            Boolean isCustomerProfile = (currentUser != null && currentUser.Profile.Name == System.Label.MSD_CORE_HEQ_CustomerProfile);
            System.debug('Is Customer Profile==> ' + isCustomerProfile);

            List<Business_Rule__mdt> lstOfBusinessRules = [
                    SELECT Id, MSD_CORE_HEQ_Add_To_Collection__c, MSD_CORE_HEQ_Customize__c,
                           MSD_CORE_HEQ_Download__c, MSD_CORE_HEQ_Email_To_Customer__c, 
                           MSD_CORE_HEQ_Open__c, MSD_CORE_HEQ_Preview_and_Details__c,
                           MSD_CORE_HEQ_Print_Read_Only__c,
                           MSD_CORE_HEQ_Print_To_Customer__c, MSD_CORE_HEQ_Shared_Group_API_Name__c,
                           Resource_Type__c, MSD_CORE_Is_Customer__c, MSD_CORE_Is_Active__c
                    FROM Business_Rule__mdt 
                    WHERE MSD_CORE_Is_Active__c = true AND MSD_CORE_Is_Customer__c = :isCustomerProfile
                ];
                System.debug('Business Rules==> ' + lstOfBusinessRules);
                if(lstOfBusinessRules.size()>0){
                    String usernamesLabel = LABEL.MSD_CORE_HEQ_Read_Only_Profile;
                    List<String> readOnlyUsernames = new List<String>();

                    if (usernamesLabel.contains(';')) {
                        readOnlyUsernames = usernamesLabel.split(';');
                    } else if (!String.isEmpty(usernamesLabel)) {
                        readOnlyUsernames.add(usernamesLabel);
                    }

                    for (Business_Rule__mdt rule : lstOfBusinessRules) {
                        if (rule.MSD_CORE_HEQ_Preview_and_Details__c) {
                            lstToBeReturnedFinal.add(createOption('preview', 'Preview & details', false, '', false, rule.Resource_Type__c));
                        }
                        if (rule.MSD_CORE_HEQ_Download__c) {
                            lstToBeReturnedFinal.add(createOption('download', 'Download', true, '', false, rule.Resource_Type__c));
                        }                        
                        if (rule.MSD_CORE_HEQ_Open__c) {
                            lstToBeReturnedFinal.add(createOption('openlink', 'Open', false, '', false, rule.Resource_Type__c));
                        }
                        if (rule.MSD_CORE_HEQ_Email_To_Customer__c) {
                            lstToBeReturnedFinal.add(createOption('email', 'Email to customer', false, '', false, rule.Resource_Type__c));
                        }
                        if (rule.MSD_CORE_HEQ_Customize__c) {
                            lstToBeReturnedFinal.add(createOption('Customizable', 'Customize', false, '', false, rule.Resource_Type__c));
                        }
                        if (rule.MSD_CORE_HEQ_Add_To_Collection__c) {
                            lstToBeReturnedFinal.add(createOption('addToCollection', 'Add to collection', false, '', true, rule.Resource_Type__c));
                        }
                        // if (rule.MSD_CORE_HEQ_Print_To_Customer__c && currentUser.Profile.Name != LABEL.MSD_CORE_HEQ_Read_Only_Profile) {
                        //     lstToBeReturnedFinal.add(createOption('print', 'Print to customer', false, '', false, rule.Resource_Type__c));
                        // }
                        // if (rule.MSD_CORE_HEQ_Print_Read_Only__c && currentUser.Profile.Name == LABEL.MSD_CORE_HEQ_Read_Only_Profile){
                        //     lstToBeReturnedFinal.add(createOption('print', 'Print (Read only)', false, '', false, rule.Resource_Type__c));
                        // }
                        if (rule.MSD_CORE_HEQ_Print_To_Customer__c) {
                            lstToBeReturnedFinal.add(createOption('print', 'Print to customer', false, '', false, rule.Resource_Type__c));
                        }

                        if (rule.MSD_CORE_HEQ_Print_Read_Only__c && readOnlyUsernames.contains(currentUser.Username)) {
                            lstToBeReturnedFinal.add(createOption('print', 'Print (Read only)', false, '', false, rule.Resource_Type__c));
                        }

                    }
                }

            
        } catch (Exception ex) {
            System.debug('error: ' + ex.getMessage());
            System.debug('errorStackTrace: ' + ex.getStackTraceString());
        }
        
        return lstToBeReturnedFinal;
    }
    
    private static MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions createOption(
    String action, String label, Boolean downloadActive, String externalLinkURL, Boolean isModelBox, String resourceType
    ) {
        MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions option = new MSD_CORE_HEQ_BusinessRuleHandler.BusinessRuleOptions();
        option.action = action;
        option.label = label;
        option.downloadActive = downloadActive;
        option.externalLinkURL = externalLinkURL;
        option.isModelBox = isModelBox;
        option.resourceType = resourceType;
        return option;
    }

    @AuraEnabled
    public static MSD_CORE_HEQ_BusinessRuleHandler.TBTValues getTBTredirectValues(String cvId) {
        List<ContentVersion> lstOfCV = new List<ContentVersion>();
        MSD_CORE_HEQ_BusinessRuleHandler.TBTValues returnValue = new MSD_CORE_HEQ_BusinessRuleHandler.TBTValues();
         
        try {
            lstOfCV = [SELECT Id, MSD_CORE_HEQ_Associated_Template__c, MSD_CORE_HEQ_Parent_Template_Id__c, MSD_CORE_HEQ_Associated_Template__r.MSD_CORE_Status__c, MSD_CORE_HEQ_Associated_Template__r.MSD_CORE_HEQ_Resource_Status__c  FROM ContentVersion WHERE Id=:cvId AND IsMajorVersion = TRUE AND IsLatest  = TRUE];
            if(lstOfCV.size()>0) {
                if(lstOfCV[0].MSD_CORE_HEQ_Associated_Template__c  != NULL){
                    List<User> lstOfUser = [SELECT Id, Profile.Name FROM User where Id = : UserInfo.getUserId()];
                    String retVal = '';
                    if(lstOfCV[0].MSD_CORE_HEQ_Associated_Template__r.MSD_CORE_Status__c == 'PUBLISHED'|| lstOfCV[0].MSD_CORE_HEQ_Associated_Template__r.MSD_CORE_HEQ_Resource_Status__c == 'PUBLISHED') {
                        retVal = MSD_CORE_HEQ_TBTTemplateServiceHandler.cloneTemplate(lstOfCV[0].MSD_CORE_HEQ_Parent_Template_Id__c, UserInfo.getUserId());
                    } else if(lstOfCV[0].MSD_CORE_HEQ_Associated_Template__r.MSD_CORE_HEQ_Resource_Status__c == 'DRAFT') {
                        retVal = MSD_CORE_HEQ_TBTTemplateServiceHandler.cloneTemplate(lstOfCV[0].MSD_CORE_HEQ_Associated_Template__c, UserInfo.getUserId());
                    } else {
                        retVal = MSD_CORE_HEQ_TBTTemplateServiceHandler.cloneTemplate(lstOfCV[0].MSD_CORE_HEQ_Associated_Template__c, UserInfo.getUserId());
                    }
                    
                    if(retVal != '' && retVal.contains(';')) {
                        List<String> lstOfVal = new List<String>();
                        lstOfVal = retVal.split(';');
                        if(lstOfVal.size()>0) {
                            returnValue.clonedTemplateId = lstOfVal[0];
                            returnValue.jobCode = lstOfVal[1];
                            if(lstOfUser.size() > 0 ) {
                                if(lstOfUser[0].Profile.Name == 'HEQ Customer') {
                                    returnValue.userRole = 'CU';
                                } else {
                                    returnValue.userRole = 'AE';    
                                }
                            }
                        }
                    }
                }
                else{
                    throw new GenericException('Missing Associated Template Id Value');
                }
                
            }
        } catch (Exception ex) {
            System.debug('error:'+ ex.getMessage());
            System.debug('errorStackTrace:'+ ex.getStackTraceString());
            throw ex;
        }
        return returnValue;
    }
    
    public class TBTValues {
        @AuraEnabled
        Public String clonedTemplateId = '';
        @AuraEnabled
        Public String jobCode = '';
        @AuraEnabled
        Public String userRole = '';
    }
    
    public class BusinessRuleOptionsMain {
        @AuraEnabled
        Public String resourceType;
        @AuraEnabled
        Public List<BusinessRuleOptions> lstOfBusinessRuleOptions;
    }
    
    public class BusinessRuleOptions {
        @AuraEnabled
        Public String action;
        @AuraEnabled
        Public String label;
        @AuraEnabled
        Public Boolean downloadActive;
        @AuraEnabled
        Public String externalLinkURL;    
        @AuraEnabled
        Public Boolean isModelBox;    
        @AuraEnabled
        Public String resourceType;    
        
    }
}