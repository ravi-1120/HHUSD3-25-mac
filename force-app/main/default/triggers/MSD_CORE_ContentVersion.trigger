/**
* Component Name:      MSD_CORE_ContentVersion
* Created By:          Ravi Modi (Focal CXM)
* Description:         
* Test Class:          
*/
trigger MSD_CORE_ContentVersion on ContentVersion (before insert, after update) {
    
    if(PDS_DocGenController.stopFileTriggers == true) { return; }
    
    MSD_CORE_ContentVersionTriggerHandler handler = new MSD_CORE_ContentVersionTriggerHandler(trigger.new, trigger.isInsert, trigger.old, trigger.isUpdate, Trigger.newMap, Trigger.oldMap);
    if(trigger.isBefore){
        if(trigger.isInsert){
            System.debug('### We are Here ');
            handler.beforeInsertEvent(Trigger.new);
        }
    }
    if(trigger.isAfter){
        if(trigger.isInsert){
            handler.afterInsertEvent();
        } else if(trigger.isUpdate && !MSD_CORE_ContentVersionTriggerHandler.recursionControllerFulfillment && !MSD_CORE_ContentVersionTriggerHandler.isSyncJobRun){
            handler.afterUpdateEvent(Trigger.newMap, Trigger.oldMap);
            /*handler.updateFulfillmentMethod(Trigger.newMap, Trigger.oldMap);
            handler.updateLangaugeMapperForCustomizableResources(Trigger.newMap, Trigger.oldMap);*/
        }
    }
}