/**
* @File Name : MSD_CORE_HEQ_AE_REPORTING_Handler.cls
* @description :
* @Author : Rohan Dham
* @Last Modified By :
* @Last Modified On : October 7, 2024
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | October 7, 2024 |   | Initial Version
**/

public class MSD_CORE_HEQ_AE_REPORTING_Handler {
    
    
    /*
     * @description :
	This method will return the list of 
	1. Resources which are added to the Collection
	2. Resources are shared to the user
	3. Customer User Registration assigned to the AE
	*/
    @AuraEnabled
    public static List<MSD_CORE_HEQ_AE_REPORTING_Handler.ReturnWrapper> getAssetList(){
        Id userId = UserInfo.getUserId();
        List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c> lstContentShadowDocLink = new List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c>();
        lstContentShadowDocLink = [SELECT id, MSD_CORE_HEQ_Type__c, MSD_CORE_HEQ_Asset_Name__c, MSD_CORE_HEQ_Collection__r.CreatedById,
                                   MSD_CORE_HEQ_Collection_Name__c, MSD_CORE_HEQ_Collection_Created_Date__c,
                                   MSD_CORE_HEQ_Collection__c, MSD_CORE_HEQ_Asset_Status__c, MSD_CORE_HEQ_Asset_Type__c, 
                                   MSD_CORE_HEQ_Collection__r.owner.name, MSD_CORE_HEQ_Shared_User_Name__c, 
                                   MSD_CORE_HEQ_Last_Download_Date__c, MSD_CORE_HEQ_Number_Of_Times_Downloaded__c, MSD_CORE_HEQ_Last_Accessed_Date__c  
                                   FROM MSD_CORE_HEQ_Shadow_ContentDocumentLink__c 
                                   WHERE MSD_CORE_HEQ_Collection__r.CreatedById =:userId order by MSD_CORE_HEQ_Collection_Created_Date__c desc];
        
        List<MSD_CORE_HEQ_AE_REPORTING_Handler.ReturnWrapper> lstOfReportsToBeReturned = new List<MSD_CORE_HEQ_AE_REPORTING_Handler.ReturnWrapper>();
        
        MSD_CORE_HEQ_AE_REPORTING_Handler.ReturnWrapper recToBeCreatedReport1 = new MSD_CORE_HEQ_AE_REPORTING_Handler.ReturnWrapper();
        MSD_CORE_HEQ_AE_REPORTING_Handler.ReturnWrapper recToBeCreatedReport2 = new MSD_CORE_HEQ_AE_REPORTING_Handler.ReturnWrapper();
        MSD_CORE_HEQ_AE_REPORTING_Handler.ReturnWrapper recToBeCreatedReport3 = new MSD_CORE_HEQ_AE_REPORTING_Handler.ReturnWrapper();
        
        recToBeCreatedReport1.reportName = 'Resources within a collection';
        recToBeCreatedReport1.lstOfFieldsToBeShown = new List<String>();
        recToBeCreatedReport1.lstContentShadowDocLinkWrapper = new List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c>();
        recToBeCreatedReport1.lstOfFieldsToBeShown.addAll(new List<String>{'Collection name;MSD_CORE_HEQ_Collection_Name__c', 'Collection creation date;MSD_CORE_HEQ_Collection_Created_Date__c', 'Resource name;MSD_CORE_HEQ_Asset_Name__c','Resource status;MSD_CORE_HEQ_Last_Download_Date__c','Resource type;MSD_CORE_HEQ_Asset_Type__c' });
        recToBeCreatedReport1.lstOfRecords = new List<Map<String, Object>>();
        
        recToBeCreatedReport2.reportName = 'Shared collections';
        recToBeCreatedReport2.lstOfFieldsToBeShown = new List<String>();
        recToBeCreatedReport2.lstContentShadowDocLinkWrapper = new List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c>();
        recToBeCreatedReport2.lstOfFieldsToBeShown.addAll(new List<String>{'Collection name;MSD_CORE_HEQ_Collection_Name__c','Resource name;MSD_CORE_HEQ_Asset_Name__c','Shared with;MSD_CORE_HEQ_Shared_User_Name__c','Last accessed;MSD_CORE_HEQ_Last_Accessed_Date__c','Last downloaded;MSD_CORE_HEQ_Last_Download_Date__c','Times downloaded;MSD_CORE_HEQ_Number_Of_Times_Downloaded__c'});
        recToBeCreatedReport2.lstOfRecords = new List<Map<String, Object>>(); 
        
        recToBeCreatedReport3.reportName = 'Customer registration status';
        recToBeCreatedReport3.lstOfFieldsToBeShown = new List<String>();
        recToBeCreatedReport3.lstOfRecords = new List<Map<String, Object>>();
        recToBeCreatedReport3.lstContentShadowDocLinkWrapper = new List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c>();
        recToBeCreatedReport3.lstOfFieldsToBeShown.addAll(new List<String>{'Account name;AccountName','First name;FirstName','Last name;LastName','Email;Email','Accepted T&Cs;IsRegister'});
        
        
        for( MSD_CORE_HEQ_Shadow_ContentDocumentLink__c rec : lstContentShadowDocLink) {
            if(rec.MSD_CORE_HEQ_Type__c == 'Resource Added in Collection') {
                rec.MSD_CORE_HEQ_Last_Download_Date__c = rec.MSD_CORE_HEQ_Asset_Status__c == 'Approved for Distribution'? 'Active':rec.MSD_CORE_HEQ_Asset_Status__c;
                recToBeCreatedReport1.lstContentShadowDocLinkWrapper.add(rec);
            } else if(rec.MSD_CORE_HEQ_Type__c =='Resource Shared via Collection') {
                recToBeCreatedReport2.lstContentShadowDocLinkWrapper.add(rec);        
            }
        }

		recToBeCreatedReport3.lstOfRecords = getCustomerData();
        
        lstOfReportsToBeReturned.add(recToBeCreatedReport2);
        lstOfReportsToBeReturned.add(recToBeCreatedReport1);
        lstOfReportsToBeReturned.add(recToBeCreatedReport3);
        
        return lstOfReportsToBeReturned;
    }
    
    /*
     * @description :
	This method will return the list of 
	1. Customer User Registration assigned to the AE
	*/
    public static List<Map<String, Object>> getCustomerData() {
        
        List<Map<String, Object>> resultList = new List<Map<String, Object>>();
        Map<Id, User> userMap = new Map<Id, User>();
        Map<Id, Boolean> isInvitedMap = new Map<Id, Boolean>();
        List<Id> nonPortalAccountIds = new List<Id>();
        List<Id> portalAccountIds = new List<Id>();
        
        try {  
            List<Id> accountIds = new List<Id>();
            if(Test.isRunningTest()) {
                for(Account recAcc : [SELECT Id FROM Account] ) {
                    accountIds.add(recAcc.Id);
                }
            } else {
            	accountIds = MSD_CORE_FBEAccountMappingHelper.getFBEAccountMapping(UserInfo.getUserId());  
            }
            
            if (accountIds.isEmpty()) {
                return resultList;
            }            
            List<Account> accountList = [SELECT Id, Name, FirstName,MSD_CORE_HEQ_Parent_Account_Name__c, LastName, IsPersonAccount, IsCustomerPortal, MSD_CORE_HEQ_Email__c 
                                         FROM Account 
                                         WHERE Id IN :accountIds];
            
            for (Account acc : accountList) {
                
                if (acc.IsPersonAccount && !acc.IsCustomerPortal) {
                    nonPortalAccountIds.add(acc.Id);
                }
                if(acc.IsPersonAccount && acc.IsCustomerPortal){
                    portalAccountIds.add(acc.Id);
                }
            }
            
            for (User u : [SELECT Id, FirstName, LastName, Name, Email, LastLoginDate, AccountId FROM User WHERE AccountId IN :portalAccountIds]) {
                userMap.put(u.AccountId, u);
            }
            
            if (!nonPortalAccountIds.isEmpty()) {
                for (MSD_CORE_HEQ_UserPreference__c customObject : [SELECT MSD_CORE_Account__c, MSD_CORE_Is_Invited__c FROM MSD_CORE_HEQ_UserPreference__c WHERE MSD_CORE_Account__c IN :nonPortalAccountIds]) {
                    isInvitedMap.put(customObject.MSD_CORE_Account__c, customObject.MSD_CORE_Is_Invited__c);
                }
            }
            
            List<Account> acclist = [SELECT Id, Name, IsCustomerPortal, IsPersonAccount, FirstName, LastName, MSD_CORE_HEQ_Email__c FROM Account WHERE Id =: accountIds];
            for(Account acc : accountList) {
                String accountName = acc.MSD_CORE_HEQ_Parent_Account_Name__c != null && acc.MSD_CORE_HEQ_Parent_Account_Name__c != null ? acc.MSD_CORE_HEQ_Parent_Account_Name__c : 'N/A';
                Map<String, Object> resultMap = new Map<String, Object>();
                
                if (acc.IsPersonAccount && acc.IsCustomerPortal) {
                    User personUser = userMap.get(acc.Id);
                    if (personUser != null) {
                        //resultMap.put('Id', personUser.Id);
                        resultMap.put('FirstName', personUser.FirstName);
                        resultMap.put('LastName', personUser.LastName);
                        //resultMap.put('Name', personUser.Name);
                        resultMap.put('Email', personUser.Email);
                        resultMap.put('IsRegister', 'Yes');
                        resultMap.put('isInvited', 'Sent');
                        resultMap.put('AccountName', accountName);
                        resultList.add(resultMap);
                    }
                } else {
                    // the ones which are coming in the else of below line's if are the one for which we have not sent the invitation yet
                    if(isInvitedMap.get(acc.Id) != NULL) {
                        //resultMap.put('Id', acc.Id);
                        //resultMap.put('FirstName', acc.FirstName); // done now
                        resultMap.put('FirstName', acc.FirstName); // done now
                        resultMap.put('LastName', acc.LastName);
                        resultMap.put('AccountName', accountName);
                        resultMap.put('Email', acc.MSD_CORE_HEQ_Email__c);
                        resultMap.put('IsRegister', 'No');
                        resultMap.put('isInvited', 'Sent');
                        resultList.add(resultMap);
                    } else {
                        resultMap.put('FirstName', acc.FirstName); // done now
                        resultMap.put('LastName', acc.LastName);
                        resultMap.put('AccountName', accountName);
                        resultMap.put('Email', acc.MSD_CORE_HEQ_Email__c);
                        resultMap.put('IsRegister', 'No');
                        resultMap.put('isInvited', 'Invited');
                        resultList.add(resultMap);
                    }
                    //Boolean isInvited = isInvitedMap.get(acc.Id);
                    //resultMap.put('isInvited', isInvited != null ? isInvited : false);
                }
                //resultList.add(resultMap);
            }
            System.debug('resultList>>>>'+resultList);
            
        } catch (Exception e) {
            System.debug('Error getSharedCustomer ::>'+e.getMessage() +'---'+e.getLineNumber());
            resultList = new List<Map<String, Object>> ();
        }
        
        return resultList;
    }
    
    public class ReturnWrapper {
        @AuraEnabled
        public List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c> lstContentShadowDocLinkWrapper;
        @AuraEnabled
        public List<String> lstOfFieldsToBeShown;
        @AuraEnabled
        public String reportName; 
        @AuraEnabled
        public List<Map<String, Object>> lstOfRecords;
        
    }
}