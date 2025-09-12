trigger VeevaContentDocumentTrigger on ContentDocument (before delete, after delete, before update) {
    
    if(PDS_DocGenController.stopFileTriggers == true) { return; }
    
    new VeevaContentDocumentTriggerHandler().handleTrigger();
}