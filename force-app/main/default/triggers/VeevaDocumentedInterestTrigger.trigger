trigger VeevaDocumentedInterestTrigger on Documented_Interest_vod__c (before insert, before update, before delete) {
    VeevaTriggerHandler handler = new VeevaDocumentedInterestTriggerHandler();
    handler.handleTrigger();
}