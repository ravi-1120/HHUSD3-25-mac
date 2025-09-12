/**
 * Component Name:      ContentDocumentLinkTrigger
 * Created By:          Ravi Modi (Focal CXM)
 * Description:         Used for updating permission of ContentDocumentLink
 * Test Class:          ContentDocumentLinkTriggerHandlerTest
 */

trigger ContentDocumentLinkTrigger on ContentDocumentLink (before insert , after insert, after delete) {
    
    if(PDS_DocGenController.stopFileTriggers == true) { return; }
    
    ContentDocumentLinkTriggerHandler handler = new ContentDocumentLinkTriggerHandler(trigger.new, trigger.old, trigger.isInsert);
    if(trigger.isBefore){
        if(trigger.isInsert){
            System.debug('In Trigger Before Insert');
            handler.beforeInsertEvent();
        }
    }
    if(trigger.isAfter){
        if(trigger.isInsert){
            System.debug('In Trigger After Insert');
            handler.afterInsertEvent();
        }else if (Trigger.isDelete) {
            //handler.handleAfterDelete();
        }
    }
}