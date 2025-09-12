trigger VeevaContentDocumentLinkTrigger on ContentDocumentLink (before delete, after insert) {
    
    if(PDS_DocGenController.stopFileTriggers == true) { return; }
    
    new VeevaContentDocumentLinkTriggerHandler().handleTrigger();
}