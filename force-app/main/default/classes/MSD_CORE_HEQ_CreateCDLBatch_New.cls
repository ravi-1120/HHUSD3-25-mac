public class MSD_CORE_HEQ_CreateCDLBatch_New implements Database.Batchable<sObject> {
    
    // Start method: Query CollaborationGroup records based on group names
    public Database.QueryLocator start(Database.BatchableContext BC) {
        // Query the CollaborationGroup IDs for the given group names
        // Load group names from the custom label and split them into a list
        List<String> groupNames = new List<String>();
        
        if (Label.MSD_CORE_HEQ_CollabGroupNames != NULL) {
            groupNames = Label.MSD_CORE_HEQ_CollabGroupNames.split(';');
        }
        
        if(groupNames != NULL && groupNames.size() > 0){
            String query = 'SELECT Id, Name FROM CollaborationGroup WHERE Name IN: groupNames';
            return Database.getQueryLocator(query);
        }
        else{
            return Database.getQueryLocator('SELECT Id, Name FROM CollaborationGroup WHERE Name = NULL');
        }
        
    }
    
    public void execute(Database.BatchableContext BC, List<CollaborationGroup> scope) {
        
        system.debug('scope--->>>'+scope.size());
        Set<Id> setOfUserIds = new Set<Id>();
        //SOQL 1
        
        Map<Id, CollaborationGroup> collabGroupMap = new Map<Id, CollaborationGroup>(scope);
        System.debug('### 1 collabGroupMap '+collabGroupMap );
        
        //SOQL 2
        
        List<CollaborationGroupMember> collabGroupMemberList = [SELECT Id, MemberId, CollaborationGroupId 
                                                                FROM CollaborationGroupMember 
                                                                WHERE CollaborationGroupId in: collabGroupMap.keyset()];
        
        System.debug('### 2 collabGroupMemberList '+collabGroupMemberList );
        
        Map<Id, CollaborationGroupMember> mapOfCollabGroupMembers = new Map<ID, CollaborationGroupMember>(collabGroupMemberList);
        Map<Id, Set<Id>> mapOfgroupIdAndMemberIds = new Map<Id, Set<Id>>();
        for(CollaborationGroupMember recMember : mapOfCollabGroupMembers.values()) {
            if(mapOfgroupIdAndMemberIds.containsKey(recMember.CollaborationGroupId)) {
                mapOfgroupIdAndMemberIds.get(recMember.CollaborationGroupId).add(recMember.MemberId);
            } else {
                mapOfgroupIdAndMemberIds.put(recMember.CollaborationGroupId, new Set<Id> {recMember.MemberId});
            }
            setOfUserIds.add(recMember.MemberId);
        }
        
        System.debug('### 3 mapOfgroupIdAndMemberIds '+mapOfgroupIdAndMemberIds ); 
        
        // SOQL 3
        Map<Id, ContentDocumentLink> mapOfContentDocLinksOfGroups = new Map<Id, ContentDocumentLink>([SELECT Id, ContentDocumentId, LinkedEntityId
                                                                                                      FROM ContentDocumentLink 
                                                                                                      WHERE LinkedEntityId IN: collabGroupMap.keySet()]);
		Set<String> setOfTemp1 = new Set<String>();
        Set<String> setOfTemp2 = new Set<String>();
        
        for(ContentDocumentLink recTemp1 : mapOfContentDocLinksOfGroups.values()) {
            setOfTemp1.add(recTemp1.ContentDocumentId);
        }
        
        System.debug('### 4.a setOfTemp1 '+ setOfTemp1); 
        System.debug('### 4.a setOfTemp1 size '+ setOfTemp1.size()); 
        
		System.debug('### 4 mapOfContentDocLinksOfGroups '+ mapOfContentDocLinksOfGroups); 
        
        // SOQL 4
        Map<Id, ContentDocumentLink> mapOfContentDocLinksOfGroupMembers = new Map<Id, ContentDocumentLink>([SELECT Id, ContentDocumentId, LinkedEntityId
                                                                                                            FROM ContentDocumentLink 
                                                                                                            WHERE LinkedEntityId IN: setOfUserIds]);
        
        for(ContentDocumentLink recTemp1 : mapOfContentDocLinksOfGroupMembers.values()) {
            setOfTemp2.add(recTemp1.LinkedEntityId);
        }
        
        System.debug('### 4.b setOfTemp2 '+ setOfTemp2);
		System.debug('### 4.b setOfTemp2 size '+ setOfTemp2.size());
        
        System.debug('### 5 mapOfContentDocLinksOfGroupMembers '+ mapOfContentDocLinksOfGroupMembers);
        
        Set<String> setOfHash = new Set<String>();
        
        // SET 5
        
        for(ContentDocumentLink recCDL : mapOfContentDocLinksOfGroupMembers.values()) {
            setOfHash.add(String.valueOf(recCDL.LinkedEntityId)+String.valueOf(recCDL.ContentDocumentId));
        }
        
        System.debug('### 6 setOfHash '+setOfHash );
        System.debug('### 6 setOfHash size '+setOfHash.size());
        
        List<ContentDocumentLink> contentDocLinksToCreate = new List<ContentDocumentLink>();
        for(ContentDocumentLink rec1 : mapOfContentDocLinksOfGroups.values()) {
            System.debug('### 7 rec1 '+ rec1);
            for(String rec2 : setOfTemp2) {
                System.debug('### 8 rec2 '+ rec2);
                System.debug('### 9 '+ rec1);
                if(!setOfHash.contains(String.valueOf(rec2)+String.valueOf(rec1.ContentDocumentId))
                   && mapOfgroupIdAndMemberIds.get(rec1.LinkedEntityId).contains(rec2)) {
                       
                       ContentDocumentLink cdlNew = new ContentDocumentLink();
                       cdlNew.ContentDocumentId = rec1.ContentDocumentId;
                       cdlNew.LinkedEntityId = rec2;
                       contentDocLinksToCreate.add(cdlNew);
                       System.debug('### 10 contentDocLinksToCreate '+contentDocLinksToCreate );
                   }
            }
        }
        
        system.debug('contentDocLinksToCreate--->>' + contentDocLinksToCreate);
        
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