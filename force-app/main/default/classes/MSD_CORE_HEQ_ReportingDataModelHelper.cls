/**
* @File Name : MSD_CORE_HEQ_ReportingDataModelHelper.cls
* @Description :
* @Author : Rohan Dham
* @Last Modified By :
* @Last Modified On : November 18, 2024
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | November 18, 2024 |   | Initial Version
**/ 

public class MSD_CORE_HEQ_ReportingDataModelHelper { 
    public static void upsertShadowContentDocument(List<ContentDocument> lstOfContentDocs) {
        // This method gets the Content Documents inserted or Updated, retrieves the Content Version from them which is 
        // latest and based on that Shadow Content Document is created.
        System.debug('### 0 upsertShadowContentDocument Started '+lstOfContentDocs);
        List<MSD_CORE_HEQ_Shadow_Content_Document__c> lstOfRecToBeUpserted = new List<MSD_CORE_HEQ_Shadow_Content_Document__c>();
        Set<Id> setOfLatestVersionIds = new Set<Id>();
        Map<Id, ContentVersion> mapOfContentDocIDAndVersions = new Map<Id, ContentVersion>();
        
        for(ContentDocument rec : lstOfContentDocs) {
            setOfLatestVersionIds.add(rec.LatestPublishedVersionId);
        }
        System.debug('### 1 setOfLatestVersionIds '+setOfLatestVersionIds);
        try {
            
            List<ContentVersion> lstOfContentVersion = new List<ContentVersion>();
            lstOfContentVersion = [SELECT Id, MSD_CORE_Resource_Type__c, FileType, MSD_CORE_Is_Active__c, MSD_CORE_System_Type__c, MSD_CORE_Status__c, MSD_CORE_Topic__c, ContentDocumentId, 
                                   MSD_CORE_Therapeutic_Area__c, MSD_CORE_HEQ_Content_Type__c, MSD_CORE_Intended_use__c, MSD_CORE_Fulfillment_Method__c, 
                                   MSD_CORE_Approved_Disseminate_ATD_Date__c, MSD_CORE_Language__c,MSD_CORE_Resource_Code__c, 
                                   MSD_CORE_Print_Spec_Code__c, MSD_CORE_Expiration_Date__c, MSD_CORE_Delivery_Platform__c, ContentDocument.Title,
                                   ContentDocument.LatestPublishedVersionId, MSD_CORE_HEQ_URL__c, Owner.Name
                                   FROM ContentVersion where ID IN: setOfLatestVersionIds
                                  ];
            System.debug('### 2 lstOfContentVersion '+lstOfContentVersion);
            for(ContentVersion rec : lstOfContentVersion) {
                MSD_CORE_HEQ_Shadow_Content_Document__c recToBeUpserted = new MSD_CORE_HEQ_Shadow_Content_Document__c();
                recToBeUpserted.MSD_CORE_HEQ_Title__c = rec.ContentDocument.Title;
                recToBeUpserted.MSD_Core_HEQ_LatestPublishedVersionId__c = rec.ContentDocument.LatestPublishedVersionId;
                System.debug('### 3 lstOfContentVersion '+lstOfContentVersion);
                if(lstOfContentVersion.size() > 0) {
                    recToBeUpserted.MSD_Core_HEQ_Resource_Type__c = rec.MSD_CORE_Resource_Type__c;
                    recToBeUpserted.MSD_Core_HEQ_Status__c = rec.MSD_CORE_Status__c;
                    if((rec.MSD_CORE_Topic__c)!= NULL) {
                        recToBeUpserted.MSD_CORE_HEQ_Topic__c = (rec.MSD_CORE_Topic__c).length()>255?(rec.MSD_CORE_Topic__c).substring(0,254):(rec.MSD_CORE_Topic__c);
                    }
                    recToBeUpserted.MSD_CORE_HEQ_Intended_Use__c = rec.MSD_CORE_Intended_use__c;
                    recToBeUpserted.MSD_CORE_HEQ_Fulfillment_Method__c = rec.MSD_CORE_Fulfillment_Method__c;
                    recToBeUpserted.MSD_CORE_HEQ_Language__c = rec.MSD_CORE_Language__c;
                    recToBeUpserted.MSD_CORE_HEQ_Print_Spec_Code__c = rec.MSD_CORE_Print_Spec_Code__c;
                    recToBeUpserted.MSD_CORE_HEQ_Delivery_Platform__c = rec.MSD_CORE_Delivery_Platform__c;
                    recToBeUpserted.Approved_Disseminate_ATD_Date__c = rec.MSD_CORE_Approved_Disseminate_ATD_Date__c;
                    if((rec.MSD_CORE_Therapeutic_Area__c)!= NULL) {
                        recToBeUpserted.MSD_CORE_HEQ_Therapeutic_Area__c = (rec.MSD_CORE_Therapeutic_Area__c).length()>255?(rec.MSD_CORE_Therapeutic_Area__c).substring(0,254):(rec.MSD_CORE_Therapeutic_Area__c);
                    }                    
                    recToBeUpserted.MSD_CORE_HEQ_CDL_Salesforce_Id__c = rec.ContentDocumentId; 
                    recToBeUpserted.MSD_CORE_HEQ_Resource_Code__c = rec.MSD_CORE_Resource_Code__c;
                    recToBeUpserted.Expiration_Date__c = rec.MSD_CORE_Expiration_Date__c;
                    recToBeUpserted.MSD_CORE_HEQ_URL__c = rec.MSD_CORE_HEQ_URL__c;
                    recToBeUpserted.MSD_CORE_HEQ_Content_Type__c = rec.MSD_CORE_HEQ_Content_Type__c;
                    recToBeUpserted.MSD_CORE_HEQ_System_Type__c = rec.MSD_CORE_System_Type__c;
                    recToBeUpserted.MSD_CORE_HEQ_Is_Active__c = rec.MSD_CORE_Is_Active__c;
                    recToBeUpserted.MSD_CORE_HEQ_File_Type__c = rec.FileType;
                    recToBeUpserted.MSD_CORE_HEQ_Owner_Name__c = rec.Owner.Name;
                    recToBeUpserted.MSD_CORE_HEQ_Collaboration_Group__c = getSharedGroupNamesForFile(rec.ContentDocumentId);
                }
                System.debug('### 4 recToBeUpserted '+recToBeUpserted);
                lstOfRecToBeUpserted.add(recToBeUpserted);
            }
            System.debug('### 5 lstOfRecToBeUpserted '+lstOfRecToBeUpserted.size());
            UPSERT lstOfRecToBeUpserted MSD_CORE_HEQ_Shadow_Content_Document__c.MSD_CORE_HEQ_CDL_Salesforce_Id__c;

            Database.UpsertResult[] results = Database.upsert(lstOfRecToBeUpserted, MSD_CORE_HEQ_Shadow_Content_Document__c.MSD_CORE_HEQ_CDL_Salesforce_Id__c, false);

            List<String> failedTitles = new List<String>();
            for (Integer i = 0; i < results.size(); i++) {
                if (!results[i].isSuccess()) {
                    String title = lstOfRecToBeUpserted[i].MSD_CORE_HEQ_Title__c;
                    String error = results[i].getErrors()[0].getMessage();
                    failedTitles.add(title + ' → ' + error);
                }
            }

            if (!failedTitles.isEmpty()) {
                String msg = 'ERROR in upsertShadowContentDocument: ' + String.join(failedTitles, ' | ');
                MSD_CORE_HEQ_ReportingDataModelHelper.errorLog(msg);
            }
        } catch (Exception e) {
            System.debug('Exception Occurred : ' +e.getMessage());
            System.debug('Exception Stack Trace : ' +e.getStackTraceString());

            String errorLog = 'ERROR in upsertShadowContentDocument | ' +
                              'Time: ' + Datetime.now().format('yyyy-MM-dd HH:mm:ss') + 
                              ' | Message: ' + e.getMessage() +
                              ' | Stack: ' + e.getStackTraceString().substring(0, Math.min(1000, e.getStackTraceString().length()));
            MSD_CORE_HEQ_ReportingDataModelHelper.errorLog(errorLog);       
        }        
    }

    public static void errorLog(String logMessage) {
        try {
            MSD_CORE_HEQ_System_Logger__c log = new MSD_CORE_HEQ_System_Logger__c();
            log.MSD_CORE_HEQ_Payload__c = logMessage;
            log.MSD_CORE_HEQ_Log_Type__c = 'Error';
            log.MSD_CORE_HEQ_Functionality__c = 'SCD Sync';
            log.MSD_CORE_HEQ_Status__c = 'Failed';
            log.Executing_User__c = UserInfo.getUserId();
            insert log;
        } catch (Exception e) {
            System.debug('Failed to log to MSD_CORE_HEQ_System_Logger__c: ' + e.getMessage());
        }
    }
    
    public static void createShadowContentDocumentLink(List<MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper> lstofContentDocLinks) {
        List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c> lstOfShadowContDocLink = new List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c>();
        List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c> lstOfShadowContDocLinkFinal = new List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c>();
        Set<Id> setOfAccIds = new Set<Id>();
        Map<Id, Id> mapOfAccIdAndUserId = new Map<Id, Id>();
        Set<Id> setOfContentDocIds = new Set<Id>();
        Set<Id> setOfCDIDsForWhichSCDHasToBECreated = new Set<Id>();
        Map<Id, MSD_CORE_HEQ_Shadow_Content_Document__c> mapOfContentDocIdAndShadowContentDoc = new Map<Id, MSD_CORE_HEQ_Shadow_Content_Document__c>();
        System.debug('### 0 createShadowContentDocumentLink Started '+lstofContentDocLinks);
        try {
            
            for(MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper rec : lstofContentDocLinks) {
                setOfContentDocIds.add(rec.contentDocLink.ContentDocumentId);
            }
            System.debug('### 1 setOfContentDocIds '+setOfContentDocIds);
            for(MSD_CORE_HEQ_Shadow_Content_Document__c rec : [SELECT Id, MSD_CORE_HEQ_CDL_Salesforce_Id__c  FROM MSD_CORE_HEQ_Shadow_Content_Document__c WHERE MSD_CORE_HEQ_CDL_Salesforce_Id__c IN :setOfContentDocIds ]) {
                mapOfContentDocIdAndShadowContentDoc.put(rec.MSD_CORE_HEQ_CDL_Salesforce_Id__c, rec);
            }
            
            for(String recId : setOfContentDocIds) {
                if(mapOfContentDocIdAndShadowContentDoc.get(recId) == NULL) {
                    setOfCDIDsForWhichSCDHasToBECreated.add(recId);
                }
            }
            
            List<ContentDocument> lstOfCDsForSCDToBeCreated = new List<ContentDocument>();
            lstOfCDsForSCDToBeCreated = [select id , LatestPublishedVersionId from contentdocument WHERE Id in:setOfCDIDsForWhichSCDHasToBECreated];
            upsertShadowContentDocument(lstOfCDsForSCDToBeCreated);

            for(MSD_CORE_HEQ_Shadow_Content_Document__c rec : [SELECT Id, MSD_CORE_HEQ_CDL_Salesforce_Id__c  FROM MSD_CORE_HEQ_Shadow_Content_Document__c WHERE MSD_CORE_HEQ_CDL_Salesforce_Id__c IN :setOfCDIDsForWhichSCDHasToBECreated ]) {
                mapOfContentDocIdAndShadowContentDoc.put(rec.MSD_CORE_HEQ_CDL_Salesforce_Id__c, rec);
            }
            
            System.debug('### 2 mapOfContentDocIdAndShadowContentDoc '+mapOfContentDocIdAndShadowContentDoc);
            for(MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper rec : lstofContentDocLinks) {
                if(String.valueOf(rec.contentDocLink.LinkedEntityId).startsWith('001')) {
                    MSD_CORE_HEQ_Shadow_ContentDocumentLink__c recToBeCreated = new MSD_CORE_HEQ_Shadow_ContentDocumentLink__c();
                    recToBeCreated.Account__c = rec.contentDocLink.LinkedEntityId;
                    recToBeCreated.MSD_CORE_HEQ_Collection__c = String.valueOf(rec.collectionId);
                    recToBeCreated.MSD_CORE_HEQ_Shadow_Content_Document__c = mapOfContentDocIdAndShadowContentDoc.get(rec.contentDocLink.ContentDocumentId).Id;
                    recToBeCreated.MSD_CORE_HEQ_SF_CDL_ID__c = rec.contentDocLink.Id+'-'+String.valueOf(rec.collectionId);
                    recToBeCreated.MSD_CORE_HEQ_Type__c = 'Resource Shared via Collection';
                    System.debug('### 3 recToBeCreated '+recToBeCreated);
                    setOfAccIds.add(rec.contentDocLink.LinkedEntityId);
                    lstOfShadowContDocLink.add(recToBeCreated);
                }                
            }            
            System.debug('### 4 lstOfShadowContDocLink '+lstOfShadowContDocLink);
            System.debug('### 4.a lstOfShadowContDocLink size '+lstOfShadowContDocLink.size());
            
            for(User rec : [SELECT Id, AccountId FROM User where AccountId in:setOfAccIds ]) {
                mapOfAccIdAndUserId.put(rec.AccountId, rec.Id);
            }
            System.debug('### 5 mapOfAccIdAndUserId '+mapOfAccIdAndUserId);
            for(MSD_CORE_HEQ_Shadow_ContentDocumentLink__c rec : lstOfShadowContDocLink) {
                if(mapOfAccIdAndUserId.containsKey(rec.Account__c)) {
                    rec.MSD_CORE_HEQ_User__c = mapOfAccIdAndUserId.get(rec.Account__c);
                    lstOfShadowContDocLinkFinal.add(rec);
                }                
            }
            System.debug('### 6 lstOfShadowContDocLinkFinal '+lstOfShadowContDocLinkFinal);
            if(lstOfShadowContDocLinkFinal.size()>0) {
                UPSERT lstOfShadowContDocLinkFinal MSD_CORE_HEQ_SF_CDL_ID__c;    
            }
            
            
        } catch( Exception e ) {
            System.debug('Exception Occurred : ' +e.getMessage());
            System.debug('Exception Stack Trace : ' +e.getStackTraceString());
        }
        
    }


    public static void createSCDLForReporting(List<MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapperCV> wrapperData) {
       
        try {

            Set<Id> cvIds = new Set<Id>();
            Map<Id, String> userIdToGroupMap = new Map<Id, String>();
            Map<Id, ContentVersion> cvMap = new Map<Id, ContentVersion>();
            List<String> reportingType = new List<String>();
            Set<Id> cdIds = new Set<Id>();
            Map<Id, MSD_CORE_HEQ_Shadow_Content_Document__c> mapOfContentDocIdAndShadowContentDoc = new Map<Id, MSD_CORE_HEQ_Shadow_Content_Document__c>();

            String collectionIds;

            for (MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapperCV record : wrapperData) {
                if (record.contentVersionId != null) {
                    cvIds.add(record.contentVersionId);
                    reportingType.add(record.type);
                    collectionIds = record.collectionId;
                }
            }

            List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c> scdlList = new List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c>();

            if(cvIds.size() > 0){
                List<ContentVersion> contentVersions = [SELECT Id, Title, MSD_CORE_Resource_Type__c, MSD_CORE_HEQ_Customization_Id__c, MSD_CORE_HEQ_Content_Type__c, MSD_CORE_Status__c, MSD_CORE_Topic__c, ContentDocumentId, 
                                       MSD_CORE_Therapeutic_Area__c , MSD_CORE_Intended_use__c, MSD_CORE_Fulfillment_Method__c, 
                                       MSD_CORE_Approved_Disseminate_ATD_Date__c, MSD_CORE_Language__c,MSD_CORE_Resource_Code__c, 
                                       MSD_CORE_Print_Spec_Code__c, MSD_CORE_Expiration_Date__c, MSD_CORE_Delivery_Platform__c, ContentDocument.Title,
                                       ContentDocument.LatestPublishedVersionId, MSD_CORE_HEQ_URL__c
                                       FROM ContentVersion WHERE Id IN :cvIds AND isMajorVersion = true AND isLatest = true];

                for(ContentVersion cv : contentVersions) {
                    cvMap.put(cv.Id, cv);
                    cdIds.add(cv.ContentDocumentId);
                }

                Map<Id, MSD_CORE_HEQ_Customer_Collection__c> mapOfCustomerCollection = new Map<Id, MSD_CORE_HEQ_Customer_Collection__c>();

                if(reportingType.size()>0) {
                    for (String typeval : reportingType) {
                        if (typeval != null && typeval != '') {
                            if(typeval == 'Download') {
                                mapOfCustomerCollection = getCollectionMetadata(cvIds,collectionIds);
                            }
                        }
                    }
                }

                List<ContentDocument> lstOfCDsForSCDToBeCreated = new List<ContentDocument>();
                lstOfCDsForSCDToBeCreated = [SELECT Id , LatestPublishedVersionId FROM ContentDocument WHERE Id =: cdIds];
                upsertShadowContentDocument(lstOfCDsForSCDToBeCreated);

                for(MSD_CORE_HEQ_Shadow_Content_Document__c rec : [SELECT Id, MSD_CORE_HEQ_CDL_Salesforce_Id__c  FROM MSD_CORE_HEQ_Shadow_Content_Document__c WHERE MSD_CORE_HEQ_CDL_Salesforce_Id__c IN :cdIds ]) {
                    mapOfContentDocIdAndShadowContentDoc.put(rec.MSD_CORE_HEQ_CDL_Salesforce_Id__c, rec);
                }
                
                for (MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapperCV wrap : wrapperData) {
                    
                    String addressValue = '';
                    if (wrap.accountId != null) {
                        addressValue = getUserAddress(wrap.accountId);
                    }
                    ContentVersion cv = cvMap.get(wrap.contentVersionId);
                    MSD_CORE_HEQ_Customer_Collection__c customerCollection;
                    
                    String customerFacingTeam = '';
                    
                    if(wrap.type == 'Download'){
                        customerCollection = mapOfCustomerCollection.get(wrap.contentVersionId);
                        customerFacingTeam = getCollaborationGroupNamesCSV(customerCollection.CreatedById);
                    } else {
                        customerFacingTeam = getCollaborationGroupNamesCSV(wrap.userId);
                    }

                    MSD_CORE_HEQ_Shadow_ContentDocumentLink__c recToBeCreated = new MSD_CORE_HEQ_Shadow_ContentDocumentLink__c();
                    
                    if (customerCollection != null) {
                        if (customerCollection.MSD_CORE_Collection_Id__c != null) {
                            recToBeCreated.MSD_CORE_HEQ_Collection__c = customerCollection.MSD_CORE_Collection_Id__c;
                            recToBeCreated.MSD_CORE_HEQ_Reporting_Collection_Name__c = customerCollection.MSD_CORE_HEQ_Collection_Name__c;
                        }

                        if (customerCollection.MSD_CORE_Last_Shared_Date__c != null) {
                            recToBeCreated.MSD_CORE_HEQ_Collection_Shared_Date__c = String.valueOf(customerCollection.MSD_CORE_Last_Shared_Date__c);
                        }
                    }
                    recToBeCreated.MSD_CORE_HEQ_Shadow_Content_Document__c = (mapOfContentDocIdAndShadowContentDoc.get(cv.ContentDocumentId) != null) ? mapOfContentDocIdAndShadowContentDoc.get(cv.ContentDocumentId).Id : null;
                    recToBeCreated.Account__c = (wrap.accountId != null) ? wrap.accountId : null;
                    recToBeCreated.MSD_CORE_HEQ_User__c = (wrap.userId != null) ? wrap.userId : null;
                    recToBeCreated.MSD_CORE_HEQ_Customer_Facing_Team__c = (customerFacingTeam != null) ? customerFacingTeam : null;
                    recToBeCreated.MSD_CORE_HEQ_Default_Customer_Address__c = (addressValue != null) ? addressValue : null;
                    recToBeCreated.MSD_CORE_HEQ_Configuration_ID_Reporting__c = (cv.MSD_CORE_HEQ_Customization_Id__c != null) ? cv.MSD_CORE_HEQ_Customization_Id__c : null;
                    recToBeCreated.MSD_CORE_HEQ_Content_Type__c = (cv.MSD_CORE_HEQ_Content_Type__c != null) ? cv.MSD_CORE_HEQ_Content_Type__c : null;
                    recToBeCreated.MSD_CORE_HEQ_Customer_Email__c = (wrap.customerEmail != null) ? wrap.customerEmail : null;
                    recToBeCreated.MSD_CORE_HEQ_Customer_Name__c = (wrap.customerName != null) ? wrap.customerName : null;
                    recToBeCreated.MSD_CORE_HEQ_Delivery_Method__c = (cv.MSD_CORE_Fulfillment_Method__c != null) ? cv.MSD_CORE_Fulfillment_Method__c : null;
                    recToBeCreated.MSD_CORE_HEQ_Intended_Use__c = (cv.MSD_CORE_Intended_use__c != null) ? cv.MSD_CORE_Intended_use__c : null;
                    recToBeCreated.MSD_CORE_HEQ_Language__c = (cv.MSD_CORE_Language__c != null) ? cv.MSD_CORE_Language__c : null;
                    recToBeCreated.MSD_CORE_HEQ_Resource_Name_Reporting__c = (cv.Title != null) ? cv.Title : null;
                    recToBeCreated.MSD_CORE_HEQ_Resource_Code_Reporting__c = (cv.MSD_CORE_Resource_Code__c != null) ? cv.MSD_CORE_Resource_Code__c : null;
                    recToBeCreated.MSD_CORE_HEQ_Therapeutic_Area__c = (cv.MSD_CORE_Therapeutic_Area__c != null) ? cv.MSD_CORE_Therapeutic_Area__c : null;
                    recToBeCreated.MSD_CORE_HEQ_Topics__c = (cv.MSD_CORE_Topic__c != null) ? cv.MSD_CORE_Topic__c : null;
                    recToBeCreated.MSD_CORE_HEQ_Type__c = (wrap.type != null) ? wrap.type : null;

                    scdlList.add(recToBeCreated);
                }

                if(scdlList.size()>0){
                    insert scdlList;
                }
            }
        } catch( Exception e ) {
            System.debug('Exception Occurred : ' +e.getMessage());
            System.debug('Exception Stack Trace : ' +e.getStackTraceString());  
        }   
    }

    public static map<Id, MSD_CORE_HEQ_Customer_Collection__c> getCollectionMetadata(Set<Id> cvIds, String collId) {
        try {

            Map<Id, MSD_CORE_HEQ_Customer_Collection__c> resultMap = new Map<Id, MSD_CORE_HEQ_Customer_Collection__c>();

            List<ContentVersion> cvList = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id IN :cvIds];

            Map<Id, Id> contentVersionToDocId = new Map<Id, Id>();
            Set<Id> contentDocIds = new Set<Id>();

            for (ContentVersion cv : cvList) {
                contentVersionToDocId.put(cv.Id, cv.ContentDocumentId);
                contentDocIds.add(cv.ContentDocumentId);
            }

            Map<Id, Id> docIdToCollectionId = new Map<Id, Id>();

            if(collId != null){
                for (ContentVersion cv : cvList) {
                    docIdToCollectionId.put(cv.ContentDocumentId, collId);
                }
            } else {
                List<ContentDocumentLink> cdlList = [SELECT ContentDocumentId, LinkedEntityId FROM ContentDocumentLink WHERE ContentDocumentId IN :contentDocIds];
                if(cdlList.size()>0){
                    for (ContentDocumentLink cdl : cdlList) {
                        if (cdl.LinkedEntityId != null && String.valueOf(cdl.LinkedEntityId).startsWith('aA8') ) {
                            docIdToCollectionId.put(cdl.ContentDocumentId, cdl.LinkedEntityId);
                        }
                    }
                }
            }

            Set<Id> collectionIds = new Set<Id>(docIdToCollectionId.values());
            Map<Id, MSD_CORE_HEQ_Customer_Collection__c> collectionIdToCustomerCollection = new Map<Id, MSD_CORE_HEQ_Customer_Collection__c>();

            for (MSD_CORE_HEQ_Customer_Collection__c customerCol : [SELECT Id, Name, MSD_CORE_Collection_Id__c, MSD_CORE_HEQ_Collection_Name__c, MSD_CORE_Last_Shared_Date__c, CreatedById FROM MSD_CORE_HEQ_Customer_Collection__c WHERE MSD_CORE_Collection_Id__c IN :collectionIds]) {
                collectionIdToCustomerCollection.put(customerCol.MSD_CORE_Collection_Id__c, customerCol);
            }

            for (Id cvId : contentVersionToDocId.keySet()) {
                Id docId = contentVersionToDocId.get(cvId);
                Id collectionId = docIdToCollectionId.get(docId);
                if (collectionId != null && collectionIdToCustomerCollection.containsKey(collectionId)) {
                    resultMap.put(cvId, collectionIdToCustomerCollection.get(collectionId));
                }
            }

            return resultMap;
        } catch (Exception e) {
            System.debug('Exception Occurred : ' +e.getMessage());
            System.debug('Exception Stack Trace : ' +e.getStackTraceString());
            return null;
        }
    }

    public static String getUserAddress(Id accountId) {
        try {
            MSD_CORE_HEQ_Address__c address = [
                SELECT MSD_CORE_HEQ_Address_1__c, MSD_CORE_HEQ_Address_2__c, MSD_CORE_HEQ_Address_3__c,
                    MSD_CORE_HEQ_Street__c, MSD_CORE_HEQ_City__c, MSD_CORE_HEQ_State__c,
                    MSD_CORE_HEQ_Zip_Code__c, MSD_CORE_HEQ_Country__c
                FROM MSD_CORE_HEQ_Address__c
                WHERE MSD_CORE_HEQ_Account__c = :accountId AND MSD_CORE_HEQ_Is_Default__c = true
                LIMIT 1
            ];

            List<String> addressParts = new List<String>();

            if (!String.isBlank(address.MSD_CORE_HEQ_Address_1__c)) addressParts.add(address.MSD_CORE_HEQ_Address_1__c);
            if (!String.isBlank(address.MSD_CORE_HEQ_Address_2__c)) addressParts.add(address.MSD_CORE_HEQ_Address_2__c);
            if (!String.isBlank(address.MSD_CORE_HEQ_Address_3__c)) addressParts.add(address.MSD_CORE_HEQ_Address_3__c);
            if (!String.isBlank(address.MSD_CORE_HEQ_Street__c))    addressParts.add(address.MSD_CORE_HEQ_Street__c);
            if (!String.isBlank(address.MSD_CORE_HEQ_City__c))      addressParts.add(address.MSD_CORE_HEQ_City__c);
            if (!String.isBlank(address.MSD_CORE_HEQ_State__c))     addressParts.add(address.MSD_CORE_HEQ_State__c);
            if (!String.isBlank(address.MSD_CORE_HEQ_Zip_Code__c))  addressParts.add(address.MSD_CORE_HEQ_Zip_Code__c);
            if (!String.isBlank(address.MSD_CORE_HEQ_Country__c))   addressParts.add(address.MSD_CORE_HEQ_Country__c);

            return String.join(addressParts, ', ');

        } catch (Exception e) {
            System.debug('Error fetching address: ' + e.getMessage());
            return '';
        }
    }


    public static String getCollaborationGroupNamesCSV(Id userId) {
        List<String> groupNames = new List<String>();
        
        try {
            List<CollaborationGroupMember> groups = [
                SELECT CollaborationGroup.Name 
                FROM CollaborationGroupMember 
                WHERE MemberId = :userId
            ];

            for (CollaborationGroupMember member : groups) {
                if (member.CollaborationGroup != null && String.isNotBlank(member.CollaborationGroup.Name)) {
                    groupNames.add(member.CollaborationGroup.Name);
                }
            }

        } catch (Exception e) {
            System.debug('Error while fetching collaboration groups: ' + e.getMessage());
        }

        return String.join(groupNames, ', ');
    }

    
    public static void createUserActivity(String contentDocRecId, String userId, Boolean isDownloaded, String collectionId ) {
        List<MSD_CORE_HEQ_User_Activity__c> lstOfUserActivity = new List<MSD_CORE_HEQ_User_Activity__c>();
        String personAccId = '';
        System.debug('### 0 createUserActivity Started '+contentDocRecId);
        System.debug('### 0 createUserActivity Started '+userId);
        System.debug('### 0 createUserActivity Started '+isDownloaded);
        try {
            List<User> lstOfUsers = [SELECT Id, AccountId FROM User WHERE Id=:userId];
            personAccId = lstOfUsers.size()>0?lstOfUsers[0].AccountId:'';
            List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c> lstOfShadowContentDocLink = new List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c>();
            lstOfShadowContentDocLink = [SELECT Id, MSD_CORE_HEQ_User_Activity__c, MSD_CORE_HEQ_Number_Of_Times_Downloaded__c
                                         , MSD_CORE_HEQ_Last_Download_Date__c, MSD_CORE_HEQ_Last_Accessed_Date__c
                                         FROM MSD_CORE_HEQ_Shadow_ContentDocumentLink__c
                                         WHERE Account__c =:personAccId AND 
                                         MSD_CORE_HEQ_Shadow_Content_Document__r.MSD_CORE_HEQ_CDL_Salesforce_Id__c = :contentDocRecId
                                         AND MSD_CORE_HEQ_Collection__c =: collectionId
                                         ];
            System.debug('### 2 lstOfShadowContentDocLink '+lstOfShadowContentDocLink);
            if(lstOfUsers.size()>0 && lstOfShadowContentDocLink.size()>0) {
                for(MSD_CORE_HEQ_Shadow_ContentDocumentLink__c rec : lstOfShadowContentDocLink) {
                    Datetime myDT = DateTime.Now();
                    if(isDownloaded) {
                        rec.MSD_CORE_HEQ_Last_Download_Date__c = myDT.format('yyyy-MM-dd HH:mm:ss');
                        rec.MSD_CORE_HEQ_Number_Of_Times_Downloaded__c = rec.MSD_CORE_HEQ_Number_Of_Times_Downloaded__c+1;
                    }
                    rec.MSD_CORE_HEQ_Last_Accessed_Date__c = myDT.format('yyyy-MM-dd HH:mm:ss');
                }
                System.debug('### 3 lstOfShadowContentDocLink '+lstOfShadowContentDocLink);
                UPDATE lstOfShadowContentDocLink;    
            }            
                       
        } catch( Exception e ) {
            System.debug('Exception Occurred : ' +e.getMessage());
            System.debug('Exception Stack Trace : ' +e.getStackTraceString());  
        }
        
    }
    
    public static void createUnSavedSearchCriteria(String searchCriteria, Integer recReturned, Id personAccId) {
        try {
            System.debug('### 0 createUnSavedSearchCriteria Started '+searchCriteria);
            System.debug('### 0 createUnSavedSearchCriteria Started '+recReturned);
            System.debug('### 0 createUnSavedSearchCriteria Started '+personAccId);
            List<User> lstOfRelatedUsers = new List<User>();
            lstOfRelatedUsers = [SELECT Id FROM User WHERE AccountId =:personAccId ];
            MSD_CORE_HEQ_Un_Saved_Search_Criteria__c rec = new MSD_CORE_HEQ_Un_Saved_Search_Criteria__c();
            rec.MSD_CORE_HEQ_Account__c = personAccId;
            if(lstOfRelatedUsers.size()>0) {
                rec.MSD_CORE_HEQ_User__c = lstOfRelatedUsers[0].Id;    
            }
            rec.MSD_CORE_HEQ_Records_Returned__c = recReturned;
            rec.MSD_CORE_HEQ_Search_Criteria__c = searchCriteria;
            INSERT rec;   
            System.debug('### 1 rec '+rec);
        } catch( Exception e ) {
            System.debug('Exception Occurred : ' +e.getMessage());
            System.debug('Exception Stack Trace : ' +e.getStackTraceString());  
        }
        
    }
    
    public static void deleteShadowCDL(Id collectionId, Id userId) {
        try {
            System.debug('### 0 deleteShadowCDL Started '+collectionId);
            System.debug('### 0 deleteShadowCDL Started '+userId);
            
            List<User> lstOfUsers = new List<User>();
            lstOfUsers = [SELECT Id, AccountId 
                          FROM User 
                          WHERE Id =:userId];
            System.debug('### 1 lstOfUsers '+lstOfUsers);
            if(lstOfUsers.size()>0 && lstOfUsers[0].AccountId != NULL) {
                List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c> lstOfShadowContDocLink = new List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c>();
                lstOfShadowContDocLink = [SELECT Id 
                                          FROM MSD_CORE_HEQ_Shadow_ContentDocumentLink__c
                                          WHERE MSD_CORE_HEQ_Collection__c =: collectionId AND Account__c =: lstOfUsers[0].AccountId];
                System.debug('### 2 lstOfShadowContDocLink '+lstOfShadowContDocLink);
                if(lstOfShadowContDocLink.size()>0) {
                    DELETE lstOfShadowContDocLink;
                }
            }
            
        } catch( Exception e ) {
            System.debug('Exception Occurred : ' +e.getMessage());
            System.debug('Exception Stack Trace : ' +e.getStackTraceString());  
        }
        
    }
    
    public static void deleteShadowCDLForSingleResource(String collectionId, String contentDocumentId) {
        try {
            System.debug('### 0 deleteShadowCDLForSingleResource Started '+collectionId);
            System.debug('### 0 deleteShadowCDLForSingleResource Started '+contentDocumentId);
            
            List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c> lstOfShadowContDocLink = new List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c>();
            lstOfShadowContDocLink = [SELECT Id 
                                      FROM MSD_CORE_HEQ_Shadow_ContentDocumentLink__c
                                      WHERE MSD_CORE_HEQ_Collection__c =: collectionId AND MSD_CORE_HEQ_Shadow_Content_Document__r.MSD_CORE_HEQ_CDL_Salesforce_Id__c =:contentDocumentId];
            System.debug('### 1 lstOfShadowContDocLink '+lstOfShadowContDocLink);
            if(lstOfShadowContDocLink.size()>0) {
                DELETE lstOfShadowContDocLink;
            }
            
            
        } catch( Exception e ) {
            System.debug('Exception Occurred : ' +e.getMessage());
            System.debug('Exception Stack Trace : ' +e.getStackTraceString());  
        }
        
    }
    
    public static void linkShadowContentDocumentToCollection(List<ContentDocumentLink> lstofContentDocLinks) {
        Map<Id, MSD_CORE_HEQ_Shadow_Content_Document__c> mapOfContentDocIdAndShadowContentDoc = new Map<Id, MSD_CORE_HEQ_Shadow_Content_Document__c>();
        Set<Id> setOfContentDocIds = new Set<Id>();
        Set<Id> setOfCDIDsForWhichSCDHasToBECreated = new Set<Id>();
        List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c> lstOfShadowContDocLink = new List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c>();
        try {
            for(ContentDocumentLink rec : lstofContentDocLinks) {
                setOfContentDocIds.add(rec.ContentDocumentId);
            }
            
            for(MSD_CORE_HEQ_Shadow_Content_Document__c rec : [SELECT Id, MSD_CORE_HEQ_CDL_Salesforce_Id__c  FROM MSD_CORE_HEQ_Shadow_Content_Document__c WHERE MSD_CORE_HEQ_CDL_Salesforce_Id__c IN :setOfContentDocIds ]) {
                mapOfContentDocIdAndShadowContentDoc.put(rec.MSD_CORE_HEQ_CDL_Salesforce_Id__c, rec);
            }
            
            for(String recId : setOfContentDocIds) {
                if(mapOfContentDocIdAndShadowContentDoc.get(recId) == NULL) {
                    setOfCDIDsForWhichSCDHasToBECreated.add(recId);
                }
            }
            
            List<ContentDocument> lstOfCDsForSCDToBeCreated = new List<ContentDocument>();
            lstOfCDsForSCDToBeCreated = [select id , LatestPublishedVersionId from contentdocument WHERE Id in:setOfCDIDsForWhichSCDHasToBECreated];
            upsertShadowContentDocument(lstOfCDsForSCDToBeCreated);
            
            for(MSD_CORE_HEQ_Shadow_Content_Document__c rec : [SELECT Id, MSD_CORE_HEQ_CDL_Salesforce_Id__c  FROM MSD_CORE_HEQ_Shadow_Content_Document__c WHERE MSD_CORE_HEQ_CDL_Salesforce_Id__c IN :setOfCDIDsForWhichSCDHasToBECreated ]) {
                mapOfContentDocIdAndShadowContentDoc.put(rec.MSD_CORE_HEQ_CDL_Salesforce_Id__c, rec);
            }
            
            for(ContentDocumentLink rec : lstofContentDocLinks) {
                if(String.valueOf(rec.LinkedEntityId).startsWith(Schema.getGlobalDescribe().get('MSD_CORE_HEQ_Collection__c').getDescribe().getKeyPrefix())) {
                    MSD_CORE_HEQ_Shadow_ContentDocumentLink__c recToBeCreated = new MSD_CORE_HEQ_Shadow_ContentDocumentLink__c();
                    recToBeCreated.MSD_CORE_HEQ_Collection__c = String.valueOf(rec.LinkedEntityId);
                    recToBeCreated.MSD_CORE_HEQ_Shadow_Content_Document__c = mapOfContentDocIdAndShadowContentDoc.get(rec.ContentDocumentId).Id;
                    recToBeCreated.MSD_CORE_HEQ_SF_CDL_ID__c = rec.Id;
                    recToBeCreated.MSD_CORE_HEQ_Type__c = 'Resource Added in Collection';
                    lstOfShadowContDocLink.add(recToBeCreated);
                } 
                
            }
            INSERT lstOfShadowContDocLink;
            
            
        } catch(Exception e) {
            System.debug('Exception Occurred : ' +e.getMessage());
            System.debug('Exception Stack Trace : ' +e.getStackTraceString());  
        }
    }
    
    public static void deleteShadowCDLOnDeletingCollection(Id collectionId) {
        try {
            System.debug('### 0 deleteShadowCDLOnDeletingCollection Started '+collectionId);
            
            if(collectionId != NULL) {
                List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c> lstOfShadowContDocLink = new List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c>();
                lstOfShadowContDocLink = [SELECT Id 
                                          FROM MSD_CORE_HEQ_Shadow_ContentDocumentLink__c
                                          WHERE MSD_CORE_HEQ_Collection__c =: collectionId];
                System.debug('### 2 lstOfShadowContDocLink '+lstOfShadowContDocLink);
                if(lstOfShadowContDocLink.size()>0) {
                    DELETE lstOfShadowContDocLink;
                }
            }
            
        } catch( Exception e ) {
            System.debug('Exception Occurred : ' +e.getMessage());
            System.debug('Exception Stack Trace : ' +e.getStackTraceString());  
        }
        
    }

    public static String getSharedGroupNamesForFile(Id contentDocumentId) {
        if (contentDocumentId == null) {
            return '';
        }

        List<ContentDocumentLink> links = [SELECT LinkedEntityId FROM ContentDocumentLink WHERE ContentDocumentId = :contentDocumentId];

        Set<Id> groupIds = new Set<Id>();
        for (ContentDocumentLink link : links) {
            if (String.valueOf(link.LinkedEntityId).startsWith('0F9')) {
                groupIds.add(link.LinkedEntityId);
            }
        }

        if (groupIds.isEmpty()) {
            return '';
        }

        List<CollaborationGroup> groups = [SELECT Name FROM CollaborationGroup WHERE Id IN :groupIds];

        List<String> groupNames = new List<String>();
        for (CollaborationGroup groupName : groups) {
            groupNames.add(groupName.Name);
        }

        return String.join(groupNames, ', ');
    }

    public class ReportingDataModelWrapper {
        public ContentDocumentLink contentDocLink;
        public Id collectionId;
    }

    public class ReportingDataModelWrapperCV {
        public Id contentVersionId;
        public Id collectionId;
        public String customerName;
        public String customerEmail;
        public Id accountId;
        public Id userId;
        public String type;
    }
    
    public static void callUpsertCSD(Set<Id> setOfCDIds) {
        
    }
        
}