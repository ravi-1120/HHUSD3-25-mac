public without sharing class MSD_CORE_HEQ_ContentVersionController {
    public static Set<Id> contentDocumentIdList;
    public static List<ContentVersionDTO> gridRecentlyAddedItems;
    public static List<ContentVersionDTO> gridExpiringSoonItems;
    public static List<ContentVersionDTO> gridHEQItems;
    public static List<ContentVersionDTO> gridBRSItems;
    @AuraEnabled
    public static List<Map<String, String>> getRecords(String objectName, String fields, String conditions, String sortOrder, Integer limitSize) {
        System.debug('Fetching records for object: ' + objectName);
        System.debug('Fields: ' + fields);
        System.debug('Conditions: ' + conditions);
        System.debug('Sort order: ' + sortOrder);
        System.debug('Limit size: ' + limitSize); 
        
        List<Map<String, String>> result = new List<Map<String, String>>();
        List<Map<String, String>> updatedResult = new List<Map<String, String>>();
        List<SObject> records;
        Id currentUserId = UserInfo.getUserId();
        
        // Construct the query string dynamically
        String query = 'SELECT ' + fields + ' FROM ' + objectName;
        
        if (conditions != null && conditions != '') {
            query += ' WHERE ' + conditions + ' AND MSD_CORE_Is_Active__c = true AND MSD_CORE_Is_Thumbnail__c = false AND MSD_CORE_Status__c = \'Approved for Distribution\'';
        }else{
            query += ' WHERE MSD_CORE_Is_Active__c = true AND MSD_CORE_Is_Thumbnail__c = false AND MSD_CORE_Status__c = \'Approved for Distribution\'';
        }
        
        if (sortOrder != null && sortOrder != '') {
            query += ' ORDER BY ' + sortOrder;
        }
        
        if (limitSize != null && limitSize > 0) {
            query += ' LIMIT ' + limitSize;
        }
        
        System.debug('Generated Query: ' + query);
        try {
            records = Database.query(query);
            System.debug('Fetched records: ' + records);
            
            for (SObject record : records) {
                Map<String, String> recordMap = new Map<String, String>();
                for (String field : fields.split(',')) {
                    field = field.trim();
                    recordMap.put(field, String.valueOf(record.get(field)));
                }
                result.add(recordMap);
            }
            
            // updatedResult = MSD_CORE_HEQ_ContentVersionController.updateBookmarkedStatus(currentUserId, result);
            updatedResult = result;
            System.debug('Processed records: ' + result);
            System.debug('Updated ContentVersions: ' + updatedResult);
            
        } catch (Exception e) {
            System.debug('Error fetching records: ' + e.getMessage());
            MSD_CORE_ExceptionLogs.logException(e, 'HEQ_ContentVersionController', 'getRecords', null, 'Error');
            throw new AuraHandledException('Error fetching records: ' + e.getMessage());
        }
        
        return updatedResult;
    }
    
    @AuraEnabled
    public static List<Map<String, String>> getCustomerRecords(String userId, String fields, String conditions, String sortOrder, Integer limitSize) {
        System.debug('Fetching ContentVersions for user: ' + userId);
        System.debug('Fields: ' + fields);
        System.debug('Conditions: ' + conditions);
        System.debug('Sort order: ' + sortOrder);
        System.debug('Limit size: ' + limitSize);
        
        List<Map<String, String>> result = new List<Map<String, String>>();
        List<Map<String, String>> updatedResult = new List<Map<String, String>>();
        List<SObject> contentVersions;
        
        // Fetch AccountId based on userId
        User user = [SELECT AccountId FROM User WHERE Id = :userId LIMIT 1];
        Id accountId = user.AccountId;
        System.debug('AccountId for user: ' + accountId);
        
        if (accountId != null) {
            // Fetch ContentDocumentLinks for the AccountId
            List<ContentDocumentLink> documentLinks = [SELECT ContentDocumentId 
                                                       FROM ContentDocumentLink 
                                                       WHERE LinkedEntityId = :accountId];
            
            Set<Id> contentDocumentIds = new Set<Id>();
            for (ContentDocumentLink link : documentLinks) {
                contentDocumentIds.add(link.ContentDocumentId);
            }
            
            if (!contentDocumentIds.isEmpty()) {
                // Construct the query string dynamically
                String query = 'SELECT ' + fields + ' FROM ContentVersion WHERE ContentDocumentId IN :contentDocumentIds AND MSD_CORE_Is_Active__c = true AND MSD_CORE_Is_Thumbnail__c = false AND MSD_CORE_Status__c = \'Approved for Distribution\'  AND IsMajorVersion = TRUE AND IsLatest  = TRUE ';
                
                if (conditions != null && conditions != '') {
                    query += ' AND ' + conditions;
                }
                
                if (sortOrder != null && sortOrder != '') {
                    query += ' ORDER BY ' + sortOrder;
                }
                
                if (limitSize != null && limitSize > 0) {
                    query += ' LIMIT ' + limitSize;
                }
                
                System.debug('Generated Query: ' + query);
                
                try {
                    contentVersions = Database.query(query);
                    System.debug('Fetched ContentVersions: ' + contentVersions);
                    
                    for (SObject record : contentVersions) {
                        Map<String, String> recordMap = new Map<String, String>();
                        for (String field : fields.split(',')) {
                            field = field.trim();
                            recordMap.put(field, String.valueOf(record.get(field)));
                        }
                        result.add(recordMap);
                    }
                    
                    // updatedResult = MSD_CORE_HEQ_ContentVersionController.updateBookmarkedStatus(userId, result);
                    updatedResult = result;
                    System.debug('Processed ContentVersions: ' + result);
                    System.debug('Updated ContentVersions: ' + updatedResult);
                    
                } catch (Exception e) {
                    System.debug('Error fetching ContentVersions: ' + e.getMessage());
                    MSD_CORE_ExceptionLogs.logException(e, 'HEQ_ContentVersionController', 'getDynamicContentVersions', null, 'Error');
                    throw new AuraHandledException('Error fetching ContentVersions: ' + e.getMessage());
                }
            } else {
                System.debug('No ContentDocumentIds associated with the account');
            }
        } else {
            System.debug('No AccountId associated with the user');
        }
        
        return updatedResult;
    }
    
    /*This method is used to bookmark the resource and link it to user*/
    @AuraEnabled
    public static String bookmarkResource(Id userId, Id contentVersionId) {
        String result;
        String userEntityId;
        Id userPreferenceId;
        try {
            user a = [SELECT AccountId, Profile.Name FROM User WHERE Id = :userId LIMIT 1];
            Id accountId = a.AccountId;
            
            Id contentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersionId  AND IsMajorVersion = TRUE AND IsLatest  = TRUE  LIMIT 1].ContentDocumentId;
            
            if(a.Profile.Name == 'HEQ Customer'){
                userEntityId = [SELECT Id FROM MSD_CORE_HEQ_UserPreference__c WHERE MSD_CORE_Account__c = :accountId LIMIT 1].Id;
            }else{
                userEntityId = [SELECT Id FROM MSD_CORE_HEQ_UserPreference__c WHERE MSD_CORE_User__c = :userId LIMIT 1].Id;
            }
            
            Boolean linkExists = [SELECT COUNT() 
                                  FROM ContentDocumentLink 
                                  WHERE ContentDocumentId = :contentDocumentId 
                                  AND LinkedEntityId = :userEntityId 
                                  LIMIT 1] > 0;
            
            if (!linkExists) {
                ContentDocumentLink newLink = new ContentDocumentLink();
                newLink.ContentDocumentId = contentDocumentId;
                newLink.LinkedEntityId = userEntityId;
                newLink.ShareType = 'V';
                
                insert newLink;
            } else {
                System.debug('ContentDocumentLink already exists for ContentDocumentId: ' + contentDocumentId + ' and LinkedEntityId: ' + userPreferenceId);
            }
            result = 'success';
            
        } catch (QueryException qe) {
            System.debug('Query exception occurred in bookmarkResource method: ' + qe.getMessage());
            MSD_CORE_ExceptionLogs.logException(qe, 'HEQ_ContentVersionController', 'bookmarkResource', null, qe.getMessage());
        } catch (DmlException de) {
            System.debug('DML exception occurred in bookmarkResource method: ' + de.getMessage());
            MSD_CORE_ExceptionLogs.logException(de, 'HEQ_ContentVersionController', 'bookmarkResource', null, de.getMessage());
        } catch (Exception e) {
            System.debug('Exception occurred in bookmarkResource method: ' + e.getMessage());
            MSD_CORE_ExceptionLogs.logException(e, 'HEQ_ContentVersionController', 'bookmarkResource', null, e.getMessage());
        }
        
        return result;
    }
    
    /*This method is used to unbookmark the resources linked to the user*/
    @AuraEnabled
    public static String unBookmarkResource(Id userId, Id contentVersionId) {
        String result;
        String userEntityId;
        Id userPreferenceId;
        try {
            user a = [SELECT AccountId, Profile.Name FROM User WHERE Id = :userId LIMIT 1];
            Id accountId = a.AccountId;
            
            Id contentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersionId AND IsMajorVersion = TRUE AND IsLatest  = TRUE  LIMIT 1].ContentDocumentId;
            
            if(a.Profile.Name == 'HEQ Customer'){
                userEntityId = [SELECT Id FROM MSD_CORE_HEQ_UserPreference__c WHERE MSD_CORE_Account__c = :accountId LIMIT 1].Id;
            }else{
                userEntityId = [SELECT Id FROM MSD_CORE_HEQ_UserPreference__c WHERE MSD_CORE_User__c = :userId LIMIT 1].Id;
            }
            
            List<ContentDocumentLink> linksToDelete = [SELECT Id
                                                       FROM ContentDocumentLink
                                                       WHERE ContentDocumentId = :contentDocumentId
                                                       AND LinkedEntityId = :userEntityId];
            
            if (!linksToDelete.isEmpty()) {
                delete linksToDelete;
            }
            result = 'success';
            
        } catch (QueryException qe) {
            System.debug('Query exception occurred in unBookmarkResource method: ' + qe.getMessage());
            MSD_CORE_ExceptionLogs.logException(qe, 'HEQ_ContentVersionController', 'unBookmarkResource', null, qe.getMessage());
        } catch (DmlException de) {
            System.debug('DML exception occurred in unBookmarkResource method: ' + de.getMessage());
            MSD_CORE_ExceptionLogs.logException(de, 'HEQ_ContentVersionController', 'unBbookmarkResource', null, de.getMessage());
        } catch (Exception e) {
            System.debug('Exception occurred in unBookmarkResource method: ' + e.getMessage());
            MSD_CORE_ExceptionLogs.logException(e, 'HEQ_ContentVersionController', 'unBbookmarkResource', null, e.getMessage());
        }
        
        return result;
    }
    
    /*This method is used to return the status of resource bookmark*/
    public static List<Map<String, String>> updateBookmarkedStatus(String userId, List<Map<String, String>> result) {
        try {
            Id userEntityId;
            user a = [SELECT AccountId, Profile.Name FROM User WHERE Id = :userId LIMIT 1];
            Id accountId = a.AccountId;
            
            if(a.Profile.Name == 'HEQ Customer'){
                // userEntityId = [SELECT Id FROM MSD_CORE_HEQ_UserPreference__c WHERE MSD_CORE_Account__c = :accountId LIMIT 1].Id;
                userEntityId = accountId;
            }else{
                // userEntityId = [SELECT Id FROM MSD_CORE_HEQ_UserPreference__c WHERE MSD_CORE_User__c = :userId LIMIT 1].Id;
                userEntityId = a.Id;
            }
            
            if (userEntityId != null) {
                List<ContentDocumentLink> contentLinks = new List<ContentDocumentLink>();
                contentLinks = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :userEntityId];
                Set<Id> contentDocumentIds = new Set<Id>();
                for (ContentDocumentLink link : contentLinks) {
                    contentDocumentIds.add(link.ContentDocumentId);
                }
                
                List<ContentVersion> contentVersions = new List<ContentVersion>();
                if(!contentDocumentIds.isEmpty()){
                    contentVersions = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE ContentDocumentId IN :contentDocumentIds AND IsMajorVersion = TRUE AND IsLatest  = TRUE  AND MSD_CORE_Is_Active__c = true AND MSD_CORE_Is_Thumbnail__c = false];
                }
                
                Set<Id> contentVersionIds = new Set<Id>();
                for (ContentVersion version : contentVersions) {
                    contentVersionIds.add(version.Id);
                }
                
                for (Map<String, String> record : result) {
                    if (record.containsKey('Id')) {
                        String contentVersionId = record.get('Id');
                        if (contentVersionIds.contains(contentVersionId)) {
                            record.put('isBookmarked', 'true');
                        } else {
                            record.put('isBookmarked', 'false');
                        }
                    }
                }
            }
        } catch (Exception e) {
            System.debug('Exception occurred in updateBookmarkedStatus method: ' + e.getMessage());
            MSD_CORE_ExceptionLogs.logException(e, 'HEQ_ContentVersionController', 'updateBookmarkStatus', null, e.getMessage());
            throw e;
        }
        
        return result;
    }
    
    /*This method is used to fetch all the bookmarked resources linked to the user*/
    @AuraEnabled
    public static List<Map<String, String>> getUserResources() {
        List<Map<String, String>> result = new List<Map<String, String>>();
        Id userEntityId;
        
        try {
            Id currentUserId = UserInfo.getUserId();
            
            User user = [SELECT AccountId, Profile.Name FROM User WHERE Id = :currentUserId LIMIT 1];
            String profileName = user.Profile.Name;
            Id AccountId = user.AccountId;
            
            List<ContentVersion> contentVersions;
            
            if(profileName == 'HEQ Customer'){
                userEntityId = [SELECT Id FROM MSD_CORE_HEQ_UserPreference__c WHERE MSD_CORE_Account__c = :AccountId LIMIT 1].Id;
            }else{
                userEntityId = [SELECT Id FROM MSD_CORE_HEQ_UserPreference__c WHERE MSD_CORE_User__c = :currentUserId LIMIT 1].Id;
            }
            
            if (userEntityId != null) {
                List<ContentDocumentLink> contentLinks = [
                    SELECT ContentDocumentId
                    FROM ContentDocumentLink
                    WHERE LinkedEntityId = :userEntityId
                ];
                
                Set<Id> contentDocumentIds = new Set<Id>();
                for (ContentDocumentLink link : contentLinks) {
                    contentDocumentIds.add(link.ContentDocumentId);
                }
                
                contentVersions = [
                    SELECT Id, Title, MSD_CORE_Topic__c, MSD_CORE_Expiration_Date__c
                    FROM ContentVersion
                    WHERE ContentDocumentId IN :contentDocumentIds AND MSD_CORE_Is_Active__c = true AND MSD_CORE_Is_Thumbnail__c = false AND MSD_CORE_Status__c = 'Approved for Distribution' AND IsMajorVersion = TRUE AND IsLatest  = TRUE 
                ];
            }
            
            Set<String> fieldSet = new Set<String>{'Id', 'Title', 'MSD_CORE_Topic__c', 'MSD_CORE_Expiration_Date__c'};
                
                for (ContentVersion record : contentVersions) {
                    Map<String, String> recordMap = new Map<String, String>();
                    for (String field : fieldSet) {
                        recordMap.put(field, String.valueOf(record.get(field)));
                    }
                    result.add(recordMap);
                }
        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage());
            MSD_CORE_ExceptionLogs.logException(e, 'HEQ_ContentVersionController', 'getUserResources', null, e.getMessage());
        }
        
        return result;
    }
    
    @AuraEnabled
    public static List<ContentVersionDTO> getContentRecordsWrapper(List<ContentVersion> contentRecords) {
        List<ContentVersionDTO> gridItems = new List<ContentVersionDTO>();
        
        Date today = Date.today();
        
        for (ContentVersion cv : contentRecords) {
            //Integer expiryDays = cv.MSD_CORE_Expiration_Date__c != null ? today.daysBetween(cv.MSD_CORE_Expiration_Date__c) : 0;
            //String expiryDays = DateTime.newInstance(cv.MSD_CORE_Expiration_Date__c, Time.newInstance(0, 0, 0, 0)).format('MM/dd/yyyy');
            String expiryDays = '';
            if (cv.MSD_CORE_HEQ_Content_Type__c != 'External Link' && cv.MSD_CORE_HEQ_External_Link_Id__c != null) {
                if (cv.MSD_CORE_Expiration_Date__c != null && cv.MSD_CORE_Expiration_Date__c > today) {
                    expiryDays = DateTime.newInstance(cv.MSD_CORE_Expiration_Date__c, Time.newInstance(0, 0, 0, 0)).format('MM/dd/yyyy');
                } else {
                    continue;
                }
            } else {
                expiryDays = cv.MSD_CORE_Expiration_Date__c != null 
                    ? DateTime.newInstance(cv.MSD_CORE_Expiration_Date__c, Time.newInstance(0, 0, 0, 0)).format('MM/dd/yyyy') 
                    : '';
            }
            String filetype = '';
            if(cv.MSD_CORE_Video_Resource__c != null) {
                filetype = 'Video';
            } else {
                filetype = 'PDF';
            }
            
            gridItems.add(new ContentVersionDTO(
                cv.Id,
                cv.Title,
                cv.MSD_CORE_Therapeutic_Area__c,
                filetype,
                cv.ContentSize,
                expiryDays,
                cv.LastModifiedDate,
                cv.CreatedDate,
                cv.MSD_CORE_Resource_Code__c,
                cv.MSD_CORE_Topic__c,
                cv.contentDocumentId,
                cv.MSD_CORE_New_Item__c,
                cv.MSD_CORE_HEQ_Content_Type__c,
                cv.MSD_CORE_HEQ_URL__c,
                cv.MSD_CORE_S3_Source_Path__c,
                cv.MSD_CORE_HEQ_Is_Custom_Thumbnail__c,
                cv.MSD_CORE_Fulfillment_Method__c
            ));
        }
        
        return gridItems;
    }

    @AuraEnabled(cacheable=true)
    public static List<ContentVersionDTO> getRecentlyAddedRecords() {
        if(gridRecentlyAddedItems != NUll && gridRecentlyAddedItems.size() > 0){
            return gridRecentlyAddedItems;
        }
        String baseQuery = getBaseQuery();
        //Recently added 5 records
        baseQuery += ' ORDER BY CREATEDDATE DESC LIMIT 5'; 
        List<ContentVersion> contentRecords = Database.query(baseQuery);
        gridRecentlyAddedItems = getContentRecordsWrapper(contentRecords);
        return gridRecentlyAddedItems;
    }

    @AuraEnabled(cacheable=true)
    public static List<ContentVersionDTO> getHEQRecords() {
        
        if(gridHEQItems != NUll && gridHEQItems.size() > 0){
            return gridHEQItems;
        }
        String strTopics = System.Label.HealthEQ_Landing_Widget_Topics;
        strTopics = '\'' + strTopics.replace(';', '\',\'') + '\'';
        String baseQuery = getBaseQuery();
        baseQuery += ' AND MSD_CORE_Topic__c INCLUDES (' + strTopics + ')';
        //Recently added 5 records
        baseQuery += ' ORDER BY CREATEDDATE DESC LIMIT 5'; 
        List<ContentVersion> contentRecords = Database.query(baseQuery);
        gridHEQItems = getContentRecordsWrapper(contentRecords);
        return gridHEQItems;
    }

    @AuraEnabled(cacheable=true)
    public static List<ContentVersionDTO> getBRSRecords() {
        
        if(gridBRSItems != NUll && gridBRSItems.size() > 0){
            return gridBRSItems;
        }
        
        string strBRS = 'Business Review Summary';
        String baseQuery = getBaseQuery();
        baseQuery += ' AND MSD_CORE_HEQ_Content_Type__c = \'' + strBRS + '\'';
        //Recently added 5 records
        baseQuery += ' ORDER BY CREATEDDATE DESC LIMIT 5';
        List<ContentVersion> contentRecords = Database.query(baseQuery);
        gridBRSItems = getContentRecordsWrapper(contentRecords);
        return gridBRSItems;
    }

    @AuraEnabled(cacheable=true)
    public static List<ContentVersionDTO> getSlidesRecords() {
        
        if(gridBRSItems != NUll && gridBRSItems.size() > 0){
            return gridBRSItems;
        }
        
        string strBRS = 'Slides';
        String baseQuery = getBaseQuery();
        baseQuery += ' AND MSD_CORE_HEQ_Content_Type__c = \'' + strBRS + '\'';
        //Recently added 5 records
        baseQuery += ' ORDER BY CREATEDDATE DESC LIMIT 5';
        List<ContentVersion> contentRecords = Database.query(baseQuery);
        gridBRSItems = getContentRecordsWrapper(contentRecords);
        return gridBRSItems;
    }

    @AuraEnabled(cacheable=true)
    public static List<ContentVersionDTO> getNIAReportRecords() {
        
        if(gridBRSItems != NUll && gridBRSItems.size() > 0){
            return gridBRSItems;
        }
        
        string strBRS = 'NIA Report';
        String baseQuery = getBaseQuery();
        baseQuery += ' AND MSD_CORE_HEQ_Content_Type__c = \'' + strBRS + '\'';
        //Recently added 5 records
        baseQuery += ' ORDER BY CREATEDDATE DESC LIMIT 5';
        List<ContentVersion> contentRecords = Database.query(baseQuery);
        gridBRSItems = getContentRecordsWrapper(contentRecords);
        return gridBRSItems;
    }

    @AuraEnabled(cacheable=true)
    public static List<ContentVersionDTO> getExpiringSoonRecords() {
        if(gridExpiringSoonItems != NUll && gridExpiringSoonItems.size() > 0){
            return gridExpiringSoonItems;
        }
        String baseQuery = getBaseQuery();
        //Top 5 records based on expiry date
        baseQuery += ' ORDER BY MSD_CORE_EXPIRATION_DATE__c ASC LIMIT 5';
        List<ContentVersion> contentRecords = Database.query(baseQuery);
        gridExpiringSoonItems = getContentRecordsWrapper(contentRecords);
        return gridExpiringSoonItems;
    }

    public static String getBaseQuery(){
        String typeresource = '(\'Static\', \'External link\', \'Customizable\', \'Video\', \'Business review summary\', \'Artbank\', \'Slides\', \'NIA Report\')';
        String strQuery = 'SELECT Id, Description, Title, FileType, MSD_CORE_Is_Thumbnail__c, MSD_CORE_Is_Active__c,'+
            'MSD_CORE_Therapeutic_Area__c, MSD_CORE_Topic__c, MSD_CORE_Video_Resource__c, MSD_CORE_S3_Source_Path__c,'+
            'MSD_CORE_Expiration_Date__c, LastModifiedDate, CreatedDate, MSD_CORE_Resource_Code__c, MSD_CORE_Fulfillment_Method__c,'+ 
            'MSD_CORE_HEQ_Is_Custom_Thumbnail__c, ContentDocumentId, MSD_CORE_New_Item__c, ContentSize, MSD_CORE_Resource_Type__c,'+
            'MSD_CORE_HEQ_Content_Type__c, MSD_CORE_HEQ_External_Link_Id__c, MSD_CORE_HEQ_URL__c FROM ContentVersion';
        StrQuery += ' WHERE MSD_CORE_Is_Active__c = true AND IsMajorVersion = TRUE AND IsLatest  = TRUE AND MSD_CORE_Is_Thumbnail__c = false';
        StrQuery += ' AND MSD_CORE_Status__c = \'Approved for Distribution\'';
        StrQuery += ' AND MSD_CORE_HEQ_Content_Type__c IN '+ typeresource;
        //StrQuery += ' AND MSD_CORE_Delivery_Platform__c INCLUDES (\'HealthEQ (QRP)\')';
        
        if(contentDocumentIdList == null){
            getContentDocLinks();
        }
        if(contentDocumentIdList != NULL && contentDocumentIdList.size() > 0){
            String contentDocIds = '(';
            for(String contentDocId : contentDocumentIdList){
                contentDocIds += '\'' + contentDocId + '\',';
            }
            contentDocIds = contentDocIds.removeEnd(',');
            contentDocIds += ')';
        }
       
        return strQuery;
    }

    Public Static void getContentDocLinks(){
        List<ContentDocumentLink> contentDocumentLinkList = new List<ContentDocumentLink>();        
        contentDocumentIdList = new Set<Id>();        
        String profileName = [SELECT Id,Name FROM Profile WHERE Id =: UserInfo.getProfileId()].Name;
        if(profileName == LABEL.MSD_CORE_HEQ_CustomerProfile){            
            String AccountId = [SELECT Id,AccountId FROM User WHERE Id=: UserInfo.getUserId()].AccountId;            
            contentDocumentLinkList = [SELECT Id, ContentDocumentId, LinkedEntityId, ShareType, Visibility FROM ContentDocumentLink WHERE LinkedEntityId =: AccountId];
            for(ContentDocumentLink cdl: contentDocumentLinkList){
                contentDocumentIdList.add(cdl.ContentDocumentId);
            }
        }else {
            for(ContentDocumentLink cd: [SELECT Id, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId =: UserInfo.getUserId()]){
                contentDocumentIdList.add(cd.ContentDocumentId);
            }
        }
    }
    
    public class ContentVersionDTO {
        @AuraEnabled public String id {get; set;}
        @AuraEnabled public String FileType {get; set;}
        @AuraEnabled public Integer fileSize {get; set;}
        @AuraEnabled public String boldText {get; set;}
        @AuraEnabled public String normalText {get; set;}
        @AuraEnabled public String expiryDays {get; set;}
        @AuraEnabled public Datetime lastModifiedDate {get; set;}
        @AuraEnabled public Datetime createdDate {get; set;}
        @AuraEnabled public String resourceCode {get; set;}
        @AuraEnabled public String topic {get; set;}
        @AuraEnabled public String contentDocumentId {get; set;}
        @AuraEnabled public String headerColorCssClass {get; set;}
        @AuraEnabled public Boolean isNewItem {get; set;}
        @AuraEnabled public String resourceType {get; set;}
        @AuraEnabled public String externalLinkURL {get; set;}
        @AuraEnabled public String s3SourceURL {get; set;}
        @AuraEnabled public Boolean isCustomThumbnail {get; set;}
        @AuraEnabled public String dlMethod {get; set;}
        
        public ContentVersionDTO(String id, String boldText, String normalText, String fileType, Integer fileSize, String expiryDays, Datetime lastModifiedDate, Datetime createdDate, String resourceCode, String topic, String contentDocumentId, Boolean isNewItem, String resourceType, String externalLinkURL, String s3SourceURL, Boolean isCustomThumbnail, String dlMethod) {
            this.id = id;
            this.boldText = boldText;
            this.normalText = normalText;
            this.FileType = fileType;
            this.fileSize = fileSize;
            this.expiryDays = expiryDays;
            this.lastModifiedDate = lastModifiedDate;
            this.createdDate = createdDate; 
            this.resourceCode = resourceCode;
            this.topic = topic;
            this.contentDocumentId = contentDocumentId;
            this.resourceType = resourceType; 
            this.externalLinkURL = externalLinkURL;
            this.s3SourceURL = s3SourceURL;
            this.isCustomThumbnail = isCustomThumbnail;
            this.isNewItem = isNewItem;
            this.dlMethod = dlMethod;
            if(fileType == 'PDF') {
                this.headerColorCssClass = 'header-color-2';
            } else if(fileType == 'Video') {
                this.headerColorCssClass = 'header-color-3';
            }
        }
    }
    
    public class PicklistOption {
        @AuraEnabled public String label;
        @AuraEnabled public String value;
    }
    
    @AuraEnabled
    public static List<PicklistOption> getPicklist(String objectApiName, String fieldApiName) {
        List<PicklistOption> picklistOptions = new List<PicklistOption>();
        Schema.SObjectType sObjType = Schema.getGlobalDescribe().get(objectApiName);
        if (sObjType == null) {
            return null;
        }
        Schema.DescribeSObjectResult objDescribe = sObjType.getDescribe();
        Schema.DescribeFieldResult fieldDescribe = objDescribe.fields.getMap().get(fieldApiName).getDescribe();
        for (Schema.PicklistEntry picklistEntry : fieldDescribe.getPicklistValues()) {
            PicklistOption option = new PicklistOption();
            option.label = picklistEntry.getLabel();
            option.value = picklistEntry.getValue();
            picklistOptions.add(option);
        }
        return picklistOptions;
    }
    
    /* This method returns content version records based on the inputs provided and uses fieldset to get list of fields dynamically */
    @AuraEnabled
    public static List<ContentVersion> getContentVersionData(
        String resourceType, 
        List<String> keywords, 
        String topic, 
        String therapeuticArea, 
        String orderByField, 
        String orderDirection, 
        Integer limitVal,
        String status
    ) {
        List<ContentVersion> contentVersionRecords = new List<ContentVersion>();
        String baseQuery;
        
        try {
            /* Validate orderDirection */
            if (String.isNotBlank(orderDirection) && 
                !(orderDirection.equalsIgnoreCase('ASC') || orderDirection.equalsIgnoreCase('DESC'))) {
                    throw new IllegalArgumentException('Invalid order direction. Must be ASC or DESC.');
                }
            
            /* Use FieldSet for dynamic field selection */
            Schema.FieldSet fs = Schema.SObjectType.ContentVersion.FieldSets.HEQ_Content_Version_Fields;
            baseQuery = 'SELECT ContentDocumentId, ';
            
            /* Add fields dynamically from the field set */
            for (Schema.FieldSetMember fsm : fs.getFields()) {
                baseQuery += fsm.getFieldPath() + ', ';
            }
            baseQuery = baseQuery.substring(0, baseQuery.length() - 2);
            baseQuery += ' FROM ContentVersion WHERE MSD_CORE_Is_Active__c = true AND IsMajorVersion = TRUE AND IsLatest  = TRUE ' + 
                ' AND MSD_CORE_Is_Thumbnail__c = false';
            
            /* Apply dynamic status filter */
            if (String.isNotBlank(status)) {
                baseQuery += ' AND (MSD_CORE_Status__c = \'Draft\' OR MSD_CORE_Status__c = \'Completed\')';
                baseQuery += ' AND MSD_CORE_HEQ_Associated_Template__r.MSD_CORE_HEQ_Cloned_User__c = \'' + UserInfo.getUserId() + '\'';
            } else {
                baseQuery += ' AND MSD_CORE_Status__c = \'Approved for Distribution\'';
            }
            
            /* Apply additional filters */
            if (String.isNotBlank(resourceType)) {
                baseQuery += ' AND MSD_CORE_HEQ_Content_Type__c = :resourceType';
            }
            
            /* Keywords search */
            if (keywords != null && !keywords.isEmpty()) {
                List<String> likeClauses = new List<String>();
                
                for (String keyword : keywords) {
                    keyword = '%' + keyword + '%';
                    likeClauses.add('Title LIKE \'' + keyword + '\'');
                }
                
                String likeQuery = String.join(likeClauses, ' AND ');
                baseQuery += ' AND (' + likeQuery + ')';
            }
            
            if (String.isNotBlank(topic)) {
                //baseQuery += ' AND MSD_CORE_Topic__c = :topic';
                baseQuery += ' AND MSD_CORE_Topic__c INCLUDES (:topic)';
            }
            
            if (String.isNotBlank(therapeuticArea)) {
                baseQuery += ' AND MSD_CORE_Therapeutic_Area__c INCLUDES (:therapeuticArea)';
                //baseQuery += ' AND MSD_CORE_Therapeutic_Area__c = :therapeuticArea';
            }
            
            Set<Id> contentDocumentIds = new Set<Id>();
            /* Fetch customer resources based on LinkedEntityId */
            User currentUser = [SELECT Id, Profile.Name, AccountId FROM User WHERE Id = :UserInfo.getUserId()];
            if (currentUser.Profile.Name == LABEL.MSD_CORE_HEQ_CustomerProfile) {
                List<ContentDocumentLink> documentLinks = [
                    SELECT ContentDocumentId 
                    FROM ContentDocumentLink 
                    WHERE LinkedEntityId = :currentUser.AccountId
                ];
                
                for (ContentDocumentLink link : documentLinks) {
                    contentDocumentIds.add(link.ContentDocumentId);
                }
                
                if (!contentDocumentIds.isEmpty()) {
                    baseQuery += ' AND ContentDocumentId IN :contentDocumentIds';
                    //baseQuery += ' AND MSD_CORE_HEQ_Associated_Template__r.MSD_CORE_HEQ_Cloned_User__r == \'' + UserInfo.getUserId() + '\'';
                }
            } 
            /*else {
                List<ContentDocumentLink> documentLinks = [
                    SELECT ContentDocumentId 
                    FROM ContentDocumentLink 
                    WHERE LinkedEntityId = :currentUser.Id
                ];

                for (ContentDocumentLink link : documentLinks) {
                    contentDocumentIds.add(link.ContentDocumentId);
                }
                
                if (!contentDocumentIds.isEmpty()) {
                    baseQuery += ' AND ContentDocumentId IN :contentDocumentIds';
                } 
            }*/

            System.debug('Content Document Ids Customer >> ' +  contentDocumentIds);
            
            /* Add ordering and limit */
            if (String.isNotBlank(orderByField)) {
                baseQuery += ' ORDER BY ' + orderByField;
                if (String.isNotBlank(orderDirection)) {
                    baseQuery += ' ' + orderDirection;
                }
            }
            
            if (limitVal != null && limitVal > 0) {
                baseQuery += ' LIMIT :limitVal';
            }
            
            /* Execute query */
            contentVersionRecords = Database.query(baseQuery);
        } catch (Exception e) {
            System.debug('Error occurred: ' + e.getMessage());
            throw new CustomException('An error occurred while fetching content versions: ' + e.getMessage() + e.getLineNumber());
        }
        
        return contentVersionRecords;
    }

    @AuraEnabled(cacheable=true)
    public static List<ContentVersion> getContentVersionDataHome(
        String topic,
        String therapeuticArea,
        String orderByField, 
        String orderDirection
    ) {
        List<ContentVersion> contentVersionRecords = new List<ContentVersion>();
        String baseQuery;

        try {
            Schema.FieldSet fs = Schema.SObjectType.ContentVersion.FieldSets.HEQ_Content_Version_Fields;
            baseQuery = 'SELECT ContentDocumentId, ';

            for (Schema.FieldSetMember fsm : fs.getFields()) {
                baseQuery += fsm.getFieldPath() + ', ';
            }
            baseQuery = baseQuery.substring(0, baseQuery.length() - 2);
            baseQuery += ' FROM ContentVersion WHERE MSD_CORE_Is_Active__c = true AND IsMajorVersion = TRUE AND MSD_CORE_Status__c = \'Approved for Distribution\' AND IsLatest = TRUE ' + 
                ' AND MSD_CORE_Is_Thumbnail__c = false';

            System.debug('therapeuticArea>>>' + therapeuticArea);
            String therapeuticAreaList;
            List<String> therapeuticAreas = therapeuticArea.split(','); 
            if(therapeuticAreas.size()==1){
                therapeuticAreaList = '\'' + therapeuticAreas[0] + '\'';
            }else{
                therapeuticAreaList = '\'' + String.join(therapeuticAreas, '\', \'') + '\'';
            }

            if (String.isNotBlank(topic) && String.isNotBlank(therapeuticArea)) {
                baseQuery += ' AND (MSD_CORE_Topic__c INCLUDES (:topic) OR MSD_CORE_Therapeutic_Area__c INCLUDES (' + therapeuticAreaList + '))';
            }

            /* Add ordering and limit */
            if (String.isNotBlank(orderByField)) {
                baseQuery += ' ORDER BY ' + orderByField;
                if (String.isNotBlank(orderDirection)) {
                    baseQuery += ' ' + orderDirection;
                }
            }

            Set<Id> contentDocumentIds = new Set<Id>();
            User currentUser = [SELECT Id, Profile.Name, AccountId FROM User WHERE Id = :UserInfo.getUserId()];

            if (currentUser.Profile.Name == LABEL.MSD_CORE_HEQ_CustomerProfile) {
                List<ContentDocumentLink> documentLinks = [
                    SELECT ContentDocumentId 
                    FROM ContentDocumentLink 
                    WHERE LinkedEntityId = :currentUser.AccountId
                ];
                for (ContentDocumentLink link : documentLinks) {
                    contentDocumentIds.add(link.ContentDocumentId);
                }
                if (!contentDocumentIds.isEmpty()) {
                    baseQuery += ' AND ContentDocumentId IN :contentDocumentIds';
                    baseQuery += ' AND MSD_CORE_HEQ_Associated_Template__r.MSD_CORE_HEQ_Cloned_User__r.Profile.Name == \'' + Label.MSD_CORE_HEQ_CustomerProfile + '\'';
                }
            }
            /* else {
                List<ContentDocumentLink> documentLinks = [
                    SELECT ContentDocumentId 
                    FROM ContentDocumentLink 
                    WHERE LinkedEntityId = :currentUser.Id
                ];
                for (ContentDocumentLink link : documentLinks) {
                    contentDocumentIds.add(link.ContentDocumentId);
                }
                if (!contentDocumentIds.isEmpty()) {
                    baseQuery += ' AND ContentDocumentId IN :contentDocumentIds';
                }
            }*/

            System.debug('Content Document Ids: ' + contentDocumentIds);

            System.debug('Base Query>>>' + baseQuery);

            contentVersionRecords = Database.query(baseQuery);

        } catch (Exception e) {
            System.debug('Error occurred: ' + e.getMessage());
            throw new CustomException('An error occurred while fetching content versions: ' + e.getMessage() + e.getLineNumber());
        }

        return contentVersionRecords;
    }
    
    @AuraEnabled
    public static List<ContentWorkspaceMember> getFolders() {
        try {
            List<ContentWorkspace> cwfolders = [SELECT Id, Name FROM ContentWorkspace WHERE Name != 'Asset Library'];
            List<Id> cwids = new List<Id>();
            if (cwfolders.size()>0) {
                for (ContentWorkspace cw : cwfolders) {
                    cwids.add(cw.Id);
                }
            }
            
            return [SELECT Id, ContentWorkspaceId, ContentWorkspace.Name, ContentWorkspace.LastModifiedDate, MemberId, Member.Name FROM ContentWorkspaceMember WHERE ContentWorkspaceId =: cwids AND MemberId =: UserInfo.getUserId()];
            
        } catch (Exception e) {
            System.debug('Error>>'+e.getLineNumber() + '--' + e.getMessage());
            return new List<ContentWorkspaceMember>();
        }
    }
    
    @AuraEnabled
    public static List<ContentVersion> getFoldersResources(String folderId) {
        try {
            List<ContentDocumentLink> cdlink = [SELECT Id, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId =: folderId];
            List<Id> cdid = new List<Id>();
            for (ContentDocumentLink cd : cdlink) {
                cdid.add(cd.ContentDocumentId);
            }
            return [SELECT Id, Description, Title, ContentDocumentId, FileType, MSD_CORE_Is_Thumbnail__c, MSD_CORE_HEQ_URL__c, MSD_CORE_Is_Active__c, MSD_CORE_Therapeutic_Area__c, MSD_CORE_Topic__c, MSD_CORE_S3_Source_Path__c, MSD_CORE_Video_Resource__c, MSD_CORE_Expiration_Date__c, LastModifiedDate, MSD_CORE_Resource_Code__c, MSD_CORE_Fulfillment_Method__c, CreatedDate, MSD_CORE_New_Item__c, MSD_CORE_Resource_Type__c, MSD_CORE_HEQ_Content_Type__c FROM ContentVersion WHERE ContentDocumentId =: cdid AND MSD_CORE_Status__c = 'Approved for Distribution' AND IsMajorVersion = TRUE AND IsLatest  = TRUE  ];
        } catch (Exception e) {
            System.debug('Error>>'+e.getLineNumber() + '--' + e.getMessage());
            return new List<ContentVersion>();
        }
    }
    
    @AuraEnabled
    public static String updateContentVersionStatus(Id contentVersionId) {
        if (contentVersionId == null) {
            throw new IllegalArgumentException('ContentVersionId and Status must be provided.');
        }
        
        try {
            ContentVersion cv = [SELECT Id, MSD_CORE_Status__c FROM ContentVersion WHERE Id = :contentVersionId AND IsMajorVersion = TRUE AND IsLatest  = TRUE  LIMIT 1];
            if (cv != null) {
                cv.MSD_CORE_Status__c = 'Inactive';
                update cv;
                return 'Status updated successfully to Inactive.';
            } else {
                return 'ContentVersion record not found.';
            }
        } catch (Exception e) {
            throw new CustomException('Error updating status: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static List<SelectOption> getSearchCategoryOptions(String parentCategoryName) {
        
        List<MSD_CORE_HEQ_Search_Category__c> categories = [
            SELECT Name
            FROM MSD_CORE_HEQ_Search_Category__c
            WHERE MSD_CORE_HEQ_Parent_Category__r.Name = :parentCategoryName
            ORDER BY Name ASC
        ];
        
        List<SelectOption> options = new List<SelectOption>();
        for (MSD_CORE_HEQ_Search_Category__c category : categories) {
            options.add(new SelectOption(category.Name, category.Name));
        }
        
        return options;
    }
    
    public class SelectOption {
        @AuraEnabled public String value;
        @AuraEnabled public String label;
        
        public SelectOption(String value, String label) {
            this.value = value;
            this.label = label;
        }
    }

    @AuraEnabled(cacheable=true)
    public static Map<String, List<String>> getFilterOptions(List<String> fieldApiNames) {
        Map<String, List<String>> options = new Map<String, List<String>>();
        for (String fieldName : fieldApiNames) {
            options.put(fieldName, getPicklistValues('ContentVersion', fieldName));
        }
        return options;
    }

    private static List<String> getPicklistValues(String sObjectName, String fieldName) {
        List<String> values = new List<String>();
        Schema.DescribeFieldResult fieldResult = Schema.getGlobalDescribe()
            .get(sObjectName)
            .getDescribe()
            .fields.getMap().get(fieldName)
            .getDescribe();

        for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) {
            values.add(entry.getLabel());
        }
        return values;
    }

    @AuraEnabled
    public static List<fileSearchWrapper> searchContentVersions(Map<String, String> filters, Boolean defaultSearch, Integer pageSize, Integer pageNumber) {
        try {
            String contentType = filters.get('contentType');
            String status = filters.get('status');
            String title = filters.get('title');
            String fulfillmentMethod = filters.get('fulfillmentMethod');
            String isActiveStr = filters.get('isActive');
            String isPrintFileReadyStr = filters.get('isPrintFileReady');
            String channel = filters.get('channel');
            String isManualUploadedStr = filters.get('isManualUploaded');
            Boolean isManualUploaded = (String.isNotBlank(isManualUploadedStr)) ? Boolean.valueOf(isManualUploadedStr) : null;
            Boolean isPrintFileFilter = (String.isNotBlank(isPrintFileReadyStr)) ? Boolean.valueOf(isPrintFileReadyStr) : null;

            String integrationusername = System.Label.MSD_CORE_HEQ_Integration_Username;

            if (pageSize == null || pageSize <= 0) pageSize = 25;
            if (pageNumber == null || pageNumber <= 0) pageNumber = 1;
            Integer offset = (pageNumber - 1) * pageSize;

            Schema.FieldSet fs = Schema.SObjectType.ContentVersion.FieldSets.HEQ_Content_Version_Fields;
            List<String> fieldNames = new List<String>();
            for (Schema.FieldSetMember f : fs.getFields()) {
                fieldNames.add(f.getFieldPath());
            }

            if (!fieldNames.contains('Id')) fieldNames.add('Id');
            if (!fieldNames.contains('ContentDocumentId')) fieldNames.add('ContentDocumentId');

            String query = 'SELECT ' + String.join(fieldNames, ', ') +
                        ', Owner.Name,MSD_CORE_HEQ_is_Print_File__c, MSD_CORE_Print_Ready_File_Id__c ' +
                        'FROM ContentVersion ' +
                        'WHERE IsLatest = true AND IsMajorVersion = true AND MSD_CORE_Delivery_Platform__c INCLUDES (\'HealthEQ (QRP)\')';

            if (defaultSearch == true) {
                query += ' AND MSD_CORE_Status__c = \'Approved for Distribution\' AND MSD_CORE_Is_Active__c = true AND MSD_CORE_HEQ_Content_Type__c != \'Collection Banner Image\'';
            }

            if (String.isNotBlank(contentType)) {
                query += ' AND MSD_CORE_HEQ_Content_Type__c = :contentType';
            }
            if (String.isNotBlank(status)) {
                query += ' AND MSD_CORE_Status__c = :status';
            }

            if (String.isNotBlank(isActiveStr)) {
                if (isActiveStr == 'Active') {
                    query += ' AND MSD_CORE_Is_Active__c = true';
                } else if (isActiveStr == 'Inactive') {
                    query += ' AND MSD_CORE_Is_Active__c = false';
                }
            }

            if(channel != 'Both'){
                if (channel == 'Print') {
                    query += ' AND MSD_CORE_HEQ_is_Print_File__c = true';
                } else {
                    query += ' AND MSD_CORE_HEQ_is_Print_File__c = false';
                }
            }

            if (String.isNotBlank(fulfillmentMethod)) {
                query += ' AND MSD_CORE_Fulfillment_Method__c INCLUDES (:fulfillmentMethod)';
            }
            if (String.isNotBlank(title)) {
                String titleLike = '%' + title + '%';
                query += ' AND (Title LIKE :titleLike OR MSD_CORE_Resource_Code__c LIKE :titleLike)';
            }

            if(isManualUploaded) {
                query += ' AND CreatedBy.Username != \'' +integrationusername+ '\' ';
            }

            // query += ' ORDER BY LastModifiedDate DESC LIMIT :pageSize OFFSET :offset';
            query += ' ORDER BY LastModifiedDate DESC';

            System.debug('query ::>>'+query);

            List<ContentVersion> contentVersions = Database.query(query);
            if (contentVersions.isEmpty()) {
                return new List<fileSearchWrapper>();
            }

            Boolean enableCollabGroupSearch = String.valueOf(Label.MSD_CORE_HEQ_Enable_CollabGroup_Search).toLowerCase() == 'true';

            // Map<Id, String> docIdToGroupNames = new Map<Id, String>();
            // if (enableCollabGroupSearch) {
            //     Set<Id> docIds = new Set<Id>();
            //     for (ContentVersion cv : contentVersions) {
            //         docIds.add(cv.ContentDocumentId);
            //     }

            //     List<ContentDocumentLink> links = [
            //         SELECT ContentDocumentId, LinkedEntityId
            //         FROM ContentDocumentLink
            //         WHERE ContentDocumentId IN :docIds
            //     ];

            //     Set<Id> groupIds = new Set<Id>();
            //     for (ContentDocumentLink link : links) {
            //         groupIds.add(link.LinkedEntityId);
            //     }

            //     Map<Id, String> groupIdToName = new Map<Id, String>();
            //     for (CollaborationGroup g : [SELECT Id, Name FROM CollaborationGroup WHERE Id IN :groupIds]) {
            //         groupIdToName.put(g.Id, g.Name);
            //     }

            //     for (ContentDocumentLink link : links) {
            //         String groupName = groupIdToName.get(link.LinkedEntityId);
            //         if (String.isNotBlank(groupName)) {
            //             if (!docIdToGroupNames.containsKey(link.ContentDocumentId)) {
            //                 docIdToGroupNames.put(link.ContentDocumentId, groupName);
            //             } else {
            //                 docIdToGroupNames.put(link.ContentDocumentId, docIdToGroupNames.get(link.ContentDocumentId) + ', ' + groupName);
            //             }
            //         }
            //     }
            // }

            Set<Id> versionIds = new Set<Id>();
            Set<Id> documentIds = new Set<Id>();

            for (ContentVersion cv : contentVersions) {
                if (cv.MSD_CORE_Print_Ready_File_Id__c != null) {
                    if (cv.MSD_CORE_Print_Ready_File_Id__c.startsWith('068')) {
                        versionIds.add(cv.MSD_CORE_Print_Ready_File_Id__c);
                    } else if (cv.MSD_CORE_Print_Ready_File_Id__c.startsWith('069')) {
                        documentIds.add(cv.MSD_CORE_Print_Ready_File_Id__c);
                    }
                }
            }

            Map<Id, ContentVersion> versionIdMap = new Map<Id, ContentVersion>(
                [SELECT Id, Title, ContentDocumentId FROM ContentVersion WHERE Id IN :versionIds AND MSD_CORE_HEQ_is_Print_File__c = true]
            );
            Map<Id, ContentVersion> documentIdMap = new Map<Id, ContentVersion>();

            if (!documentIds.isEmpty()) {
                for (ContentVersion cv : [
                    SELECT Id, Title, ContentDocumentId FROM ContentVersion WHERE ContentDocumentId IN :documentIds AND MSD_CORE_HEQ_is_Print_File__c = true
                ]) {
                    documentIdMap.put(cv.ContentDocumentId, cv);
                }
            }


            List<fileSearchWrapper> result = new List<fileSearchWrapper>();
            for (ContentVersion cv : contentVersions) {               
                                
                fileSearchWrapper wrap = new fileSearchWrapper();
                // cv.MSD_CORE_Expiration_Date__c = (cv.MSD_CORE_Expiration_Date__c != null) ? cv.MSD_CORE_Expiration_Date__c.addDays(1) : null;
                wrap.version = cv;
                wrap.ownerName = cv.Owner != null ? cv.Owner.Name : '';
                // wrap.groupNames = enableCollabGroupSearch ? (docIdToGroupNames.get(cv.ContentDocumentId) != null ? docIdToGroupNames.get(cv.ContentDocumentId) : '') : '';
                wrap.channel = cv.MSD_CORE_HEQ_is_Print_File__c ? 'Print' : 'Digital';
                wrap.isActive = cv.MSD_CORE_Is_Active__c ? 'Active' : 'Inactive';
                
                if (cv.MSD_CORE_Print_Ready_File_Id__c != null) {
                    ContentVersion printCV;
                    if (cv.MSD_CORE_Print_Ready_File_Id__c.startsWith('068')) {
                        printCV = versionIdMap.get(cv.MSD_CORE_Print_Ready_File_Id__c);
                    } else if (cv.MSD_CORE_Print_Ready_File_Id__c.startsWith('069')) {
                        printCV = documentIdMap.get(cv.MSD_CORE_Print_Ready_File_Id__c);
                    }

                    if (printCV != null) {
                        wrap.printVersionFileName = printCV.Title;
                        wrap.printDocFileId = printCV.ContentDocumentId;
                    }
                }

                result.add(wrap);
            }

            return result;

        } catch (Exception e) {
            throw new AuraHandledException('Error while searching content: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static Map<Id, String> getCollaborationGroups(List<Id> docIds) {
        try {
            Map<Id, String> docIdToGroupNames = new Map<Id, String>();
            List<ContentDocumentLink> links = [
                SELECT ContentDocumentId, LinkedEntityId
                FROM ContentDocumentLink
                WHERE ContentDocumentId IN :docIds
            ];

            Set<Id> groupIds = new Set<Id>();
            for (ContentDocumentLink link : links) {
                groupIds.add(link.LinkedEntityId);
            }

            Map<Id, String> groupIdToName = new Map<Id, String>();
            for (CollaborationGroup g : [SELECT Id, Name FROM CollaborationGroup WHERE Id IN :groupIds]) {
                groupIdToName.put(g.Id, g.Name);
            }

            for (ContentDocumentLink link : links) {
                String groupName = groupIdToName.get(link.LinkedEntityId);
                if (String.isNotBlank(groupName)) {
                    if (!docIdToGroupNames.containsKey(link.ContentDocumentId)) {
                        docIdToGroupNames.put(link.ContentDocumentId, groupName);
                    } else {
                        docIdToGroupNames.put(link.ContentDocumentId, docIdToGroupNames.get(link.ContentDocumentId) + ', ' + groupName);
                    }
                }
            }
            return docIdToGroupNames;
        } catch(Exception e) {
            System.debug('Error in Exception>> '+e.getMessage() + '---' +e.getLineNumber());
            return null;
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<ContentVersion> getRecordsByResourceCode(String resourceCode) {
        if (String.isBlank(resourceCode)) return new List<ContentVersion>();

         List<MSD_CORE_HEQ_Column_Config__mdt> configs = [
            SELECT Field_Name__c 
            FROM MSD_CORE_HEQ_Column_Config__mdt
            WHERE Include_in_Print_Screen__c = true AND Field_Name__c != 'titleLink' AND Field_Name__c != null
            ORDER BY SortOrder__c ASC NULLS LAST 
        ];

        List<String> fieldNames = new List<String>();
        for (MSD_CORE_HEQ_Column_Config__mdt config : configs) {
            fieldNames.add(config.Field_Name__c.trim());
        }
        if (!fieldNames.contains('Id')) fieldNames.add('Id');
        if (!fieldNames.contains('Title')) fieldNames.add('Title');
        if (!fieldNames.contains('ContentDocumentId')) fieldNames.add('ContentDocumentId');
        
        String query = 'SELECT ' + String.join(fieldNames, ',') + ' FROM ContentVersion WHERE MSD_CORE_Resource_Code__c = :resourceCode AND MSD_CORE_HEQ_is_Print_File__c = true';
        
        return Database.query(query);
    }

    @AuraEnabled
    public static List<ContentVersion> updateResource(Id firstId, Id secondId) {
        try {
       // Query for the first ContentDocument to get LatestPublishedVersionId
        List<ContentDocument> firstCDList = [
            SELECT Id, LatestPublishedVersionId 
            FROM ContentDocument 
            WHERE Id = :firstId
        ];
        
        // Query for the second ContentDocument to get LatestPublishedVersionId
        List<ContentDocument> secondCDList = [
            SELECT Id, LatestPublishedVersionId 
            FROM ContentDocument 
            WHERE Id = :secondId
        ];

        String firstLatestVersionId = firstCDList[0].LatestPublishedVersionId;
        String secondLatestVersionId = secondCDList[0].LatestPublishedVersionId;
        
         List<ContentVersion> firstCVList = [
            SELECT Id, MSD_CORE_Print_Ready_File_Id__c 
            FROM ContentVersion 
            WHERE Id = :firstLatestVersionId
        ];
        
        List<ContentVersion> secondCVList = [
            SELECT Id 
            FROM ContentVersion 
            WHERE Id = :secondLatestVersionId
        ];
        
        // Get the ContentVersion objects
        ContentVersion firstCV = firstCVList[0];
        ContentVersion secondCV = secondCVList[0];
        
        // Update first ContentVersion with the second ContentVersion's Id
        firstCV.MSD_CORE_Print_Ready_File_Id__c = secondCV.Id;
        update firstCV;

        // Return both versions
        return new List<ContentVersion>{ firstCV, secondCV };

        } catch (Exception e) {
            throw new AuraHandledException('Error in updateResource: ' + e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<MSD_CORE_HEQ_Column_Config__mdt> getColumnConfig() {
        try {
            return [
                SELECT Label__c, Field_Name__c, Data_Type__c, Sortable__c, SortOrder__c, Wrap_Text__c
                FROM MSD_CORE_HEQ_Column_Config__mdt WHERE Include_in_Print_Screen__c = false
                ORDER BY SortOrder__c ASC NULLS LAST
            ];
        } catch (Exception ex) {
            System.debug('Error in getColumnConfig: ' + ex.getMessage());
            throw new AuraHandledException('Failed to load column configuration: ' + ex.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<Map<String, String>> getPrintFileColumnConfig() {
        List<Map<String, String>> columnConfig = new List<Map<String, String>>();

        // Query all records in the custom metadata type
        List<MSD_CORE_HEQ_Column_Config__mdt> configs = [
            SELECT Label__c, Field_Name__c, Data_Type__c, SortOrder__c
            FROM MSD_CORE_HEQ_Column_Config__mdt WHERE Include_in_Print_Screen__c  = true ORDER BY SortOrder__c ASC NULLS LAST 
        ];
        System.debug('Fetched metadata configs: ' + configs);

        for (MSD_CORE_HEQ_Column_Config__mdt config : configs) {
            Map<String, String> column = new Map<String, String>{
                'label' => config.Label__c,
                'fieldName' => config.Field_Name__c,
                'columnType' => config.Data_Type__c            
            };
            columnConfig.add(column);
            System.debug('Processed column config: ' + column);
        }

        System.debug('Final columnConfig to return: ' + columnConfig);
        return columnConfig;
    }



    public class fileSearchWrapper {
        @AuraEnabled public ContentVersion version;
        @AuraEnabled public String ownerName;
        @AuraEnabled public String groupNames;
        @AuraEnabled public String channel;
        @AuraEnabled public String isActive;
        @AuraEnabled public String printVersionFileName;
        @AuraEnabled public String printDocFileId;
    }


    public class CustomException extends Exception {}
}