trigger MSD_CORE_HEQ_OrderStatusEmailTrigger on MSD_CORE_HEQ_Order__c (after update) {
    // Call the handler class to process the logic
    MSD_CORE_HEQ_OrderStatusHandler.processOrderStatusChange(Trigger.new, Trigger.oldMap);
}