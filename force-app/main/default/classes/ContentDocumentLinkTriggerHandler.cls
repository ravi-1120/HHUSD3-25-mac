/**
 * Component Name:      ContentDocumentLinkTriggerHandler
 * Created By:          Ravi Modi (Focal CXM)
 * @Description  ContentDocumentLinkTriggerHandler Used for updating permission of ContentDocumentLink
 * Test Class:          ContentDocumentLinkTriggerHandlerTest
 */
 
public class ContentDocumentLinkTriggerHandler { 
    List<ContentDocumentLink> recordNewList = new List<ContentDocumentLink>();
    List<ContentDocumentLink> recordOldList = new List<ContentDocumentLink>();
    Boolean isInsert = false;
    public static boolean recursionController = true;

    /* 
    * Component Name:      ContentDocumentLinkTriggerHandler
    @Description ContentDocumentLinkTriggerHandler used for assigining the values 
    */
    public ContentDocumentLinkTriggerHandler(List<ContentDocumentLink> newList, List<ContentDocumentLink> oldList, boolean isInsert) {
        this.recordNewList = newList;
        this.recordOldList = oldList;
        this.isInsert = isInsert;
    }
    
    /**
     * @description beforeInsertEvent Called when record is created
     * @return Void
    */
    public void beforeInsertEvent(){
    	updateUserVisibility();
        if(UserInfo.getUserName() != LABEL.MSD_CORE_HEQ_Integration_Username){  
			List<User> lstOfUser = new List<User>();
			lstOfUser = [SELECT id, ProfileId 
						 FROM USER 
						 WHERE profile.name IN ('MSD CORE HEQ ADMIN') 
						 AND ID = :UserInfo.getuserId()];
			if(lstOfUser.size()>0 || hasHEQPermissionSet()) {
				updateUserVisibilityHEQ();          
			}
        }    
    }

    public static Boolean hasHEQPermissionSet() {
        String permissionSetName = Label.MSD_CORE_HEQ_PermissionSet_Name;
        List<PermissionSetAssignment> psAssignments = [
            SELECT Id
            FROM PermissionSetAssignment
            WHERE AssigneeId = :UserInfo.getuserId()
            AND PermissionSet.Name = :permissionSetName
        ];
        return !psAssignments.isEmpty();
    }

    /**
     * @description updateUserVisibility used for update user visibility access
     * @return Void
    */
    public void updateUserVisibility() {
        for (ContentDocumentLink cd : recordNewList) {
            String sdid = cd.LinkedEntityId;
            if (sdid.startsWith(MSD_CORE_Study_detail__c.sobjecttype.getDescribe().getKeyPrefix())) {
                cd.Visibility = 'AllUsers';
            }
        }
    }

    /**
     * @description updateUserVisibilityHEQ used for update user visibility access (HEQ Portal)
     * @return Void
    */
    public void updateUserVisibilityHEQ() {
        for (ContentDocumentLink cd : recordNewList) {
            String sdid = cd.LinkedEntityId;
            if (sdid.startsWith(MSD_CORE_HEQ_Search_Category__c.sobjecttype.getDescribe().getKeyPrefix()) || sdid.startsWith(MSD_CORE_HEQ_Collection__c.sobjecttype.getDescribe().getKeyPrefix()) || sdid.startsWith(Account.sobjecttype.getDescribe().getKeyPrefix())) {
                cd.Visibility = 'AllUsers';
            }
        }
    }

    /**
     * @description afterInsertEvent Called when record is created
     * @return Void
    */
    public void afterInsertEvent(){
        System.debug('<<<afterInsertEvent>>>');
        handleAfterInsert();
        String username = UserInfo.getUserName();
        if(username == LABEL.MSD_CORE_HEQ_Integration_Username) {
            setPersonalizedContentVisiblity();
        }
    }

    /**
    * description handleAfterInsert Called when record is created
    * return Void
    * MFR/MHEE Portal
    */
    public void handleAfterInsert(){
        Map<String, String> mapCdlEntity = new Map<String,String>();
        for(ContentDocumentLink cdl: this.recordNewList){
            Id cdlId = cdl.LinkedEntityId;
            System.debug('cd>>'+cdlId);
                        System.debug('cd 1>>'+String.valueOf(cdlId?.getsobjecttype()));
            if(cdlId != null && (String.valueOf(cdlId?.getsobjecttype()) == 'MSD_CORE_Disease_Information__c' )){
                //cdl.Visibility = 'AllUsers'; //RT
                if(!mapCdlEntity.containsKey(cdl.LinkedEntityId)){
                    mapCdlEntity.put(cdl.LinkedEntityId, cdl.ContentDocumentId);
                }
            }
        }
        if(mapCdlEntity.values().size() > 0){
            Map<Id,ContentDocument> mapContentDocument = new Map<Id,ContentDocument>([Select Id, LatestPublishedVersionId from ContentDocument where Id IN:mapCdlEntity.values()]);
            List<MSD_CORE_Disease_Information__c> diseaselist = new List<MSD_CORE_Disease_Information__c>();
            for(String recId: mapCdlEntity.keyset()){
                //String url = '/sfc/servlet.shepherd/version/renditionDownload?rendition=SVGZ&versionId='+mapContentDocument.get(mapCdlEntity.get(recId)).LatestPublishedVersionId; //RT
                Id contentdocid = mapCdlEntity.get(recId);
                system.debug('çontentdocid>>>'+ contentdocid);

                ContentVersion cv = [SELECT Id, Title FROM ContentVersion WHERE ContentDocumentId = :contentdocid];
                system.debug('contentversion' + cv);

                ContentDistribution cd = new ContentDistribution();
                cd.Name = cv.Title;
                cd.ContentVersionId = cv.Id;
                cd.PreferencesAllowViewInBrowser= true;
                insert cd;
                
                ContentDistribution cdUrl = [select id, DistributionPublicUrl, ContentDownloadUrl from ContentDistribution WHERE Id =: cd.Id];
                system.debug('DistributionPublicUrl'+ cdUrl);

                string publicUrl = cdUrl.DistributionPublicUrl;
                system.debug('publicUrl'+ publicUrl);
                system.debug('contentdownloadurl>>' + cdUrl.ContentDownloadUrl);

                MSD_CORE_Disease_Information__c diseaseDetail = new MSD_CORE_Disease_Information__c();
                diseaseDetail.Id = recId;
                diseaseDetail.MSD_CORE_Resource_URL__c = publicUrl;
                diseaselist.add(diseaseDetail);
            }
            update diseaselist;

            
        }
    }

    public void setPersonalizedContentVisiblity() {
        if (!ContentDocumentLinkTriggerHandler.recursionController) {
            return;
        }
        ContentDocumentLinkTriggerHandler.recursionController = false;
        Boolean isApprover = false;
        if (this.recordNewList == null || this.recordNewList.isEmpty()) {
            return;
        }
        
        Set<Id> cdlIdSet = new Set<Id>();
        List<ContentDocumentLink> cdlInsertList = new List<ContentDocumentLink>();
        List<ContentDocumentLink> cdlInsertListAdmin = new List<ContentDocumentLink>();
		List<ContentVersion> lCV = new List<ContentVersion>();
        
        for(ContentDocumentLink cdl: this.recordNewList) {
            cdlIdSet.add(cdl.ContentDocumentId);
        }
        
        List<CollaborationGroup> lstOfCG = new List<CollaborationGroup>();
        lstOfCG = [SELECT Id FROM CollaborationGroup WHERE Name =: LABEL.MSD_CORE_HEQ_Admins_Group];

        system.debug('cdlIdSet====>>' + cdlIdSet);

        List<ContentDocumentLink> existingLinks = [SELECT ContentDocumentId, LinkedEntityId 
                                                    FROM ContentDocumentLink 
                                                    WHERE ContentDocumentId IN :cdlIdSet];

        Set<String> existingLinkSet = new Set<String>();
        for (ContentDocumentLink cdl : existingLinks) {
            existingLinkSet.add(cdl.ContentDocumentId + '_' + cdl.LinkedEntityId);
        }

        for (ContentVersion cv : [SELECT Id, ContentDocumentId, MSD_CORE_HEQ_Content_Type__c,
                                        MSD_CORE_HEQ_Associated_Template__r.MSD_CORE_HEQ_Cloned_User__r.Id, 
                                        MSD_CORE_HEQ_Associated_Template__r.MSD_CORE_HEQ_Cloned_User__r.Profile.Name, 
                                        MSD_CORE_HEQ_Associated_Template__r.MSD_CORE_HEQ_Cloned_User__r.AccountId 
                                FROM ContentVersion 
                                WHERE CreatedBy.Username = :LABEL.MSD_CORE_HEQ_Integration_Username 
                                    AND ContentDocumentId IN :cdlIdSet AND isMajorVersion = true AND isLatest = true]) {

            if (cv.MSD_CORE_HEQ_Associated_Template__r != null && cv.MSD_CORE_HEQ_Associated_Template__r.MSD_CORE_HEQ_Cloned_User__r != null) {
                String profileName = cv.MSD_CORE_HEQ_Associated_Template__r.MSD_CORE_HEQ_Cloned_User__r.Profile.Name;
                system.debug('profileName====>>' + profileName);

                Id linkedEntityId = null;

                if (profileName == LABEL.MSD_CORE_HEQ_CustomerProfile) {
                    linkedEntityId = cv.MSD_CORE_HEQ_Associated_Template__r.MSD_CORE_HEQ_Cloned_User__r.AccountId;
                } else {
                    linkedEntityId = cv.MSD_CORE_HEQ_Associated_Template__r.MSD_CORE_HEQ_Cloned_User__r.Id;
                }

                String key = cv.ContentDocumentId + '_' + linkedEntityId;

                if (!existingLinkSet.contains(key) && isApprover == false) {
                    ContentDocumentLink cdlNew = new ContentDocumentLink();
                    cdlNew.ShareType = 'V';
                    cdlNew.Visibility = 'AllUsers';
                    cdlNew.ContentDocumentId = cv.ContentDocumentId;
                    cdlNew.LinkedEntityId = linkedEntityId;

                    cdlInsertList.add(cdlNew);
                    existingLinkSet.add(key);
                } else {
                    system.debug('Skipping existing ContentDocumentLink for ContentDocumentId ' + cv.ContentDocumentId + ' and LinkedEntityId ' + linkedEntityId);
                }
                
                if(cv.MSD_CORE_HEQ_Content_Type__c == 'Personalized' && lstOfCG.size()>0) {
                    ContentDocumentLink cdlNew = new ContentDocumentLink();
                    cdlNew.ShareType = 'V';
                    cdlNew.Visibility = 'AllUsers';
                    cdlNew.ContentDocumentId = cv.ContentDocumentId;
                    cdlNew.LinkedEntityId = lstOfCG[0].Id;
                    cdlInsertList.add(cdlNew);
                }
            } else {
                lCV.add(cv);
            }
                                        
        }

        if (!cdlInsertList.isEmpty()) {
            system.debug('Preparing to insert ' + cdlInsertList.size() + ' new ContentDocumentLink records');
            Database.insert(cdlInsertList, false);
        }

        if(!lCV.isEmpty()){
            setVeevaPromoMatsContentVisibility(lCV);
        }
    }

    /*This will set the visibility of the content coming from VeevaPromoMats to admins who can then share it further with other users*/
    public void setVeevaPromoMatsContentVisibility(List<ContentVersion> lCV){
        Set<Id> cdlIdSet = new Set<Id>();
        List<CollaborationGroup> cgList;
        List<ContentDocumentLink> cdlInsertList = new List<ContentDocumentLink>();
        CollaborationGroup cg = new CollaborationGroup();
        if (Test.isRunningTest()) {
            cgList = [SELECT Id FROM CollaborationGroup];
        } else {
            cgList = [SELECT Id FROM CollaborationGroup WHERE Name = :LABEL.MSD_CORE_HEQ_Admins_Group];
        }

        if (cgList.size() > 0) {
            cg = cgList[0];
            System.debug('CGroup Id: ' + cg);
        } else {
            System.debug('No CollaborationGroup found');
        }

        for(ContentDocumentLink cdl: this.recordNewList){
            cdlIdSet.add(cdl.ContentDocumentId);
        }

        System.debug('lCV Id: ' + lCV);

        if (lCV.size() > 0) {
            Set<Id> existingDocumentIds = new Set<Id>();

            List<ContentDocumentLink> existingLinks = [
                SELECT ContentDocumentId, LinkedEntityId 
                FROM ContentDocumentLink 
                WHERE LinkedEntityId = :cg.Id
            ];

            System.debug('existingLinks' + existingLinks);

            for (ContentDocumentLink cdl : existingLinks) {
                existingDocumentIds.add(cdl.ContentDocumentId);
            }

            System.debug('existingDocumentIds' + existingDocumentIds);


            for (ContentVersion cv : lCV) {
                if (!existingDocumentIds.contains(cv.ContentDocumentId)) {
                    System.debug('existingDocumentIds Entered' + cv.ContentDocumentId);
                    ContentDocumentLink cdlNew = new ContentDocumentLink();
                    cdlNew.ShareType = 'V';
                    cdlNew.Visibility = 'AllUsers';
                    cdlNew.ContentDocumentId = cv.ContentDocumentId;
                    cdlNew.LinkedEntityId = cg.Id;

                    cdlInsertList.add(cdlNew);
                }
            }

            System.debug('cdlInsertList: ' + cdlInsertList);

            if (cdlInsertList.size() > 0) {
                Database.insert(cdlInsertList, false);
            }
        }
    }
}