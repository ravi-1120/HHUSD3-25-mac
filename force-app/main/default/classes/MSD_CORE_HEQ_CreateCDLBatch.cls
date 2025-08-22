/**
* @File Name : MSD_CORE_HEQ_CreateCDLBatch.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : January 27, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | January 27, 2025 |   | Initial Version
**/

public class MSD_CORE_HEQ_CreateCDLBatch implements Database.Batchable<SObject>, Database.Stateful {
    Public Map<Id, Set<Id>> mapOfUserToCDL;
    Public Database.SaveResult[] results;
    // Start method: Query CollaborationGroup records based on group names
    public Database.QueryLocator start(Database.BatchableContext BC) {
        // Query the CollaborationGroup IDs for the given group names
        // Load group names from the custom label and split them into a list
        List<String> groupNames = new List<String>();
        
        if(mapOfUserToCDL == NULL){
            mapOfUserToCDL = new Map<Id, Set<Id>>();
        }
        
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
        map<Id, CollaborationGroup> collabGroupMap = new Map<Id, CollaborationGroup>(scope);
        List<ContentDocumentLink> contentDocLinksToCreate = new List<ContentDocumentLink>();
        List<ContentDocumentLink> contentDocLinkList = [SELECT ContentDocumentId, LinkedEntityId 
                                                        FROM ContentDocumentLink
                                                        WHERE LinkedEntityId IN :collabGroupMap.keyset()];
        system.debug('contentDocLinkList--->>>'+contentDocLinkList.size());
        
        List<CollaborationGroupMember> collabGroupMemberList = [SELECT MemberId, CollaborationGroupId 
                                                                FROM CollaborationGroupMember 
                                                                WHERE CollaborationGroupId in: collabGroupMap.keyset()];
        
        system.debug('collabGroupMemberList--->>>'+collabGroupMemberList.size()); 
        for(CollaborationGroupMember member : collabGroupMemberList){            
            for(ContentDocumentLink cdl : contentDocLinkList){
                system.debug('mapOfUserToCDL--->>>'+mapOfUserToCDL.size());
                if(mapOfUserToCDL.containsKey(member.MemberId)){
                    system.debug('mapOfUserToCDL--->>>'+mapOfUserToCDL.get(member.MemberId));
                    Set<Id> existingCDLSet = mapOfUserToCDL.get(member.MemberId);
                    if(!existingCDLSet.contains(cdl.ContentDocumentId)){
                        ContentDocumentLink cdlNew = new ContentDocumentLink();
                        cdlNew.ContentDocumentId = cdl.ContentDocumentId;
                        cdlNew.LinkedEntityId = member.MemberId;
                        contentDocLinksToCreate.add(cdlNew);
                        system.debug('contentDocLinksToCreate--->>>'+contentDocLinksToCreate); 
                        existingCDLSet.add(cdl.ContentDocumentId);
                        mapOfUserToCDL.put(member.MemberId, existingCDLSet);
                    }
                    
                }
                else{
                    ContentDocumentLink cdlNew = new ContentDocumentLink();
                    cdlNew.ContentDocumentId = cdl.ContentDocumentId;
                    cdlNew.LinkedEntityId = member.MemberId;
                    contentDocLinksToCreate.add(cdlNew);
                    system.debug('contentDocLinksToCreate--->>>'+contentDocLinksToCreate); 
                    Set<Id> newCDLSet = new Set<Id>();
                    newCDLSet.add(cdl.LinkedEntityId);
                    mapOfUserToCDL.put(member.MemberId, newCDLSet);
                }
                
            }
            
        }
        
        system.debug('contentDocLinksToCreate--->>' + contentDocLinksToCreate.size());
        
        if(contentDocLinksToCreate.size() > 0){
            if(results == Null){
                results = Database.insert(contentDocLinksToCreate, false);
            }
            else{
                results.addAll(Database.insert(contentDocLinksToCreate, false));
            }
        }
        
        for(integer i = 0; i< results.size(); i++){
            System.debug('Result ->' + results[i] +'\n');
        }
        
    }
    
    // Finish method: Send email or log status (optional)
    public void finish(Database.BatchableContext BC) {        
        System.debug('Batch process completed.');       
    }
}