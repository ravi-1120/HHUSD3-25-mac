public class MSD_CORE_HEQ_CreateCDLBatchForGroups implements Database.Batchable<MSD_CORE_HEQ_CDL_Iterator_Wrapper> {
    
    // Start method: Query CollaborationGroup records based on group names
    public Iterable<MSD_CORE_HEQ_CDL_Iterator_Wrapper> start(Database.BatchableContext BC) {
        return new MSD_CORE_HEQ_CDL_Iterable();
    }
    
    public void execute(Database.BatchableContext BC, List<MSD_CORE_HEQ_CDL_Iterator_Wrapper> scope) {
        
        system.debug('scope--->>>'+scope.size());
        system.debug('scope--->>>'+scope);
        
        Set<Id> setOfLinkedEntityIds = new Set<Id>();
        Set<Id> setOfContentDocIds = new Set<Id>();
        for(MSD_CORE_HEQ_CDL_Iterator_Wrapper rec : scope) {
            setOfLinkedEntityIds.add(rec.memberId);
            setOfContentDocIds.addAll(rec.setOfCDLIds);
        }
        
        Map<Id, ContentDocumentLink> mapOfContentDocLinksOfGroupMembers = new Map<Id, ContentDocumentLink>([SELECT Id, ContentDocumentId, LinkedEntityId
                                                                                                            FROM ContentDocumentLink 
                                                                                                            WHERE LinkedEntityId IN: setOfLinkedEntityIds
                                                                                                            AND ContentDocumentId IN:setOfContentDocIds]);
        
        Set<String> setOfHash = new Set<String>();
        List<ContentDocumentLink> contentDocLinksToCreate = new List<ContentDocumentLink>();
        
        for(ContentDocumentLink recCDL : mapOfContentDocLinksOfGroupMembers.values()) {
            setOfHash.add(String.valueOf(recCDL.LinkedEntityId)+String.valueOf(recCDL.ContentDocumentId));
            System.debug('### Hash Value '+String.valueOf(recCDL.LinkedEntityId)+String.valueOf(recCDL.ContentDocumentId));
        }
        
        for(MSD_CORE_HEQ_CDL_Iterator_Wrapper rec : scope) {
            for(Id recId : rec.setOfCDLIds) {
                System.debug('### Hash Value Loop '+setOfHash.contains(String.valueOf(rec.memberId)+String.valueOf(recId)));
                if(!setOfHash.contains(String.valueOf(rec.memberId)+String.valueOf(recId))) {
                    ContentDocumentLink cdlNew = new ContentDocumentLink();
                    cdlNew.ContentDocumentId = recId;
                    cdlNew.LinkedEntityId = rec.memberId;
                    contentDocLinksToCreate.add(cdlNew);
                }
            }
        }
        
        List<Database.saveResult> srList = new List<Database.saveResult>();
        if(contentDocLinksToCreate.size() > 0) {
            srList = Database.insert(contentDocLinksToCreate, false);
            for (Database.SaveResult sr : srList) {
                if (sr.isSuccess()) {
                    System.debug('Successfully inserted CDL . CDL ID: ' + sr.getId());
                }
                else {
                    // Operation failed, so get all errors                
                    for(Database.Error err : sr.getErrors()) {
                        System.debug('The following error has occurred.');                    
                        System.debug(err.getStatusCode() + ': ' + err.getMessage());
                        System.debug('CDL fields that affected this error: ' + err.getFields());
                    }
                }
            }
        }
    }
    
    // Finish method: Send email or log status (optional)
    public void finish(Database.BatchableContext BC) {        
        System.debug('Batch process completed.');       
    }
    
    
}