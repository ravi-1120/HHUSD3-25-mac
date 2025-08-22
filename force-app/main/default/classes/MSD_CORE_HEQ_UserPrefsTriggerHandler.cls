/**
* @File Name : MSD_CORE_HEQ_UserPrefsTriggerHandler.cls
* @Description : Handles the T&C accpetance updates and dependent actions
* @Author : Ambadas Joshi
* @Last Modified By : 
* @Last Modified On : January 23, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | January 23, 2025 |   | Initial Version
**/

public class MSD_CORE_HEQ_UserPrefsTriggerHandler {
	public static void reSubmitCustomerOrders(Map<id, MSD_CORE_HEQ_UserPreference__c> oldUserPrefMap, Map<id, MSD_CORE_HEQ_UserPreference__c> newUserPrefMap){
		List<Id> orderIdList = new List<Id>();
		List<Id> custIdList = new List<Id>();
		for(Id userPrefId : newUserPrefMap.keyset()){
			MSD_CORE_HEQ_UserPreference__c oldUserPrefRec = oldUserPrefMap.get(userPrefId);
			MSD_CORE_HEQ_UserPreference__c newUserPrefRec = newUserPrefMap.get(userPrefId);
			System.debug('oldUserPrefRec>>>>>'+oldUserPrefRec);
			System.debug('newUserPrefRec>>>>>'+newUserPrefRec);
			if(oldUserPrefRec.MSD_CORE_Accepted_T_C__c != newUserPrefRec.MSD_CORE_Accepted_T_C__c && newUserPrefRec.MSD_CORE_Accepted_T_C__c){
				System.debug('>>>custIdList.>>>>');
				custIdList.add(newUserPrefRec.MSD_CORE_User__c);
			}
		}

		System.debug('custIdList>>>>'+custIdList);

		// map<Id, MSD_CORE_HEQ_Order__c> orderMap = new Map<Id, MSD_CORE_HEQ_Order__c>([SELECT Id from MSD_CORE_HEQ_Order__c WHERE MSD_CORE_Customer__c in: custIdList]);
		// List<Id> orderList = new List<Id>();
		// orderList.addAll(orderMap.keyset());
		// MSD_CORE_HEQ_Print_IntegrationHandler.submitOrder(orderList);

		// List<MSD_CORE_HEQ_Order__c> orderList = [SELECT Id, MSD_CORE_Integration_Status__c, MSD_CORE_Order_Failure_Reason__c FROM MSD_CORE_HEQ_Order__c WHERE MSD_CORE_Customer__c =: custIdList];
        // System.debug('orderList>>>'+orderList);
        // List<Id> lstOrderId = new List<Id>();
        // // Collect order IDs and update the integration status field
        // if (orderList != NULL && orderList.size() > 0) {
        //     for (MSD_CORE_HEQ_Order__c order : orderList) {
        //         If(order.MSD_CORE_Integration_Status__c == 'T&C acceptance pending'){
        //             order.MSD_CORE_Integration_Status__c = 'T&C accepted';
        //             order.MSD_CORE_Order_Failure_Reason__c = null;
        //             lstOrderId.add(order.Id);
        //         }
        //     }
            
        //     // Update the orders with the new status
        //     update orderList;
            
        //     // Submit the orders
        //     System.debug('orderIdList???>>>>'+lstOrderId);
        //     if(lstOrderId.size()>0){
        //         System.debug('Inside IFFFFFFFFFFFFFFFFFFFFFF');
        //         MSD_CORE_HEQ_Print_IntegrationHandler.submitOrder(lstOrderId);
        //     }
        // }

	}

}