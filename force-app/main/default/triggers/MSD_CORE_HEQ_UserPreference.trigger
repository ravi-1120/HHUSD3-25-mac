trigger MSD_CORE_HEQ_UserPreference on MSD_CORE_HEQ_UserPreference__c (after update) {
    MSD_CORE_HEQ_UserPrefsTriggerHandler.reSubmitCustomerOrders(trigger.oldMap, trigger.newMap);
}