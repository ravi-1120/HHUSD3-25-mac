/**
* @File Name : MSD_CORE_HEQ_UnregisteredCustomerHandler.cls
* @Description : This class handles the order placing for unregistered customers
* @Author : Ambadas Joshi
* @Last Modified By : 
* @Last Modified On : February 3, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | February 3, 2025 |   | Initial Version
**/

public without sharing class MSD_CORE_HEQ_UnregisteredCustomerHandler {
    
    /*Get encrypted account Id*/
    public static string getEncryptedAccountId (String personAccId){
        String encryptedAccId = MSD_CORE_HEQ_AuthController.aesEncryption(personAccId);
        return encryptedAccId;
    }
    
    /*Get decrypted account Id*/
    public static string getDecryptedAccountId (String encryptAccId){
        system.debug('encryptAccId.........>>>'+encryptAccId);
        String decryptedAccId = MSD_CORE_HEQ_AuthController.aesDecryption(encryptAccId);
        system.debug('decryptedAccId.........>>>'+decryptedAccId);
        return decryptedAccId;
    }
    
    /*Check if account is customer*/
    public static boolean isCustomer(String accountId){
        List<Account> accList = [SELECT Id FROM Account WHERE Id =: accountId AND IsPersonAccount = true AND IsCustomerPortal = true];
        if(accList != NULL && accList.size() > 0){
            return true;
        }
        return false;
    }
    
    /*Trigger emails to Person Account email & the Account executive*/
    
    /*Collect the Ids of the records where T&C is accepted*/
    @AuraEnabled
    public static void handleTnCAcceptance(String accId, String orderId)
    {
        String accDecryptId;
        try{
            accDecryptId = getDecryptedAccountId(accId);
            List<MSD_CORE_HEQ_UserPreference__c> userPreferenceList = [SELECT Id FROM MSD_CORE_HEQ_UserPreference__c 
                                                                        WHERE MSD_CORE_Account__c = :accDecryptId AND MSD_CORE_Is_Active__c = true
                                                                        LIMIT 1];

            System.debug('userPreferenceList>>>'+userPreferenceList);
            Set<Id> accIdSet = new Set<Id>();
            if (!userPreferenceList.isEmpty()) {            
                system.debug('=====>>>'+ accDecryptId);                
                accIdSet.add(accDecryptId); 
                MSD_CORE_HEQ_UserPreference__c userPreference = new MSD_CORE_HEQ_UserPreference__c(
                    Id = userPreferenceList[0].Id,
                    MSD_CORE_Account__c = accDecryptId,
                    MSD_CORE_Accepted_T_C__c = true,
                    MSD_CORE_Accepted_T_C_Date__c = System.today(),
                    Unregistered__c = true,
                    MSD_CORE_Is_Active__c = true
                );
                update userPreference;
            }
            processPendingOrders(accIdSet, orderId);
        }
        catch(Exception ex){
            system.debug('Stack trace: ' +ex.getStackTraceString());
            throw ex;
        }
    }
    
    /*process the orders belonging to the unregistered customers*/
    private static void processPendingOrders(Set<Id> accountIdSet, String orderId){
        String cleanedOrderId = orderId.trim().replaceAll(',\\s*$', '');
        List<MSD_CORE_HEQ_Order__c> orderList = [SELECT Id, MSD_CORE_Integration_Status__c, MSD_CORE_Order_Failure_Reason__c, MSD_CORE_Account__r.MSD_CORE_HEQ_Email__c, MSD_CORE_Account__r.FirstName, MSD_CORE_Account__r.LastName FROM MSD_CORE_HEQ_Order__c WHERE MSD_CORE_Account__c in: accountIdSet AND Id = :cleanedOrderId AND MSD_CORE_Integration_Status__c = 'T&C acceptance pending'];
        List<Id> orderIdList = new List<Id>();
        // Collect order IDs and update the integration status field
        if (orderList != NULL && orderList.size() > 0) {
            for (MSD_CORE_HEQ_Order__c order : orderList) {
                order.MSD_CORE_Integration_Status__c = 'T&C accepted';
                order.MSD_CORE_Order_Failure_Reason__c = null;
                order.MSD_CORE_HEQ_Unregistered_Status__c = 'Unregistered and TandC accepted';
                orderIdList.add(order.Id);
            }
            
            // Update the orders with the new status
            update orderList;
            System.debug('orderList==>>' + orderList);
            
            // Submit the orders
            MSD_CORE_HEQ_Print_IntegrationHandler.submitOrder(orderIdList);
        }
    }


    public static map<Id, MSD_CORE_HEQ_UserPreference__c> getUnRegisteredUserPrefRecords(){
        map<Id, MSD_CORE_HEQ_UserPreference__c> unRegUserPrefMap = new map<Id, MSD_CORE_HEQ_UserPreference__c>();
        for(MSD_CORE_HEQ_UserPreference__c userPref: [SELECT Id, MSD_CORE_Account__c, MSD_CORE_Accepted_T_C__c FROM MSD_CORE_HEQ_UserPreference__c
                                                      WHERE Unregistered__c = true AND MSD_CORE_Is_Active__c = true]){
                                                          unRegUserPrefMap.put(userPref.MSD_CORE_Account__c, userPref);
                                                      }
        return unRegUserPrefMap;
    }
}