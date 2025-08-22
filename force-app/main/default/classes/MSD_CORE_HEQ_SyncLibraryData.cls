/**
 * Component Name:      MSD_CORE_HEQ_SyncLibraryData
 * Created By:          Ravi Modi (Focal CXM)
 * @Description:		Used for sync library records
 * Test Class:          MSD_CORE_HEQ_SyncLibraryDataTest
 */
public without sharing class MSD_CORE_HEQ_SyncLibraryData {
	
    /** 
     * @description to sync Resource with Shared user
     * @return Void
    */
    @AuraEnabled
    public static String syncResource() {
        
        String returnstr = '';
        try {
            List<Id> docIds = new List<Id>();
           
            List<String> profileNames = LABEL.MSD_CORE_HEQ_AdminProfile.split(';');

            List<ContentWorkspace> cwList = [
                SELECT Id, Name, CreatedBy.Profile.Name 
                FROM ContentWorkspace 
                WHERE CreatedBy.Profile.Name IN :profileNames
            ];
            System.debug('cwList>>'+cwList);
            System.debug('cwList>>'+cwList.size());

            List<ContentDocumentLink> cdLinkList = new List<ContentDocumentLink>();

            for (ContentWorkspace cw : cwList) {
                System.debug('cww>>>>>'+cw.Name);
                List<Id> memberIds = new List<Id>();
                for (ContentWorkspaceMember cwm : [
                    SELECT MemberId 
                    FROM ContentWorkspaceMember 
                    WHERE ContentWorkspaceId = :cw.Id
                ]) {
                    memberIds.add(cwm.MemberId);
                }

                if (memberIds.isEmpty()) {
                    continue;
                }

            	System.debug('cw.Id>>'+cw.Id);
                for (ContentDocumentLink cdl : [
                    SELECT ContentDocumentId 
                    FROM ContentDocumentLink 
                    WHERE LinkedEntityId = :cw.Id
                ]) {
                    docIds.add(cdl.ContentDocumentId);
                }

                if (docIds.isEmpty()) {
                    continue;
                }

                Set<String> existingLinks = new Set<String>();
                for (ContentDocumentLink existingCdl : [
                    SELECT ContentDocumentId, LinkedEntityId 
                    FROM ContentDocumentLink 
                    WHERE ContentDocumentId IN :docIds AND LinkedEntityId IN :memberIds
                ]) {
                    existingLinks.add(existingCdl.ContentDocumentId + '-' + existingCdl.LinkedEntityId);
                }

                for (Id docId : docIds) {
                    for (Id memberId : memberIds) {
                        String linkKey = docId + '-' + memberId;
                        if (!existingLinks.contains(linkKey)) {
                            ContentDocumentLink newLink = new ContentDocumentLink(
                                ContentDocumentId = docId,
                                LinkedEntityId = memberId,
                                Visibility = 'AllUsers'
                            );
                            cdLinkList.add(newLink);
                        }
                    }
                }
            }

            if (!cdLinkList.isEmpty()) {
                insert cdLinkList;
            }

            returnstr = 'Success';

        } catch (Exception e) {
            System.debug('Exception>>'+e.getMessage() + '---' +e.getLineNumber( ) );
            returnstr = 'Exception>>'+e.getMessage() + '---' +e.getLineNumber( ) ;
        }
        return returnstr;
    }

}