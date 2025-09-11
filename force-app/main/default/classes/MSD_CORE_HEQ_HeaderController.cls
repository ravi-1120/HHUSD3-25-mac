public without sharing class MSD_CORE_HEQ_HeaderController {
    
    @AuraEnabled
    public static List<MSD_CORE_HEQ_Header_Config__mdt> retrieveHeqHeaderMetadata(){
        try {
            
            String profileName = [SELECT Id,Name FROM Profile WHERE ID =: Userinfo.getProfileId()].Name;

            String getProfileName;
            if(profileName == LABEL.MSD_CORE_HEQ_CustomerProfile){
                getProfileName = LABEL.MSD_CORE_HEQ_CustomerProfile;
            }else{
                getProfileName = LABEL.MSD_CORE_HEQ_AEProfile;
            }
            
            return [SELECT Id, Label, URL__c, Icon__c, Profile__c, Order__c, IsActive__c, Menu_Type__c FROM MSD_CORE_HEQ_Header_Config__mdt WHERE IsActive__c = true AND Profile__c =: getProfileName ORDER BY Order__c];
            
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static User getuser(String userId){
        String userIdVar = UserInfo.getUserId();
        return [SELECT Id, Name, FirstName, LAstName, ProfileId, Profile.Name, AccountId, Account.PhotoUrl, Username, UserRole.Name, Phone, Email, LanguageLocaleKey, TimeZoneSidKey, Country, FullPhotoUrl FROM User WHERE id =: userIdVar];
    }
    
    @AuraEnabled(cacheable=true)
    public static String getUserProfileName() {
        Id userId = UserInfo.getUserId();
        User user = [SELECT Profile.Name FROM User WHERE Id = :userId LIMIT 1];
        return user.Profile.Name;
    }
    
    @AuraEnabled
    public static List<Map<String,String>> fetchResourcesFromSavedSearch(String keyword,String type,List<String> category){
        
        List<String> categoryIds = new List<String>();
        
        for(MSD_CORE_HEQ_Search_Category__c cat: [SELECT Id,Name FROM MSD_CORE_HEQ_Search_Category__c WHERE Name =: category]){
            categoryIds.add(cat.Id);
        }
        
        return fetchResources(keyword,type,categoryIds,null,null);
    }
    
    // @AuraEnabled
    // // public static List<Map<String,String>> fetchResources(String keyword, String type, List<String> category, String categoryName){
    // public static List<Map<String,String>> fetchResources(String keyword, String type, List<String> category, List<String> categoryName, String categoryvalue){
        
    //     System.debug('categoryName>>'+categoryName);
    //     System.debug('category>>'+category);
    //     System.debug('keyword>>'+keyword);
    //     System.debug('type>>'+type);
        
    //     String profileName = [SELECT Id,Name FROM Profile WHERE Id =: UserInfo.getProfileId()].Name;
    //     // String profileName = MSD_CORE_HEQ_AEProfile;
        
    //     List<ContentDocumentLink> contentDocumentLinkList = new List<ContentDocumentLink>();
        
    //     Set<Id> contentDocumentIdList = new Set<Id>();
        
    //     if(profileName == LABEL.MSD_CORE_HEQ_CustomerProfile){
    //         String AccountId = [SELECT Id,AccountId FROM User WHERE Id=: UserInfo.getUserId()].AccountId;
            
    //         contentDocumentLinkList = [SELECT Id, ContentDocumentId, LinkedEntityId, ShareType, Visibility FROM ContentDocumentLink WHERE LinkedEntityId =: AccountId];
    //         for(ContentDocumentLink cdl: contentDocumentLinkList){
    //             contentDocumentIdList.add(cdl.ContentDocumentId);
    //         }
    //     }else {
    //         for(contentversion cd: [Select id, ContentDocumentId from ContentVersion where IsMajorVersion = true AND IsLatest = true AND MSD_CORE_Status__c = 'Approved for Distribution' AND MSD_CORE_Is_Active__c = true]){
    //             contentDocumentIdList.add(cd.ContentDocumentId);
    //         }
    //     }
        
    //     List<ContentVersion> contentVersionList = new List<ContentVersion>();
    //     List<Map<String,String>> returnData = new List<Map<String,String>>();
        
    //     System.debug('type->'+type);
        
    //     if(!contentDocumentIdList.isEmpty() && type != null){
    //         String fields = 'Id, Description, Title, ContentDocumentId, MSD_CORE_S3_Source_Path__c, FileType, MSD_CORE_Is_Thumbnail__c, MSD_CORE_HEQ_URL__c, MSD_CORE_Is_Active__c, MSD_CORE_Therapeutic_Area__c, MSD_CORE_Topic__c, MSD_CORE_Video_Resource__c, MSD_CORE_Expiration_Date__c, LastModifiedDate, MSD_CORE_Resource_Code__c, MSD_CORE_Fulfillment_Method__c, CreatedDate, MSD_CORE_New_Item__c, MSD_CORE_HEQ_Content_Type__c, MSD_CORE_HEQ_Is_Custom_Thumbnail__c';
            
    //         String query = '';
    //         List<ContentDocumentLink> cdlink = new List<ContentDocumentLink>();
    //         List<Id> categoryIdList = new List<Id>();
    //         List<String> typeresource = new List<String>{'Static', 'External link', 'Customizable', 'Video', 'Business review summary', 'Artbank', 'Slides', 'NIA Report'};
    //             if ((category != null && !category.isEmpty()) || (categoryName != null && !categoryName.isEmpty()) || (categoryvalue != null)) {
    //                 if (categoryName != null && !categoryName.isEmpty()) {
    //                     if (categoryName.size()>0) {
    //                         for(String sr: categoryName) {
    //                             // List<MSD_CORE_HEQ_Search_Category__c> catRec = [ SELECT Id, Name FROM MSD_CORE_HEQ_Search_Category__c WHERE Name =: sr LIMIT 1];           
    //                             List<MSD_CORE_HEQ_Search_Category__c> catRec = [ SELECT Id, Name FROM MSD_CORE_HEQ_Search_Category__c WHERE Id =: sr LIMIT 1];           
    //                             if (catRec.size()>0) {
    //                                 categoryIdList.add(catRec[0].Id);
    //                             }
    //                         }
    //                     }
    //                 } else if(categoryvalue != null && categoryvalue != ''){
    //                     List<MSD_CORE_HEQ_Search_Category__c> catRec = [ SELECT Id, Name FROM MSD_CORE_HEQ_Search_Category__c WHERE Name =: categoryvalue LIMIT 1];           
    //                     if (catRec.size()>0) {
    //                         categoryIdList.add(catRec[0].Id);
    //                     }
    //                 } else {
    //                     for (String cat : category) {
    //                         System.debug('categorycategory>>'+cat);
    //                         categoryIdList.add(cat);
    //                     }
    //                 }
    //                 cdlink = [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId =:categoryIdList AND ContentDocumentId =:contentDocumentIdList]; 
    //                 List<Id> cdIdlist = new List<Id>();
    //                 for(ContentDocumentLink cd : cdlink){
    //                     cdIdlist.add(cd.ContentDocumentId);
    //                 }
    //                 /*if(type == 'Business review summary') {
    //                     query = 'SELECT '+fields+' FROM ContentVersion WHERE ContentDocumentId =: cdIdlist AND MSD_CORE_Is_Active__c = true AND MSD_CORE_Status__c = \'Approved for Distribution\' AND MSD_CORE_Is_Thumbnail__c = false  AND MSD_CORE_HEQ_Content_Type__c = \'Business review summary\'  AND IsMajorVersion = TRUE AND IsLatest  = TRUE order by MSD_CORE_Expiration_Date__c asc';
    //                 } else {
    //                     query = 'SELECT '+fields+' FROM ContentVersion WHERE ContentDocumentId =: cdIdlist AND MSD_CORE_Is_Active__c = true AND MSD_CORE_Status__c = \'Approved for Distribution\' AND MSD_CORE_Is_Thumbnail__c = false  AND MSD_CORE_HEQ_Content_Type__c =: typeresource AND IsMajorVersion = TRUE AND IsLatest  = TRUE';
    //                 }*/
    //                 query = 'SELECT '+fields+' FROM ContentVersion WHERE ContentDocumentId =: cdIdlist AND MSD_CORE_Is_Active__c = true AND MSD_CORE_Status__c = \'Approved for Distribution\' AND MSD_CORE_Is_Thumbnail__c = false  AND MSD_CORE_HEQ_Content_Type__c =: typeresource AND IsMajorVersion = TRUE AND IsLatest  = TRUE';
    //                 contentVersionList = Database.query(query);
    //                 System.debug('contentVersionList>>'+contentVersionList.size());
                    
    //                 List<Id> cvallids = new List<Id>();
    //                 for (ContentVersion cv : contentVersionList) {
    //                     cvallids.add(cv.Id);
    //                 }
                    
    //                 if (contentVersionList.size() > 0 && keyword != null && keyword != '') {
    //                     keyword = keyword.replace('[', '').replace(']', '');
    //                     System.debug('keyword>>>'+keyword);
    //                     String[] keywordlist = keyword.split(',');
    //                     System.debug('keywordlist>>'+keywordlist);
                        
    //                     String[] searchFields;
    //                     if (LABEL.MSD_CORE_HEQ_SearchFields.contains(',')) {
    //                         searchFields = LABEL.MSD_CORE_HEQ_SearchFields.split(',');
    //                     }
                        
    //                     System.debug('searchFields>><>'+searchFields);
                        
    //                     Set<Id> cvids = new Set<Id>();
    //                     for (String key : keywordlist) {
    //                         if (key != null) {
    //                             System.debug('key>>'+key);
    //                             String dynamicConditions = '';
                                
    //                             for (String field : searchFields) {
    //                                 if (field != null) {
    //                                     if (dynamicConditions != '') {
    //                                         dynamicConditions += ' OR ';
    //                                     }
    //                                     dynamicConditions += field + ' LIKE \'%' + key.trim() + '%\'';
    //                                 }
    //                             }
    //                             System.debug('dynamicConditions>>'+dynamicConditions);
    //                             if (dynamicConditions != '') {
    //                                 System.debug('cvids>>'+cvids);
    //                                 System.debug('cvids>>'+cvids.size());
    //                                 if (cvids.size()>0) {
    //                                     System.debug('!)@IFFF');
    //                                     contentVersionList = Database.query('SELECT ' + fields + ' FROM ContentVersion WHERE Id =: cvids  AND IsMajorVersion = TRUE AND IsLatest  = TRUE AND (' + dynamicConditions  +')');
    //                                 } 
    //                                 else {
    //                                     contentVersionList = Database.query('SELECT ' + fields + ' FROM ContentVersion WHERE Id =: cvallids AND IsMajorVersion = TRUE AND IsLatest  = TRUE AND (' + dynamicConditions  +' )');
    //                                 }
    //                                 System.debug('contentVersionQuery>>'+contentVersionList);
    //                                 System.debug('contentVersionList>>'+contentVersionList.size());
    //                                 if (contentVersionList.size()>0) {
    //                                     cvids =  new Set<Id>();
    //                                     for(ContentVersion cvv : contentVersionList) {
    //                                         cvids.add(cvv.Id);
    //                                     }
    //                                 }
    //                             }
    //                         }
    //                     }
    //                 }
    //                 System.debug('Filtered contentVersionList>>' + contentVersionList.size());
    //             } else {
    //                 System.debug('Else Not Category');
    //                 /*if(type == 'Business review summary'){
    //                     query = 'SELECT '+fields+' FROM ContentVersion WHERE ContentDocumentId =: contentDocumentIdList AND IsMajorVersion = TRUE AND IsLatest  = TRUE AND MSD_CORE_Is_Active__c = true AND MSD_CORE_Status__c = \'Approved for Distribution\' AND MSD_CORE_Is_Thumbnail__c = false AND MSD_CORE_HEQ_Content_Type__c = \'Business review summary\'';
    //                 } else if( type == 'recently added materials') {
    //                     query = 'SELECT '+fields+' FROM ContentVersion WHERE ContentDocumentId =: contentDocumentIdList AND IsMajorVersion = TRUE AND IsLatest  = TRUE AND MSD_CORE_Is_Active__c = true AND MSD_CORE_Status__c = \'Approved for Distribution\' AND MSD_CORE_Is_Thumbnail__c = false AND MSD_CORE_HEQ_Content_Type__c = : typeresource order by createddate desc NULLS LAST ';
    //                 } else if(type == 'expiring soon') {
    //                     query = 'SELECT '+fields+' FROM ContentVersion WHERE ContentDocumentId =: contentDocumentIdList AND IsMajorVersion = TRUE AND IsLatest  = TRUE AND MSD_CORE_Is_Active__c = true AND MSD_CORE_Status__c = \'Approved for Distribution\' AND MSD_CORE_Is_Thumbnail__c = false AND MSD_CORE_HEQ_Content_Type__c = : typeresource order by MSD_CORE_Expiration_Date__c asc NULLS LAST ';
    //                 } else {
    //                     query = 'SELECT '+fields+' FROM ContentVersion WHERE ContentDocumentId =: contentDocumentIdList AND IsMajorVersion = TRUE AND IsLatest  = TRUE AND MSD_CORE_Is_Active__c = true AND MSD_CORE_Status__c = \'Approved for Distribution\' AND MSD_CORE_Is_Thumbnail__c = false AND MSD_CORE_HEQ_Content_Type__c =: typeresource';
    //                 }*/

    //                 query = 'SELECT ' + fields + ' FROM ContentVersion WHERE IsMajorVersion = TRUE AND IsLatest = TRUE AND MSD_CORE_Is_Active__c = true AND MSD_CORE_Status__c = \'Approved for Distribution\' AND MSD_CORE_Is_Thumbnail__c = false';

    //                 if(profileName == LABEL.MSD_CORE_HEQ_CustomerProfile){
    //                     query += ' AND ContentDocumentId = :contentDocumentIdList';
    //                 }

    //                 if (type == 'Business review summary') {
    //                     query += ' AND MSD_CORE_HEQ_Content_Type__c = \'Business review summary\'';
    //                 } else if (type == 'Slides') {
    //                     query += ' AND MSD_CORE_HEQ_Content_Type__c = \'Slides\'';
    //                 } else if (type == 'NIA Report') {
    //                     query += ' MSD_CORE_HEQ_Content_Type__c = \'NIA Report\'';
    //                 } else if (type == 'recently added materials') {
    //                     query += ' AND MSD_CORE_HEQ_Content_Type__c = :typeresource ORDER BY CreatedDate DESC NULLS LAST';
    //                 } else if (type == 'expiring soon') {
    //                     query += ' AND MSD_CORE_HEQ_Content_Type__c = :typeresource ORDER BY MSD_CORE_Expiration_Date__c ASC NULLS LAST';
    //                 } else {
    //                     query += ' AND MSD_CORE_HEQ_Content_Type__c = :typeresource';
    //                 }

    //                 System.debug('### query '+query);
    //                 contentVersionList = Database.query(query);
    //                 System.debug('contentVersionList>>'+contentVersionList.size());
                    
    //                 List<Id> cvallids = new List<Id>();
    //                 for (ContentVersion cv : contentVersionList) {
    //                     cvallids.add(cv.Id);
    //                 }
                    
    //                 if (contentVersionList.size() > 0 && keyword != null && keyword != '') {
    //                     keyword = keyword.replace('[', '').replace(']', '');
    //                     String[] keywordlist = keyword.split(',');
                        
    //                     String[] searchFields;
    //                     if (LABEL.MSD_CORE_HEQ_SearchFields.contains(',')) {
    //                         searchFields = LABEL.MSD_CORE_HEQ_SearchFields.split(',');
    //                     }
                        
    //                     Set<Id> cvids = new Set<Id>();
    //                     for (String key : keywordlist) {
    //                         if (key != null) {
    //                             String dynamicConditions = '';
                                
    //                             for (String field : searchFields) {
    //                                 if (field != null) {
    //                                     if (dynamicConditions != '') {
    //                                         dynamicConditions += ' OR ';
    //                                     }
    //                                     dynamicConditions += field + ' LIKE \'%' + key.trim() + '%\'';
    //                                 }
    //                             }
    //                             System.debug('dynamicConditions>>'+dynamicConditions);
    //                             if (dynamicConditions != '') {
    //                                 System.debug('cvids>>'+cvids);
    //                                 System.debug('cvids>>'+cvids.size());
    //                                 if (cvids.size()>0) {
    //                                     contentVersionList = Database.query('SELECT ' + fields + ' FROM ContentVersion WHERE Id =: cvids AND IsMajorVersion = TRUE AND IsLatest  = TRUE AND (' + dynamicConditions  +')');
    //                                 } 
    //                                 else {
    //                                     contentVersionList = Database.query('SELECT ' + fields + ' FROM ContentVersion WHERE Id =: cvallids AND IsMajorVersion = TRUE AND IsLatest  = TRUE AND (' + dynamicConditions  +' )');
    //                                 }
    //                                 System.debug('contentVersionQuery>>'+contentVersionList);
    //                                 System.debug('contentVersionList>>'+contentVersionList.size());
    //                                 if (contentVersionList.size()>0) {
    //                                     cvids =  new Set<Id>();
    //                                     for(ContentVersion cvv : contentVersionList) {
    //                                         cvids.add(cvv.Id);
    //                                     }
    //                                 }
    //                             }
    //                         }
    //                     }
    //                 }
                    
    //                 System.debug('Filtered contentVersionList>>' + contentVersionList.size());
    //             }
            
    //         for(ContentVersion cd: contentVersionList){
    //             Map<String, String> recordMap = new Map<String, String>();
    //             for (String field : fields.split(',')) {
    //                 field = field.trim();
    //                 recordMap.put(field, String.valueOf(cd.get(field)));
    //             }
    //             returnData.add(recordMap);
    //         }
    //         // returnData = MSD_CORE_HEQ_ContentVersionController.updateBookmarkedStatus(UserInfo.getUserId(), returnData);
    //     }
        
    //     return returnData;
    // }

    // Clone For Testing new requirement
    @AuraEnabled
    public static List<Map<String,String>> fetchResources(String keyword, String type, List<String> category, List<String> categoryName, String categoryvalue){
        
        System.debug('categoryName>>'+categoryName);
        System.debug('Selected category from checkbox>>'+category);
        System.debug('categoryvalue>>'+categoryvalue);
        System.debug('keyword>>'+keyword);
        System.debug('type>>'+type);
        
        String profileName = [SELECT Id,Name FROM Profile WHERE Id =: UserInfo.getProfileId()].Name;
        // String profileName = MSD_CORE_HEQ_AEProfile;
        
        List<ContentDocumentLink> contentDocumentLinkList = new List<ContentDocumentLink>();
        
        Set<Id> contentDocumentIdList = new Set<Id>();
        
        if(profileName == LABEL.MSD_CORE_HEQ_CustomerProfile){
            String AccountId = [SELECT Id,AccountId FROM User WHERE Id=: UserInfo.getUserId()].AccountId;
            
            contentDocumentLinkList = [SELECT Id, ContentDocumentId, LinkedEntityId, ShareType, Visibility FROM ContentDocumentLink WHERE LinkedEntityId =: AccountId];
            for(ContentDocumentLink cdl: contentDocumentLinkList){
                contentDocumentIdList.add(cdl.ContentDocumentId);
            }
        }else {
            for(contentversion cd: [Select id, ContentDocumentId from ContentVersion where IsMajorVersion = true AND IsLatest = true AND MSD_CORE_Status__c = 'Approved for Distribution' AND MSD_CORE_Is_Active__c = true]){
                contentDocumentIdList.add(cd.ContentDocumentId);
            }
        }
        
        List<ContentVersion> contentVersionList = new List<ContentVersion>();
        List<Map<String,String>> returnData = new List<Map<String,String>>();
        
        System.debug('type->'+type);
        
        if(!contentDocumentIdList.isEmpty() && type != null){
            String fields = 'Id, Description, Title, ContentDocumentId, MSD_CORE_S3_Source_Path__c, FileType, MSD_CORE_Is_Thumbnail__c, MSD_CORE_HEQ_URL__c, MSD_CORE_Is_Active__c, MSD_CORE_Therapeutic_Area__c, MSD_CORE_Topic__c, MSD_CORE_Video_Resource__c, MSD_CORE_Expiration_Date__c, LastModifiedDate, MSD_CORE_Resource_Code__c, MSD_CORE_Fulfillment_Method__c, CreatedDate, MSD_CORE_New_Item__c, MSD_CORE_HEQ_Content_Type__c, MSD_CORE_HEQ_Is_Custom_Thumbnail__c';
            
            String query = '';
            List<ContentDocumentLink> cdlink = new List<ContentDocumentLink>();
            List<Id> categoryIdList = new List<Id>();

            String dynamicQuery = '';

            List<String> typeresource = new List<String>{'Static', 'External link', 'Customizable', 'Video', 'Business review summary', 'Artbank', 'Slides', 'NIA Report'};
            
                if ((category != null && !category.isEmpty()) || (categoryName != null && !categoryName.isEmpty()) || (categoryvalue != null)) {
                    Map<String, List<String>> fieldValueMap = new Map<String, List<String>>();

                    if (categoryName != null && !categoryName.isEmpty()) {
                        for (String sr : categoryName) {
                            List<MSD_CORE_HEQ_Search_Category__c> catRec = [SELECT Id, Name, MSD_CORE_Field_Api_Name__c FROM MSD_CORE_HEQ_Search_Category__c WHERE Id =: sr LIMIT 1];           
                            if (!catRec.isEmpty()) {
                                String fieldName = catRec[0].MSD_CORE_Field_Api_Name__c;
                                String value = catRec[0].Name;

                                if (!fieldValueMap.containsKey(fieldName)) {
                                    fieldValueMap.put(fieldName, new List<String>());
                                }
                                fieldValueMap.get(fieldName).add(value);
                            }
                        }
                    } else if (categoryvalue != null && categoryvalue != '') {
                        List<MSD_CORE_HEQ_Search_Category__c> catRec = [SELECT Id, Name, MSD_CORE_Field_Api_Name__c FROM MSD_CORE_HEQ_Search_Category__c WHERE Name =: categoryvalue LIMIT 1];
                        if (!catRec.isEmpty()) {
                            String fieldName = catRec[0].MSD_CORE_Field_Api_Name__c;
                            String value = catRec[0].Name;

                            if (!fieldValueMap.containsKey(fieldName)) {
                                fieldValueMap.put(fieldName, new List<String>());
                            }
                            fieldValueMap.get(fieldName).add(value);
                        }
                    } else {
                        for (String cat : category) {
                            List<MSD_CORE_HEQ_Search_Category__c> catRec = [SELECT Id, Name, MSD_CORE_Field_Api_Name__c FROM MSD_CORE_HEQ_Search_Category__c WHERE Id =: cat LIMIT 1];
                            if (!catRec.isEmpty()) {
                                String fieldName = catRec[0].MSD_CORE_Field_Api_Name__c;
                                String value = catRec[0].Name;

                                if (!fieldValueMap.containsKey(fieldName)) {
                                    fieldValueMap.put(fieldName, new List<String>());
                                }
                                fieldValueMap.get(fieldName).add(value);
                            }
                        }
                    }

                    dynamicQuery = buildGroupedConditions(fieldValueMap);

                    
                    System.debug('dynamicQuery>>>>>'+dynamicQuery);

                    query = 'SELECT '+fields+' FROM ContentVersion WHERE ContentDocumentId =:contentDocumentIdList AND MSD_CORE_Is_Active__c = true AND MSD_CORE_Status__c = \'Approved for Distribution\' AND MSD_CORE_Is_Thumbnail__c = false  AND MSD_CORE_HEQ_Content_Type__c =: typeresource AND IsMajorVersion = TRUE AND IsLatest  = TRUE ' + dynamicQuery;
                    System.debug('query >>>>'+query);
                    contentVersionList = Database.query(query);
                    System.debug('contentVersionList>>'+contentVersionList.size());
                    
                    List<Id> cvallids = new List<Id>();
                    for (ContentVersion cv : contentVersionList) {
                        cvallids.add(cv.Id);
                    }
                    
                    if (contentVersionList.size() > 0 && keyword != null && keyword != '') {
                        keyword = keyword.replace('[', '').replace(']', '');
                        System.debug('keyword>>>'+keyword);
                        String[] keywordlist = keyword.split(',');
                        System.debug('keywordlist>>'+keywordlist);
                        
                        String[] searchFields;
                        if (LABEL.MSD_CORE_HEQ_SearchFields.contains(',')) {
                            searchFields = LABEL.MSD_CORE_HEQ_SearchFields.split(',');
                        }
                        
                        System.debug('searchFields>><>'+searchFields);
                        
                        Set<Id> cvids = new Set<Id>();
                        for (String key : keywordlist) {
                            if (key != null) {
                                System.debug('key>>'+key);
                                String dynamicConditions = '';
                                
                                for (String field : searchFields) {
                                    if (field != null) {
                                        if (dynamicConditions != '') {
                                            dynamicConditions += ' OR ';
                                        }
                                        dynamicConditions += field + ' LIKE \'%' + key.trim() + '%\'';
                                    }
                                }
                                System.debug('dynamicConditions>>'+dynamicConditions);
                                if (dynamicConditions != '') {
                                    System.debug('cvids>>'+cvids);
                                    System.debug('cvids>>'+cvids.size());
                                    if (cvids.size()>0) {
                                        System.debug('!)@IFFF');
                                        contentVersionList = Database.query('SELECT ' + fields + ' FROM ContentVersion WHERE Id =: cvids  AND IsMajorVersion = TRUE AND IsLatest  = TRUE AND (' + dynamicConditions  +')');
                                    } 
                                    else {
                                        contentVersionList = Database.query('SELECT ' + fields + ' FROM ContentVersion WHERE Id =: cvallids AND IsMajorVersion = TRUE AND IsLatest  = TRUE AND (' + dynamicConditions  +' )');
                                    }
                                    System.debug('contentVersionQuery>>'+contentVersionList);
                                    System.debug('contentVersionList>>'+contentVersionList.size());
                                    if (contentVersionList.size()>0) {
                                        cvids =  new Set<Id>();
                                        for(ContentVersion cvv : contentVersionList) {
                                            cvids.add(cvv.Id);
                                        }
                                    }
                                }
                            }
                        }
                    }
                    System.debug('Filtered contentVersionList>>' + contentVersionList.size());
                } else {
                    System.debug('Else Not Category');
                    /*if(type == 'Business review summary'){
                        query = 'SELECT '+fields+' FROM ContentVersion WHERE ContentDocumentId =: contentDocumentIdList AND IsMajorVersion = TRUE AND IsLatest  = TRUE AND MSD_CORE_Is_Active__c = true AND MSD_CORE_Status__c = \'Approved for Distribution\' AND MSD_CORE_Is_Thumbnail__c = false AND MSD_CORE_HEQ_Content_Type__c = \'Business review summary\'';
                    } else if( type == 'recently added materials') {
                        query = 'SELECT '+fields+' FROM ContentVersion WHERE ContentDocumentId =: contentDocumentIdList AND IsMajorVersion = TRUE AND IsLatest  = TRUE AND MSD_CORE_Is_Active__c = true AND MSD_CORE_Status__c = \'Approved for Distribution\' AND MSD_CORE_Is_Thumbnail__c = false AND MSD_CORE_HEQ_Content_Type__c = : typeresource order by createddate desc NULLS LAST ';
                    } else if(type == 'expiring soon') {
                        query = 'SELECT '+fields+' FROM ContentVersion WHERE ContentDocumentId =: contentDocumentIdList AND IsMajorVersion = TRUE AND IsLatest  = TRUE AND MSD_CORE_Is_Active__c = true AND MSD_CORE_Status__c = \'Approved for Distribution\' AND MSD_CORE_Is_Thumbnail__c = false AND MSD_CORE_HEQ_Content_Type__c = : typeresource order by MSD_CORE_Expiration_Date__c asc NULLS LAST ';
                    } else {
                        query = 'SELECT '+fields+' FROM ContentVersion WHERE ContentDocumentId =: contentDocumentIdList AND IsMajorVersion = TRUE AND IsLatest  = TRUE AND MSD_CORE_Is_Active__c = true AND MSD_CORE_Status__c = \'Approved for Distribution\' AND MSD_CORE_Is_Thumbnail__c = false AND MSD_CORE_HEQ_Content_Type__c =: typeresource';
                    }*/

                    query = 'SELECT ' + fields + ' FROM ContentVersion WHERE IsMajorVersion = TRUE AND IsLatest = TRUE AND MSD_CORE_Is_Active__c = true AND MSD_CORE_Status__c = \'Approved for Distribution\' AND MSD_CORE_Is_Thumbnail__c = false';

                    if(profileName == LABEL.MSD_CORE_HEQ_CustomerProfile){
                        query += ' AND ContentDocumentId = :contentDocumentIdList';
                    }

                    if (type == 'Business review summary') {
                        query += ' AND MSD_CORE_HEQ_Content_Type__c = \'Business review summary\'';
                    } else if (type == 'Slides') {
                        query += ' AND MSD_CORE_HEQ_Content_Type__c = \'Slides\'';
                    } else if (type == 'NIA Report') {
                        query += ' MSD_CORE_HEQ_Content_Type__c = \'NIA Report\'';
                    } else if (type == 'recently added materials') {
                        query += ' AND MSD_CORE_HEQ_Content_Type__c = :typeresource ORDER BY CreatedDate DESC NULLS LAST';
                    } else if (type == 'expiring soon') {
                        query += ' AND MSD_CORE_HEQ_Content_Type__c = :typeresource ORDER BY MSD_CORE_Expiration_Date__c ASC NULLS LAST';
                    } else {
                        query += ' AND MSD_CORE_HEQ_Content_Type__c = :typeresource';
                    }

                    System.debug('### query '+query);
                    contentVersionList = Database.query(query);
                    System.debug('contentVersionList>>'+contentVersionList.size());
                    
                    List<Id> cvallids = new List<Id>();
                    for (ContentVersion cv : contentVersionList) {
                        cvallids.add(cv.Id);
                    }
                    
                    if (contentVersionList.size() > 0 && keyword != null && keyword != '') {
                        keyword = keyword.replace('[', '').replace(']', '');
                        String[] keywordlist = keyword.split(',');
                        
                        String[] searchFields;
                        if (LABEL.MSD_CORE_HEQ_SearchFields.contains(',')) {
                            searchFields = LABEL.MSD_CORE_HEQ_SearchFields.split(',');
                        }
                        
                        Set<Id> cvids = new Set<Id>();
                        for (String key : keywordlist) {
                            if (key != null) {
                                String dynamicConditions = '';
                                
                                for (String field : searchFields) {
                                    if (field != null) {
                                        if (dynamicConditions != '') {
                                            dynamicConditions += ' OR ';
                                        }
                                        dynamicConditions += field + ' LIKE \'%' + key.trim() + '%\'';
                                    }
                                }
                                System.debug('dynamicConditions>>'+dynamicConditions);
                                if (dynamicConditions != '') {
                                    System.debug('cvids>>'+cvids);
                                    System.debug('cvids>>'+cvids.size());
                                    if (cvids.size()>0) {
                                        contentVersionList = Database.query('SELECT ' + fields + ' FROM ContentVersion WHERE Id =: cvids AND IsMajorVersion = TRUE AND IsLatest  = TRUE AND (' + dynamicConditions  +')');
                                    } 
                                    else {
                                        contentVersionList = Database.query('SELECT ' + fields + ' FROM ContentVersion WHERE Id =: cvallids AND IsMajorVersion = TRUE AND IsLatest  = TRUE AND (' + dynamicConditions  +' )');
                                    }
                                    System.debug('contentVersionQuery>>'+contentVersionList);
                                    System.debug('contentVersionList>>'+contentVersionList.size());
                                    if (contentVersionList.size()>0) {
                                        cvids =  new Set<Id>();
                                        for(ContentVersion cvv : contentVersionList) {
                                            cvids.add(cvv.Id);
                                        }
                                    }
                                }
                            }
                        }
                    }
                    
                    System.debug('Filtered contentVersionList>>' + contentVersionList.size());
                }
            
            for(ContentVersion cd: contentVersionList){
                Map<String, String> recordMap = new Map<String, String>();
                for (String field : fields.split(',')) {
                    field = field.trim();
                    recordMap.put(field, String.valueOf(cd.get(field)));
                }
                returnData.add(recordMap);
            }
            // returnData = MSD_CORE_HEQ_ContentVersionController.updateBookmarkedStatus(UserInfo.getUserId(), returnData);
        }
        
        return returnData;
    }


    public static String buildGroupedConditions(Map<String, List<String>> fieldValueMap) {
        String objectName = 'ContentVersion';
        String dynamicQuery = '';

        Schema.DescribeSObjectResult objDescribe = Schema.getGlobalDescribe().get(objectName).getDescribe();
        Map<String, Schema.SObjectField> fieldsMap = objDescribe.fields.getMap();

        for (String fieldApiName : fieldValueMap.keySet()) {
            List<String> values = fieldValueMap.get(fieldApiName);
            if (!fieldsMap.containsKey(fieldApiName)) {
                continue;
            }

            Schema.DescribeFieldResult fieldDesc = fieldsMap.get(fieldApiName).getDescribe();
            Schema.DisplayType fieldType = fieldDesc.getType();

            List<String> conditions = new List<String>();

            for (String value : values) {
                if (fieldType == Schema.DisplayType.MultiPicklist) {
                    conditions.add( fieldApiName +' INCLUDES(\'' + value + '\')');
                } else {
                    conditions.add(fieldApiName + ' = \'' + value + '\'');
                }
            }

            if (!conditions.isEmpty()) {
                dynamicQuery += ' AND (' + String.join(conditions, ' OR ') + ')';
            }
        }

        return dynamicQuery;
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Map<String, String>> getTimezoneOptions() {
        List<Map<String, String>> timezoneOptions = new List<Map<String, String>>();
        
        timezoneOptions.add(new Map<String, String>{'label' => 'America/New_York', 'value' => 'America/New_York'});
        timezoneOptions.add(new Map<String, String>{'label' => 'America/Chicago', 'value' => 'America/Chicago'});
        timezoneOptions.add(new Map<String, String>{'label' => 'America/Denver', 'value' => 'America/Denver'});
        timezoneOptions.add(new Map<String, String>{'label' => 'America/Los_Angeles', 'value' => 'America/Los_Angeles'});
        
        return timezoneOptions;
    }
    
    @AuraEnabled
    public static void updateUserTimezone(String userId, String timezone) {
        User userToUpdate = [SELECT Id, TimeZoneSidKey FROM User WHERE Id = :userId LIMIT 1];
        userToUpdate.TimeZoneSidKey = timezone;
        update userToUpdate;
    }
    
    @AuraEnabled
    public static List<Map<String, String>> getLanguageOptions() {
        List<Map<String, String>> languageOptions = new List<Map<String, String>>();
        
        
        languageOptions.add(new Map<String, String>{'label' => 'English', 'value' => 'en_US'});
        languageOptions.add(new Map<String, String>{'label' => 'Spanish', 'value' => 'es'});
        
        return languageOptions;
    }
    
    @AuraEnabled
    public static void updateUserLanguage(Id userId, String language) {
        User user = [SELECT Id, LanguageLocaleKey FROM User WHERE Id = :userId LIMIT 1];
        user.LanguageLocaleKey = language;
        update user;
    }
    
    @AuraEnabled
    public static void logUserActivity(String keyword, Integer recReturned) {
        List<User> lstofUsers = [Select Id, AccountId FROM USER Where Id =: UserInfo.getUserId()];
        if(lstofUsers.size()>0) {
            MSD_CORE_HEQ_ReportingDataModelHelper.createUnSavedSearchCriteria(keyword, recReturned, lstofUsers[0].AccountId);
        }        
    }
    
    // @AuraEnabled
    // public static Decimal getCartCount() {
    
    //     Decimal cartCount = 0;
    //     List<MSD_CORE_HEQ_Cart__c> cartlist = [SELECT Id, MSD_CORE_Quantity__c FROM MSD_CORE_HEQ_Cart__c WHERE MSD_CORE_Cart_Owner__c = :UserInfo.getUserId()];
    //     if (cartlist.size()>0) {
    //         for (MSD_CORE_HEQ_Cart__c cart : cartlist) {
    //             cartCount += cart.MSD_CORE_Quantity__c;
    //         }
    //     } 
    //     return cartCount;
    // }
    
    @AuraEnabled
    public static Decimal getCartCount() {
        
        Decimal cartCount = 0;
        
        /* Fetch cart items for the current user with necessary fields */
        List<MSD_CORE_HEQ_Cart__c> cartlist = [SELECT Id, MSD_CORE_Quantity__c, MSD_CORE_Resource_Id__c FROM MSD_CORE_HEQ_Cart__c WHERE MSD_CORE_Cart_Owner__c = :UserInfo.getUserId() AND MSD_CORE_Resource_Id__c != null];
        
        if (!cartlist.isEmpty()) {
            
            /* Collect ResourceIds from cart items */
            Set<Id> resourceIds = new Set<Id>();
            for (MSD_CORE_HEQ_Cart__c cart : cartlist) {
                resourceIds.add(cart.MSD_CORE_Resource_Id__c);
            }
            
            /* ContentDocumentIds for the given resources (ContentVersion) */
            Map<Id, Id> resourceToDocumentMap = new Map<Id, Id>();
            for (ContentVersion cv : [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id IN :resourceIds AND IsDeleted = FALSE AND MSD_CORE_Is_Active__c = true AND IsMajorVersion = TRUE AND IsLatest  = TRUE AND MSD_CORE_Status__c IN ('Approved for Distribution', 'Completed')]) {
                resourceToDocumentMap.put(cv.Id, cv.ContentDocumentId);
            }
            
            /* Fetch the ContentDocumentLinks for the current user */
            /*Set<Id> accessibleContentDocumentIds = new Set<Id>();
            for (ContentDocumentLink cdl : [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :UserInfo.getUserId() AND ContentDocumentId IN :resourceToDocumentMap.values()]) {
                accessibleContentDocumentIds.add(cdl.ContentDocumentId);
            }*/
            
            /* Count only the cart items with accessible resources */
            for (MSD_CORE_HEQ_Cart__c cart : cartlist) {
                Id contentDocId = resourceToDocumentMap.get(cart.MSD_CORE_Resource_Id__c);
                // if (contentDocId != null && accessibleContentDocumentIds.contains(contentDocId)) {
                if (contentDocId != null) {
                    cartCount += cart.MSD_CORE_Quantity__c;
                }
            }
        } 
        
        return cartCount;
    }
    
    @AuraEnabled
    public static Boolean checkIfCustomerAEAllowed() {
        Boolean isUserAccessAllowed = false;
        Id userId = UserInfo.getUserId();
        
        List<User> lstOfUsers = new List<User>();
        lstOfUsers = [SELECT Id, Profile.Name FROM User WHERE Id = :userId];
        
        // Check if the list is not empty and assign the user
        User currentUser = (lstOfUsers.size() > 0) ? lstOfUsers[0] : null;
        
        if (currentUser.Profile.Name == (System.Label.MSD_CORE_HEQ_CustomerProfile)) {
            isUserAccessAllowed = true;
        } else {
            List<String> lstOfGroupdNames = new List<String>();
            //lstOfGroupdNames.add('MSD_CORE_HEQ_Portal_Merck_Customers');
            lstOfGroupdNames.add('MSD_CORE_HEQ_Portal_Merck_Internal_Users');
            
            List<GroupMember> lstOfPublicGroupUsers = [SELECT id, Group.DeveloperName, UserOrGroup.Name, UserOrGroupId 
                                                       FROM GroupMember
                                                       WHERE UserOrGroupId =:userId AND (Group.DeveloperName IN:lstOfGroupdNames)];
            if(lstOfPublicGroupUsers.size()>0) {
                isUserAccessAllowed = true;
            }        
        }
        return isUserAccessAllowed;
    }
    
    
    
    @AuraEnabled
    public static void createPortalCustomerUsers() {
        String queryString;
        try {
            List<Account> accounts = new List<Account>();
            Set<String> setOfAccountIds = new Set<String>();
            String fileId = (System.Label.MSD_CORE_HEQ_Run_Batch_File_Id);
            Set<String> lstOfAccountIds = new Set<String>();
            Set<String> setOfEmails = new Set<String>();
            Map<Id, Account> mapOfIdAndAccount = new Map<Id, Account>();
            Set<Id> setOfUserIdsCreated = new Set<Id>();
            Set<Id> setOfAccIdsToBeUpdated = new Set<Id>();
            Integer queryLimit  = Integer.valueOf(System.Label.MSD_CORE_HEQ_Run_Batch_Limit);
            
            ContentVersion fileVersion = [SELECT Id, VersionData FROM ContentVersion WHERE Id = :fileId AND IsMajorVersion = TRUE AND IsLatest  = TRUE];
            
            Blob fileBody = fileVersion.VersionData;
            String csvFileBody = fileBody.toString();
            List<String> csvRows = csvFileBody.split('\n');
            for (Integer i = 1; i < csvRows.size(); i++) {
                List<String> csvColumns = csvRows[i].split(',');                
                System.debug('### '+csvColumns[0]);
                setOfAccountIds.add((String.valueOf(csvColumns[0])).trim());            
            }
            queryString = 'SELECT Id, Name, MSD_CORE_HEQ_UserEmail__c, FirstName, LastName FROM Account WHERE IsCustomerPortal = FALSE AND IsPersonAccount = TRUE AND ID IN :setOfAccountIds order by createddate desc limit '+queryLimit;
            System.debug('### '+queryString);
            accounts = Database.query(queryString);
            System.debug('### '+accounts.size());
            
            List<MSD_CORE_HEQ_DIH_Mapping__c> lstOfUserMappingRecord = new List<MSD_CORE_HEQ_DIH_Mapping__c>();           
            
            if (!accounts.isEmpty()) {
                
                for(Account rec : accounts) {
                    lstOfAccountIds.add(rec.Id);
                    mapOfIdAndAccount.put(rec.Id, rec);
                    setOfEmails.add(rec.MSD_CORE_HEQ_UserEmail__c);
                }
                
                Profile userProfile = [SELECT Id FROM Profile WHERE Name = 'HEQ Customer' LIMIT 1];
                List<User> existingUsers = [SELECT Id FROM User WHERE Email IN :setOfEmails AND Profile.Name = 'HEQ Customer' AND IsActive = true LIMIT 1];
                
                for(User rec : existingUsers) {
                    mapOfIdAndAccount.remove(rec.Id);
                }
                
                List<MSD_CORE_HEQ_UserPreference__c> userPreferenceListToBeUpdated = new List<MSD_CORE_HEQ_UserPreference__c>();
                List<MSD_CORE_HEQ_UserPreference__c> userPreferenceList = new List<MSD_CORE_HEQ_UserPreference__c>();
                Map<Id, MSD_CORE_HEQ_UserPreference__c> mapOfUserPrefernce = new Map<Id, MSD_CORE_HEQ_UserPreference__c>();
                
                userPreferenceList = [SELECT Id, MSD_CORE_Account__c 
                                      FROM MSD_CORE_HEQ_UserPreference__c
                                      WHERE MSD_CORE_Account__c IN :lstOfAccountIds
                                      AND MSD_CORE_Is_Active__c = true
                                     ];
                
                for(MSD_CORE_HEQ_UserPreference__c rec : userPreferenceList) {
                    mapOfUserPrefernce.put(rec.MSD_CORE_Account__c, rec);
                }
                
                String userNameStr = '';
                List<Organization> lstOfOrg = new List<Organization>();
                lstOfOrg = [select IsSandbox from Organization];
                if(lstOfOrg.size()>0 && lstOfOrg[0].IsSandbox) {
                    userNameStr = '.sandbox.heqPortal';
                } else {
                    userNameStr = '.heqPortal';
                }
                
                
                for(Account rec : mapOfIdAndAccount.values()) {
                    
                    User newUser = new User();                    
                    String password = MSD_CORE_HEQ_AuthController.generateRandomPassword(10);
                    newUser.Email = rec.MSD_CORE_HEQ_UserEmail__c;
                    newUser.Username = rec.MSD_CORE_HEQ_UserEmail__c+userNameStr+getRandomValue(5);
                    newUser.FirstName = rec.firstName;
                    newUser.LastName = rec.lastName;
                    newUser.CommunityNickname = 'user'+String.valueOf(Datetime.now());
                    newUser.ProfileId = userProfile.Id;
                    
                    /* Create customer user for the given account */
                    Id newUserId = Site.createExternalUser(newUser, rec.Id, password, false);
                    setOfUserIdsCreated.add(newUserId);
                    MSD_CORE_HEQ_DIH_Mapping__c userMappingRecord = new MSD_CORE_HEQ_DIH_Mapping__c();
                    userMappingRecord.Name = rec.firstName + ' ' + rec.lastName;
                    userMappingRecord.MSD_CORE_Username__c = newUser.Username;
                    userMappingRecord.MSD_CORE_Password__c = MSD_CORE_HEQ_AuthController.aesEncryption(password);
                    //userMappingRecord.MSD_CORE_UUID__c = uuid;
                    userMappingRecord.MSD_CORE_User__c = newUserId;
                    lstOfUserMappingRecord.add(userMappingRecord);
                    
                    
                    if(mapOfUserPrefernce.get(rec.Id) != null){
                        MSD_CORE_HEQ_UserPreference__c recToBeupdated = mapOfUserPrefernce.get(rec.Id);
                        recToBeupdated.MSD_CORE_Invited_Date__c = null;
                        recToBeupdated.Unregistered__c = false;
                        userPreferenceListToBeUpdated.add(recToBeupdated);
                        
                    }                    
                }
                
                INSERT lstOfUserMappingRecord;
                UPDATE userPreferenceListToBeUpdated;
            }
            
            
        } catch (Exception e) {
            
            System.debug('User creation failed: '+queryString + e.getMessage() + ' '+e.getStackTraceString());
            throw e;
            
        }
    }
    
    public static String getRandomValue(Integer length) {
        final String chars = '1234567890';
        String randStr = '';
        while (randStr.length() < length) {
            Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
            randStr += chars.substring(idx, idx+1);
        }
        return randStr;
    }
}