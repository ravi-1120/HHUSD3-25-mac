public class MSD_CORE_HEQ_CDL_Iterator implements Iterator<MSD_CORE_HEQ_CDL_Iterator_Wrapper> {
    
    List<MSD_CORE_HEQ_CDL_Iterator_Wrapper> lstToBeReturned = new List<MSD_CORE_HEQ_CDL_Iterator_Wrapper>();
    Integer cdlIndex = -1;
    
    public MSD_CORE_HEQ_CDL_Iterator() {
        List<String> groupNames = new List<String>();
        
        if (Label.MSD_CORE_HEQ_CollabGroupNames != NULL) {
            groupNames = Label.MSD_CORE_HEQ_CollabGroupNames.split(';');
            //groupNames = new List<String> {'ONC OML'};
        }
        system.debug('### groupNames '+groupNames);
        
        if(groupNames != NULL && groupNames.size() > 0){
            
            List<CollaborationGroup> lstOfGroups = [SELECT Id, Name FROM CollaborationGroup WHERE Name IN: groupNames];
            
            Map<Id, CollaborationGroup> collabGroupMap = new Map<Id, CollaborationGroup>(lstOfGroups);
            System.debug('### 1 collabGroupMap '+collabGroupMap );
            
            Map<Id, CollaborationGroupMember> mapOfCollabGroupMember = new Map<Id, CollaborationGroupMember>([SELECT Id, MemberId, CollaborationGroupId 
                                                                                                              FROM CollaborationGroupMember 
                                                                                                              WHERE CollaborationGroupId in: collabGroupMap.keyset()]);
            
            Map<Id, ContentDocumentLink> mapOfContentDocLinksOfGroups = new Map<Id, ContentDocumentLink>([SELECT Id, ContentDocumentId, LinkedEntityId
                                                                                                          FROM ContentDocumentLink 
                                                                                                          WHERE LinkedEntityId IN: collabGroupMap.keySet()]);
            
            system.debug('### mapOfContentDocLinksOfGroups '+mapOfContentDocLinksOfGroups.size());
            system.debug('### mapOfCollabGroupMember '+mapOfCollabGroupMember.size());
            
            Map<Id, Set<Id>> mapTemp = new Map<Id, Set<Id>>();
            Integer count1 = 0;
            Integer count2 = 0;
            List<String> lstOfUserIds = new List<String>();
            List<MSD_CORE_HEQ_CDLForUsers__mdt> lstOfMetadataRecords = new List<MSD_CORE_HEQ_CDLForUsers__mdt>();
            lstOfMetadataRecords = [select id, Label, MSD_CORE_HEQ_IsActive__c, MSD_CORE_HEQ_User_List__c  from MSD_CORE_HEQ_CDLForUsers__mdt WHERE Label = 'Batch Record' and MSD_CORE_HEQ_IsActive__c = true];
            if(lstOfMetadataRecords.size() > 0) {
                lstOfUserIds.addAll(lstOfMetadataRecords[0].MSD_CORE_HEQ_User_List__c.split(';') );
            }
            system.debug('### lstOfUserIds '+lstOfUserIds);
            for(CollaborationGroupMember recTemp : mapOfCollabGroupMember.values()) {
                count1++;
                for(ContentDocumentLink rec : mapOfContentDocLinksOfGroups.values()) {
                    count2++;
                    system.debug('### recTemp.CollaborationGroupId '+recTemp.CollaborationGroupId);
                    system.debug('### rec.LinkedEntityId '+rec.LinkedEntityId);
                    if(recTemp.CollaborationGroupId == rec.LinkedEntityId) {
                        if((lstOfUserIds.size() == 0 || (lstOfUserIds.size() > 0 && lstOfUserIds.contains(String.valueOf(recTemp.MemberId))))) {
                            if(mapTemp.containsKey(recTemp.MemberId)) {
                                Set<Id> setOfTemp = new Set<Id>();
                                setOfTemp = mapTemp.get(recTemp.MemberId);
                                setOfTemp.add(rec.ContentDocumentId);
                                mapTemp.put(recTemp.MemberId, setOfTemp);
                            } else {
                                mapTemp.put(recTemp.MemberId, new Set<Id>{rec.ContentDocumentId});
                            }
                        }
                        
                    }                    
                }
            }
            
            for(Id recItr : mapTemp.keySet()) {
                MSD_CORE_HEQ_CDL_Iterator_Wrapper recWrap = new MSD_CORE_HEQ_CDL_Iterator_Wrapper();
                recWrap.memberId = recItr;
                recWrap.setOfCDLIds = mapTemp.get(recItr);
                lstToBeReturned.add(recWrap);
            }
            
            system.debug('### mapTemp '+mapTemp);
            system.debug('### mapTemp size '+mapTemp.size());
            system.debug('### lstToBeReturned '+lstToBeReturned);
            system.debug('### lstToBeReturned size '+lstToBeReturned.size());
            system.debug('### count1 '+count1);
            system.debug('### count2 '+count2);            
        }        
        
    }
    
    public MSD_CORE_HEQ_CDL_Iterator_Wrapper next() {
        system.debug('### cdlIndex '+cdlIndex);  
        return lstToBeReturned[cdlIndex];
    }
    
    public Boolean hasNext() {
        cdlIndex++;
        system.debug('### cdlIndex '+cdlIndex);  
        system.debug('### lstToBeReturned.size '+lstToBeReturned.size());  
        return lstToBeReturned.size() > cdlIndex;
    }

}