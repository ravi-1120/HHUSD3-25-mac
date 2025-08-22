/**
* @File Name : MSD_CORE_HEQ_DownloadHistory.cls
* @Description : This class handles saving user download history for tracking
* @Author : Gopi Chintamaneni
* @Last Modified By : Gopi Chintamaneni
* @Last Modified On : September 22, 2024
**/
 
public without sharing class MSD_CORE_HEQ_DownloadHistory {

    @AuraEnabled
    public static void saveDownloadHistory(Id resourceId, Id cid) {
        if (resourceId == null) {
            throw new AuraHandledException('Invalid parameters');
        }

        try {
            if (resourceId != null) {

                String profileName = [SELECT Id,Name FROM Profile WHERE Id =: UserInfo.getProfileId()].Name;

                if(profileName == LABEL.MSD_CORE_HEQ_CustomerProfile){
                    insert new MSD_CORE_HEQ_Download_History__c(
                        MSD_CORE_Resource_Id__c = resourceId,
                        MSD_CORE_User__c = UserInfo.getUserId(),
                        MSD_CORE_Downloaded_Date__c = Datetime.now(),
                        MSD_CORE_Collection_Name__c = cid
                    );
                }

                MSD_CORE_HEQ_DownloadHistory.reportingLogger(resourceId, cid, profileName);
                //MSD_CORE_HEQ_CollectionController.recordDownloadAndPreview(resourceId, TRUE, String.valueOf(cid));
            }
        } catch (Exception ex) {
            throw new AuraHandledException('Error creating resource record: ' + ex.getMessage());
        }
    }

    @future
    public static void reportingLogger(Id resourceId, Id cid, String profileName) {
        try {
            List<MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapperCV> wrapperList = new List<MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapperCV>();

            User u = [Select Id, AccountId, Email from user where Id = :UserInfo.getUserId()  LIMIT 1];
            MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapperCV wrapper = new MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapperCV();

            wrapper.contentVersionId = resourceId;
            wrapper.collectionId = cid;
            wrapper.userId = UserInfo.getUserId();
            
            wrapper.customerName = UserInfo.getName();
            
            if(profileName == LABEL.MSD_CORE_HEQ_CustomerProfile){
                wrapper.customerEmail = u.Email;
                wrapper.accountId = u.AccountId;
                wrapper.type = 'Download';
            } else {
                wrapper.customerEmail = UserInfo.getUserEmail();
                wrapper.type = 'AE Download';
            }

            wrapperList.add(wrapper);

            MSD_CORE_HEQ_ReportingDataModelHelper.createSCDLForReporting(wrapperList);

        } catch (Exception ex) {
            System.debug('Error in reportingLogger: ' + ex.getMessage());
        }
    }

    @AuraEnabled
    public static List<DownloadHistoryWrapper> getDownloadHistory(Id userId) {
        if (userId == null) {
            throw new AuraHandledException('Invalid parameters');
        }

        try {
            // Fetch download history records for the user
            List<MSD_CORE_HEQ_Download_History__c> historyRecords = [
                SELECT MSD_CORE_Resource_Id__c,
                    MSD_CORE_User__c,
                    MSD_CORE_Downloaded_Date__c,
                    MSD_CORE_Collection_Name__c
                FROM MSD_CORE_HEQ_Download_History__c
                WHERE MSD_CORE_User__c = :userId
            ];

            // Extract resource and collection IDs
            Set<Id> resourceIds = new Set<Id>();
            Set<Id> collectionIds = new Set<Id>();

            for (MSD_CORE_HEQ_Download_History__c record : historyRecords) {
                if (record.MSD_CORE_Resource_Id__c != null) {
                    resourceIds.add(record.MSD_CORE_Resource_Id__c);
                }
                if (record.MSD_CORE_Collection_Name__c != null) {
                    collectionIds.add(record.MSD_CORE_Collection_Name__c);
                }
            }

            // Query ContentVersion and Collection records if IDs are available
            Map<Id, ContentVersion> contentVersionMap = resourceIds.isEmpty() ? 
                new Map<Id, ContentVersion>() :
                new Map<Id, ContentVersion>(
                    [SELECT Id, Title, MSD_CORE_Expiration_Date__c, ContentDocumentId, MSD_CORE_Is_Active__c, MSD_CORE_Status__c, MSD_CORE_S3_Source_Path__c, MSD_CORE_HEQ_Content_Type__c
                 FROM ContentVersion
                    WHERE Id IN :resourceIds AND IsMajorVersion = TRUE AND IsLatest  = TRUE]
                );

            Map<Id, MSD_CORE_HEQ_Collection__c> collectionMap = collectionIds.isEmpty() ? 
                new Map<Id, MSD_CORE_HEQ_Collection__c>() :
                new Map<Id, MSD_CORE_HEQ_Collection__c>(
                    [SELECT Id, Name, MSD_CORE_Collection_Name__c
                    FROM MSD_CORE_HEQ_Collection__c
                    WHERE Id IN :collectionIds]
                );

            // Build the list of DownloadHistoryWrapper objects
            List<DownloadHistoryWrapper> historyWrapperList = new List<DownloadHistoryWrapper>();

            Map<id, ContentDocumentLink> userDocumentLinks = MSD_CORE_HEQ_Utility.getUserContentDocumentLinks();

            for (MSD_CORE_HEQ_Download_History__c record : historyRecords) {
                ContentVersion contentVersion = contentVersionMap.get(record.MSD_CORE_Resource_Id__c);
                MSD_CORE_HEQ_Collection__c collection = collectionMap.get(record.MSD_CORE_Collection_Name__c);

                DateTime expirationDate = contentVersion != null ? contentVersion.MSD_CORE_Expiration_Date__c : null;
                String formattedDate = (record.MSD_CORE_Downloaded_Date__c != null) ?
                                    record.MSD_CORE_Downloaded_Date__c.format('MM/dd/yyyy hh:mm a') : '';
                Boolean isExpired = expirationDate != null && expirationDate < Date.today();
                Boolean isActive = contentVersion != null ? contentVersion.MSD_CORE_Is_Active__c : false;
                String status = contentVersion != null ? contentVersion.MSD_CORE_Status__c : '';
                Boolean isApproved = ('Approved for Distribution'.equals(status) || 'Completed'.equals(status));
                Boolean hasAccess = contentVersion != null && userDocumentLinks.containsKey(contentVersion.ContentDocumentId);
                String collectionName = collection != null ? collection.MSD_CORE_Collection_Name__c : null;
                String collectionId = collection != null ? collection.Id : null;
                String s3SourcePath = contentVersion != null ? contentVersion.MSD_CORE_S3_Source_Path__c : '';
                String contentType = contentVersion != null ? contentVersion.MSD_CORE_HEQ_Content_Type__c : '';

                historyWrapperList.add(new DownloadHistoryWrapper(
                    contentVersion != null ? contentVersion.Id : null,
                    contentVersion != null ? contentVersion.Title : '',
                    formattedDate,
                    collectionName,
                    expirationDate,
                    contentVersion != null ? contentVersion.ContentDocumentId : null,
                    isExpired,
                    isActive,
                    isApproved,
                    hasAccess,
                    collectionId,
                    s3SourcePath,
                    contentType
                ));
            }

            return historyWrapperList;

        } catch (Exception ex) {
            throw new AuraHandledException('Error retrieving download history: ' + ex.getMessage());
        }
    }

    public class DownloadHistoryWrapper {
        @AuraEnabled
        public String resourceId;
        @AuraEnabled
        public String resourceTitle;
        @AuraEnabled
        public String downloadedDate;
        @AuraEnabled
        public String collectionName;
        @AuraEnabled
        public DateTime expirationDate;
        @AuraEnabled
        public String documentId;
        @AuraEnabled
        public Boolean isExpired;
        @AuraEnabled
        public Boolean isActive;
        @AuraEnabled
        public Boolean isApproved;
        @AuraEnabled
        public Boolean hasAccess;
        @AuraEnabled
        public String collectionId;
        @AuraEnabled
        public String s3SourcePath;
        @AuraEnabled
        public String contentType;

        public DownloadHistoryWrapper(String resourceId, String resourceTitle, String formattedDate, String collectionName, DateTime expirationDate, String documentId, Boolean isExpired, Boolean isActive, Boolean isApproved, Boolean hasAccess, String collectionId, String s3SourcePath, String contentType) {
            this.resourceId = resourceId;
            this.resourceTitle = resourceTitle;
            this.downloadedDate = formattedDate;
            this.collectionName = collectionName;
            this.expirationDate = expirationDate;
            this.documentId = documentId;
            this.isExpired = isExpired;
            this.isActive = isActive;
            this.isApproved = isApproved;
            this.hasAccess = hasAccess;
            this.collectionId = collectionId;
            this.s3SourcePath = s3SourcePath;
            this.contentType = contentType;
        }
    }
}