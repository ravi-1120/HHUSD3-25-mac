trigger MSD_CORE_HEQ_Order_Trigger on MSD_CORE_HEQ_Order__c (before insert,after insert, after update) {
   // if(!System.isBatch()){
        // Call the handler class to process the logic
        if(Trigger.isBefore){
            if(Trigger.isInsert){
                MSD_CORE_HEQ_OrderStatusHandler.updateOrderStatus(Trigger.new);
            }
        }
        if(Trigger.isAfter){
            if(Trigger.isinsert){
                System.debug('MSD_CORE_HEQ_OrderStatusHandler.CustomerTandCemail called');
                MSD_CORE_HEQ_OrderStatusHandler.CustomerTandCemail(Trigger.new);
                System.debug('CustomerTandCemail.new called==>' + Trigger.new);
                MSD_CORE_HEQ_OrderStatusHandler.UnregisteredTandCemail(Trigger.new);
                System.debug('UnregisteredTandCemail.new called==>' + Trigger.new);
            }else if(Trigger.isUpdate){
                MSD_CORE_HEQ_OrderStatusHandler.processOrderStatusChange(Trigger.new, Trigger.oldMap);
            }
        }
    //}
}