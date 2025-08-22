/**
* Component Name:      MSD_CORE_HEQ_CollectionController
* Created By:          Gopi Chintamaneni (Focal CXM)
* Created Date:        7th Aug 2024
* @description:        This controller manages CRUD operations for HEQ collections and the resources within those collections.
* Test Class:          MSD_CORE_HEQ_CollectionControllerTest
*/
  
public without sharing class MSD_CORE_HEQ_CollectionController { 


/**
 * Name: createCollection
 * Description: Used for creating the collection Records
 */
@AuraEnabled
public static String createCollection(String name, String imageUrls, String resourceId) {
    String message;
    try {
        List<MSD_CORE_HEQ_Collection__c> existingCollections = [
            SELECT Id 
            FROM MSD_CORE_HEQ_Collection__c 
            WHERE MSD_CORE_Collection_Name__c = :name and MSD_CORE_Account_Executive__c = :UserInfo.getUserId()
        ];
        
        if (!existingCollections.isEmpty()) {
            message = System.Label.MSD_CORE_Name_already_used;
            return message;
        }
        
        MSD_CORE_HEQ_Collection__c newCollection = new MSD_CORE_HEQ_Collection__c(
            MSD_CORE_Collection_Name__c = name,
            MSD_CORE_Header_Image_Link__c = imageUrls,
            MSD_CORE_Account_Executive__c = UserInfo.getUserId()
        );
        insert newCollection;

        if(resourceId != null) {
            List<ContentVersion> cvlist = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id =: resourceId AND IsMajorVersion = TRUE AND IsLatest  = TRUE ];
            ContentDocumentLink cdlink = new ContentDocumentLink();
            cdlink.LinkedEntityId = newCollection.Id;
            cdlink.ContentDocumentId = cvlist[0].ContentDocumentId;
            insert cdlink;
        }
        
        message = 'Success';
    } catch (DmlException e) {
        return 'DML Error: ' + e.getMessage();
    } catch (Exception e) {
        return 'Unexpected error: ' + e.getMessage();
    }
    
    return message;
}

/**
 * Name: getCollections
 * Description: Used for the get the collection records
 */
@AuraEnabled
public static List<CollectionWrapper> getCollections() {
    
    List<CollectionWrapper> result = new List<CollectionWrapper>();
    try {

        User user = [SELECT Profile.Name, AccountId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        Id accountId = user.AccountId;

        if (user.Profile.Name == System.Label.MSD_CORE_HEQ_CustomerProfile){
            return getCustomerCollections(null);
        }

        if (user.Profile.Name != System.Label.MSD_CORE_HEQ_CustomerProfile) {

            // Query to get collections
            List<MSD_CORE_HEQ_Collection__c> collections = [
                SELECT Id,
                MSD_CORE_Collection_Name__c, 
                MSD_CORE_Header_Image_Link__c, 
                LastModifiedDate
                FROM MSD_CORE_HEQ_Collection__c
                WHERE MSD_CORE_Account_Executive__c = :UserInfo.getUserId() 
                AND MSD_CORE_Status__c = true
            ];
            
            // Create a list to store all collection IDs
            Set<Id> collectionIds = new Set<Id>();
            for (MSD_CORE_HEQ_Collection__c collection : collections) {
                collectionIds.add(collection.Id);
            }
            List<Id> collectioIdslist = new List<Id>(collectionIds);
            Map<Id, List<Id>> collectionToCdlMap = new Map<Id, List<Id>>();
            Map<Id, Id[]> latestFileIdMap = getLatestFileId(collectioIdslist);

            
            List<ContentDocumentLink> allContentLinks = [
                SELECT Id, LinkedEntityId, ContentDocumentId 
                FROM ContentDocumentLink 
                WHERE LinkedEntityId IN :collectionIds
            ];

            List<Id> docsIds = new List<Id>();
            for (ContentDocumentLink cdl : allContentLinks) {
                docsIds.add(cdl.ContentDocumentId);
            }


            Set<Id> validDocumentIds = new Set<Id>();

            List<ContentVersion> cvList = [
                SELECT ContentDocumentId 
                FROM ContentVersion 
                WHERE ContentDocumentId IN :docsIds 
                AND MSD_CORE_Is_Active__c = true AND IsMajorVersion = TRUE AND IsLatest  = TRUE 
                AND (MSD_CORE_Status__c = 'Approved for Distribution' OR MSD_CORE_Status__c = 'Completed')
            ];

            for (ContentVersion cv : cvList) {
                validDocumentIds.add(cv.ContentDocumentId);
            }

            List<ContentDocumentLink> filteredContentLinks = new List<ContentDocumentLink>();
            for (ContentDocumentLink cdl : allContentLinks) {
                if (validDocumentIds.contains(cdl.ContentDocumentId)) {
                    filteredContentLinks.add(cdl);
                }
            }

            for (ContentDocumentLink cdl : filteredContentLinks) {
                if (!collectionToCdlMap.containsKey(cdl.LinkedEntityId)) {
                    collectionToCdlMap.put(cdl.LinkedEntityId, new List<Id>());
                }
                collectionToCdlMap.get(cdl.LinkedEntityId).add(cdl.Id);
            }

            
            // Loop through results and populate CollectionWrapper objects
            for (MSD_CORE_HEQ_Collection__c collection : collections) {
                CollectionWrapper wrapper = new CollectionWrapper();
                wrapper.id = collection.Id;
                wrapper.name = collection.MSD_CORE_Collection_Name__c;
                wrapper.imageUrl = collection.MSD_CORE_Header_Image_Link__c;
                wrapper.createdDate = collection.LastModifiedDate.format('MM/dd/yyyy, hh:mm a');
                wrapper.resourceCount = collectionToCdlMap.containsKey(collection.Id)?collectionToCdlMap.get(collection.Id).size():0;

                Id[] latestIds = latestFileIdMap.get(collection.Id);
                if (latestIds != null && latestIds.size() == 2) {
                    wrapper.latestFileId = latestIds[1];
                }                
                
                Integer sharedCount = [
                    SELECT COUNT()
                    FROM MSD_CORE_HEQ_Customer_Collection__c
                    WHERE MSD_CORE_Collection_Id__c = :collection.Id
                    AND MSD_CORE_isActive__c = true
                ];
                wrapper.sharedCollectionCount = sharedCount;

                result.add(wrapper);
            }
        }
    } catch (Exception e) {
        System.debug('Error in getCollections: ' + e.getMessage());
    }
    return result;
}




/**
 * Name: getCollectionsWithoutResourceCount
 * Description: Used for the get the collection records 
 */
@AuraEnabled
public static List<CollectionWrapper> getCollectionsWithoutResourceCount() {
    List<CollectionWrapper> result = new List<CollectionWrapper>();

    try {
        User user = [SELECT Profile.Name, AccountId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        
        if (user.Profile.Name == System.Label.MSD_CORE_HEQ_CustomerProfile) {
            return getCustomerCollections(null);
        }

        List<MSD_CORE_HEQ_Collection__c> collections = [
            SELECT Id,
                   MSD_CORE_Collection_Name__c,
                   MSD_CORE_Header_Image_Link__c,
                   LastModifiedDate
            FROM MSD_CORE_HEQ_Collection__c
            WHERE MSD_CORE_Account_Executive__c = :UserInfo.getUserId() 
            AND MSD_CORE_Status__c = true
        ];

        Map<Id, Id[]> latestFileIdMap = getLatestFileId(new List<Id>(new Map<Id, MSD_CORE_HEQ_Collection__c>(collections).keySet()));

        for (MSD_CORE_HEQ_Collection__c collection : collections) {
            CollectionWrapper wrapper = new CollectionWrapper();
            wrapper.id = collection.Id;
            wrapper.name = collection.MSD_CORE_Collection_Name__c;
            wrapper.imageUrl = collection.MSD_CORE_Header_Image_Link__c;
            wrapper.createdDate = collection.LastModifiedDate.format('MM/dd/yyyy, hh:mm a');

            Id[] latestIds = latestFileIdMap.get(collection.Id);
            if (latestIds != null && latestIds.size() == 2) {
                wrapper.latestFileId = latestIds[1];
            }

            Integer sharedCount = [
                SELECT COUNT()
                FROM MSD_CORE_HEQ_Customer_Collection__c
                WHERE MSD_CORE_Collection_Id__c = :collection.Id
                AND MSD_CORE_isActive__c = true
            ];
            wrapper.sharedCollectionCount = sharedCount;

            result.add(wrapper);
        }
    } catch (Exception e) {
        System.debug('Error in getCollectionsWithoutResourceCount: ' + e.getMessage());
    }

    return result;
}


@AuraEnabled
public static Map<Id, Integer> getResourceCountsAsync(List<Id> collectionIds) {
    Map<Id, Integer> resourceCountMap = new Map<Id, Integer>();
    try {
        List<ContentDocumentLink> allContentLinks = [
            SELECT Id, LinkedEntityId, ContentDocumentId 
            FROM ContentDocumentLink 
            WHERE LinkedEntityId IN :collectionIds
        ];

        List<Id> docsIds = new List<Id>();
        for (ContentDocumentLink cdl : allContentLinks) {
            docsIds.add(cdl.ContentDocumentId);
        }

        Set<Id> validDocumentIds = new Set<Id>();
        List<ContentVersion> cvList = [
            SELECT ContentDocumentId 
            FROM ContentVersion 
            WHERE ContentDocumentId IN :docsIds 
            AND MSD_CORE_Is_Active__c = true AND IsMajorVersion = TRUE AND IsLatest = TRUE 
            AND (MSD_CORE_Status__c = 'Approved for Distribution' OR MSD_CORE_Status__c = 'Completed')
        ];

        for (ContentVersion cv : cvList) {
            validDocumentIds.add(cv.ContentDocumentId);
        }

        for (ContentDocumentLink cdl : allContentLinks) {
            if (validDocumentIds.contains(cdl.ContentDocumentId)) {
                if (!resourceCountMap.containsKey(cdl.LinkedEntityId)) {
                    resourceCountMap.put(cdl.LinkedEntityId, 0);
                }
                resourceCountMap.put(cdl.LinkedEntityId, resourceCountMap.get(cdl.LinkedEntityId) + 1);
            }
        }

    } catch (Exception e) {
        System.debug('Error in getResourceCountsAsync: ' + e.getMessage());
    }

    return resourceCountMap;
}





/**
 * Name: updateLastaccessedDate
 * Description: Used for the updating the last accessed Date for the customer
 */
@AuraEnabled
public static string updateLastaccessedDate(String collectionId){
    String returnvalue;
    try {
        List<User> userlist = [SELECT Profile.Name, AccountId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        if (userlist.size()>0) {
            Id accountId = userlist[0].AccountId;
            if (userlist[0].Profile.Name == System.Label.MSD_CORE_HEQ_CustomerProfile){
                List<MSD_CORE_HEQ_Customer_Collection__c> customercollection = [SELECT Id, MSD_CORE_Last_accessed_date__c, MSD_CORE_Collection_Id__c, MSD_CORE_Customer_Id__c FROM MSD_CORE_HEQ_Customer_Collection__c WHERE MSD_CORE_Collection_Id__c =: collectionId AND MSD_CORE_Customer_Id__c =: accountId];
                customercollection[0].MSD_CORE_Last_accessed_date__c = System.now();
                update customercollection;
                returnvalue = 'success';
            } else {
                returnvalue = 'Not Customer User';
            }
        }
    } catch (Exception e) {
        throw new AuraHandledException(e.getMessage());
    }
    return returnvalue;
}

/**
 * Name: getCustomerCollections
 * Description: Used for the getting the customer collection record list
 */
@AuraEnabled
public static List<CollectionWrapper> getCustomerCollections(Id collectionId) {
    
    List<CollectionWrapper> result = new List<CollectionWrapper>();
    try {
        User user = [SELECT AccountId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        Id accountId = user.AccountId;
        
        String query = 'SELECT Id, LastModifiedDate, CreatedDate, ' + 
            'MSD_CORE_Collection_Id__c, MSD_CORE_Last_Shared_Date__c, ' +
            'MSD_CORE_Collection_Id__r.MSD_CORE_Collection_Name__c, MSD_CORE_Collection_Id__r.LastModifiedDate, ' +
            'MSD_CORE_Collection_Id__r.MSD_CORE_Account_Executive__r.FirstName, ' +
            'MSD_CORE_Collection_Id__r.MSD_CORE_Account_Executive__r.LastName, ' +
            'MSD_CORE_Collection_Id__r.MSD_CORE_Header_Image_Link__c ' +
            'FROM MSD_CORE_HEQ_Customer_Collection__c ' +
            'WHERE MSD_CORE_Customer_Id__c = :accountId ' +
            'AND MSD_CORE_isActive__c = true ' +
            'AND MSD_CORE_Collection_Id__r.MSD_CORE_Status__c = true ';
        
        if (collectionId != null) {
            query += 'AND MSD_CORE_Collection_Id__c = :collectionId ';
        }

        // query += 'ORDER BY LastModifiedDate DESC';
        query += 'ORDER BY MSD_CORE_Last_Shared_Date__c DESC';
        
        List<MSD_CORE_HEQ_Customer_Collection__c> customerCollections = Database.query(query);

        List<Id> collectionIds = new List<Id>();
        for (MSD_CORE_HEQ_Customer_Collection__c col : customerCollections) {
            collectionIds.add(col.MSD_CORE_Collection_Id__c);
        }

        Map<Id, List<Id>> collectionToCdlMap = new Map<Id, List<Id>>();
        Map<Id, Id[]> latestFileIdMap = getLatestFileId(collectionIds);
            
        if(collectionIds.size()>0){
            List<ContentDocumentLink> allContentLinks = [
                SELECT Id, LinkedEntityId, ContentDocumentId 
                FROM ContentDocumentLink 
                WHERE LinkedEntityId IN :collectionIds
            ];

            List<Id> docsIds = new List<Id>();
            for (ContentDocumentLink cdl : allContentLinks) {
                docsIds.add(cdl.ContentDocumentId);
            }

            Set<Id> validDocumentIds = new Set<Id>();

            List<ContentVersion> cvList = [
                SELECT ContentDocumentId 
                FROM ContentVersion 
                WHERE ContentDocumentId IN :docsIds 
                AND MSD_CORE_Is_Active__c = true AND IsMajorVersion = TRUE AND IsLatest  = TRUE 
                AND (MSD_CORE_Status__c = 'Approved for Distribution' OR MSD_CORE_Status__c = 'Completed')
            ];

            for (ContentVersion cv : cvList) {
                validDocumentIds.add(cv.ContentDocumentId);
            }

            List<ContentDocumentLink> filteredContentLinks = new List<ContentDocumentLink>();
            for (ContentDocumentLink cdl : allContentLinks) {
                if (validDocumentIds.contains(cdl.ContentDocumentId)) {
                    filteredContentLinks.add(cdl);
                }
            }

            for (ContentDocumentLink cdl : filteredContentLinks) {
                if (!collectionToCdlMap.containsKey(cdl.LinkedEntityId)) {
                    collectionToCdlMap.put(cdl.LinkedEntityId, new List<Id>());
                }
                collectionToCdlMap.get(cdl.LinkedEntityId).add(cdl.Id);
            }
            
            for (MSD_CORE_HEQ_Customer_Collection__c customerCollection : customerCollections) {
                CollectionWrapper wrapper = new CollectionWrapper();
                wrapper.id = customerCollection.MSD_CORE_Collection_Id__c;
                wrapper.name = customerCollection.MSD_CORE_Collection_Id__r.MSD_CORE_Collection_Name__c;
                wrapper.imageUrl = customerCollection.MSD_CORE_Collection_Id__r.MSD_CORE_Header_Image_Link__c;
                wrapper.createdDate = customerCollection.MSD_CORE_Last_Shared_Date__c != null ? customerCollection.MSD_CORE_Last_Shared_Date__c.format('MM/dd/yyyy') : null;
                wrapper.sharedBy = customerCollection.MSD_CORE_Collection_Id__r.MSD_CORE_Account_Executive__r.FirstName + ' ' + customerCollection.MSD_CORE_Collection_Id__r.MSD_CORE_Account_Executive__r.LastName;
                wrapper.resourceCount = collectionToCdlMap.size()>0 && collectionToCdlMap.containsKey(customerCollection.MSD_CORE_Collection_Id__c)?collectionToCdlMap.get(customerCollection.MSD_CORE_Collection_Id__c).size():0;
                // wrapper.collUpdate = customerCollection.CreatedDate.format('MM/dd/yyyy');
                wrapper.collUpdate = customerCollection.MSD_CORE_Last_Shared_Date__c != null ? customerCollection.MSD_CORE_Last_Shared_Date__c.format('MM/dd/yyyy, hh:mm a') : null;
                wrapper.custLastModified = customerCollection.MSD_CORE_Collection_Id__r.LastModifiedDate.format('MM/dd/yyyy, hh:mm a');

                Id[] latestIds = latestFileIdMap.get(customerCollection.MSD_CORE_Collection_Id__c);
                if (latestIds != null && latestIds.size() == 2) {
                    wrapper.latestFileId = latestIds[1];
                }

                result.add(wrapper);
            }
            
            if(collectionId != null){
                List<ContentDocumentLink> cdlink = [ SELECT Id,ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :collectionId ];
                List<Id> cdids = new List<Id>();
                for(ContentDocumentLink cdl : cdlink){
                    cdids.add(cdl.ContentDocumentId);
                }
                List<ContentVersion> allcvlist = [SELECT Id, Title, ContentDocumentId FROM ContentVersion WHERE ContentDocumentId =: cdids AND MSD_CORE_Is_Active__c = true AND IsMajorVersion = TRUE AND IsLatest  = TRUE 
                AND (MSD_CORE_Status__c = 'Approved for Distribution' OR MSD_CORE_Status__c = 'Completed')];
                result[0].resourceCount = allcvlist.size();
            }
        }
        
    } catch (Exception e) {
        System.debug('Error in getCustomerCollections: ' + e.getMessage() +'====='+e.getLineNumber());
        throw new AuraHandledException(e.getMessage() + e.getLineNumber());
    }
    
    return result;
}


/**
 * Name: getCustomerCollectionsRecords
 * Description: Used for the getting the customer collection record list (Optimized)
 */
@AuraEnabled
public static List<CollectionWrapper> getCustomerCollectionsRecords(Id collectionId) {
    List<CollectionWrapper> result = new List<CollectionWrapper>();

    try {
        User user = [SELECT AccountId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        Id accountId = user.AccountId;

        String query = 'SELECT Id, LastModifiedDate, CreatedDate, ' + 
            'MSD_CORE_Collection_Id__c, MSD_CORE_Last_Shared_Date__c, ' +
            'MSD_CORE_Collection_Id__r.MSD_CORE_Collection_Name__c, MSD_CORE_Collection_Id__r.LastModifiedDate, ' +
            'MSD_CORE_Collection_Id__r.MSD_CORE_Account_Executive__r.FirstName, ' +
            'MSD_CORE_Collection_Id__r.MSD_CORE_Account_Executive__r.LastName, ' +
            'MSD_CORE_Collection_Id__r.MSD_CORE_Header_Image_Link__c ' +
            'FROM MSD_CORE_HEQ_Customer_Collection__c ' +
            'WHERE MSD_CORE_Customer_Id__c = :accountId ' +
            'AND MSD_CORE_isActive__c = true ' +
            'AND MSD_CORE_Collection_Id__r.MSD_CORE_Status__c = true ';

        if (collectionId != null) {
            query += 'AND MSD_CORE_Collection_Id__c = :collectionId ';
        }

        query += 'ORDER BY MSD_CORE_Last_Shared_Date__c DESC';

        List<MSD_CORE_HEQ_Customer_Collection__c> customerCollections = (List<MSD_CORE_HEQ_Customer_Collection__c>)Database.query(query);

        List<Id> collectionIds = new List<Id>();
        for (MSD_CORE_HEQ_Customer_Collection__c col : customerCollections) {
            collectionIds.add(col.MSD_CORE_Collection_Id__c);
        }

        Map<Id, Id[]> latestFileIdMap = getLatestFileId(collectionIds);

        for (MSD_CORE_HEQ_Customer_Collection__c customerCollection : customerCollections) {
            CollectionWrapper wrapper = new CollectionWrapper();
            wrapper.id = customerCollection.MSD_CORE_Collection_Id__c;
            wrapper.name = customerCollection.MSD_CORE_Collection_Id__r.MSD_CORE_Collection_Name__c;
            wrapper.imageUrl = customerCollection.MSD_CORE_Collection_Id__r.MSD_CORE_Header_Image_Link__c;
            wrapper.createdDate = customerCollection.MSD_CORE_Last_Shared_Date__c != null ? customerCollection.MSD_CORE_Last_Shared_Date__c.format('MM/dd/yyyy') : null;
            wrapper.sharedBy = customerCollection.MSD_CORE_Collection_Id__r.MSD_CORE_Account_Executive__r.FirstName + ' ' +
                               customerCollection.MSD_CORE_Collection_Id__r.MSD_CORE_Account_Executive__r.LastName;
            wrapper.collUpdate = customerCollection.MSD_CORE_Last_Shared_Date__c != null ? customerCollection.MSD_CORE_Last_Shared_Date__c.format('MM/dd/yyyy, hh:mm a') : null;
            wrapper.custLastModified = customerCollection.MSD_CORE_Collection_Id__r.LastModifiedDate.format('MM/dd/yyyy, hh:mm a');
            wrapper.resourceCount = 0;

            Id[] latestIds = latestFileIdMap.get(customerCollection.MSD_CORE_Collection_Id__c);
            if (latestIds != null && latestIds.size() == 2) {
                wrapper.latestFileId = latestIds[1];
            }

            result.add(wrapper);
        }

    } catch (Exception e) {
        throw new AuraHandledException('Error in getCustomerCollectionsRecords: ' + e.getMessage() + ' at line ' + e.getLineNumber());
    }

    return result;
}

/**
 * Name: getResourceCountsForCollections
 * Description: Used for the getting the resource counts for collections
 */

@AuraEnabled
public static Map<Id, Integer> getResourceCountsForCollections(List<Id> collectionIds) {
    Map<Id, Integer> resourceCounts = new Map<Id, Integer>();

    try {
        if (collectionIds.isEmpty()) return resourceCounts;

        List<ContentDocumentLink> contentLinks = [
            SELECT LinkedEntityId, ContentDocumentId
            FROM ContentDocumentLink
            WHERE LinkedEntityId IN :collectionIds
        ];

        Set<Id> docIds = new Set<Id>();
        for (ContentDocumentLink cdl : contentLinks) {
            docIds.add(cdl.ContentDocumentId);
        }

        Set<Id> validDocIds = new Set<Id>();
        for (ContentVersion cv : [
            SELECT ContentDocumentId
            FROM ContentVersion
            WHERE ContentDocumentId IN :docIds
            AND MSD_CORE_Is_Active__c = true
            AND IsMajorVersion = TRUE
            AND IsLatest = TRUE
            AND (MSD_CORE_Status__c = 'Approved for Distribution' OR MSD_CORE_Status__c = 'Completed')
        ]) {
            validDocIds.add(cv.ContentDocumentId);
        }

        for (ContentDocumentLink cdl : contentLinks) {
            if (validDocIds.contains(cdl.ContentDocumentId)) {
                if (!resourceCounts.containsKey(cdl.LinkedEntityId)) {
                    resourceCounts.put(cdl.LinkedEntityId, 0);
                }
                resourceCounts.put(cdl.LinkedEntityId, resourceCounts.get(cdl.LinkedEntityId) + 1);
            }
        }
    } catch (Exception e) {
        throw new AuraHandledException('Error in getResourceCountsForCollections: ' + e.getMessage());
    }

    return resourceCounts;
}



/**
 * Name: getLatestFileId
 * Description: Used for the getting the lasted file id for collection thumbnail(Listview)
 */
private static Map<Id, Id[]> getLatestFileId(List<Id> collectionIds) {
    Map<Id, Id[]> latestFileIdMap = new Map<Id, Id[]>();

    List<ContentDocumentLink> contentLinks = [
        SELECT ContentDocumentId, LinkedEntityId
        FROM ContentDocumentLink
        WHERE LinkedEntityId IN :collectionIds
    ];

    // Step 2: Collect ContentDocumentIds
    Set<Id> contentDocumentIds = new Set<Id>();
    for (ContentDocumentLink cdl : contentLinks) {
        contentDocumentIds.add(cdl.ContentDocumentId);
    }

    List<ContentVersion> contentVersions = [
        SELECT Id, ContentDocumentId
        FROM ContentVersion
        WHERE ContentDocumentId IN :contentDocumentIds AND (MSD_CORE_Status__c = 'Approved for Distribution' OR MSD_CORE_Status__c = 'Completed') AND MSD_CORE_Is_Active__c = true AND IsMajorVersion = TRUE AND IsLatest  = TRUE 
        ORDER BY CreatedDate DESC
    ];

    for (ContentVersion cv : contentVersions) {
        if (!latestFileIdMap.containsKey(cv.ContentDocumentId)) {
            latestFileIdMap.put(cv.ContentDocumentId, new Id[] { cv.ContentDocumentId, cv.Id });
        }
    }

    Map<Id, Id[]> result = new Map<Id, Id[]>();
    for (ContentDocumentLink cdl : contentLinks) {
        if (latestFileIdMap.containsKey(cdl.ContentDocumentId)) {
            result.put(cdl.LinkedEntityId, latestFileIdMap.get(cdl.ContentDocumentId));
        }
    }

    return result;
}

/**
 * Name: getCollectionRecord
 * Description: Used for the get the all the metadata for individual collection record 
 */
@AuraEnabled
public static CollectionWrapper getCollectionRecord(Id collectionId, Id userId) {
    CollectionWrapper wrapper = new CollectionWrapper();
    try {
        if (collectionId == null || userId == null) {
            throw new AuraHandledException('Invalid parameters.');
        }
        
        Boolean recordAccess = MSD_CORE_HEQ_CollectionController.checkCollectionAccess(userId, collectionId);
        if (recordAccess) {
            MSD_CORE_HEQ_Collection__c collection = [
                SELECT Id, 
                MSD_CORE_Collection_Name__c, 
                MSD_CORE_Header_Image_Link__c, 
                CreatedDate 
                FROM MSD_CORE_HEQ_Collection__c 
                WHERE Id = :collectionId 
                LIMIT 1
            ];
            
            wrapper.id = collection.Id;
            wrapper.name = collection.MSD_CORE_Collection_Name__c;
            wrapper.imageUrl = collection.MSD_CORE_Header_Image_Link__c;
            wrapper.createdDate = collection.CreatedDate.format('MM-dd-yyyy, hh:mm:ss');
        } else {
            throw new AuraHandledException('Insufficient Access');
        }
    } catch (Exception e) {
        System.debug('Error in getCollectionRecord: ' + e.getMessage());
        throw new AuraHandledException(e.getMessage());
    }
    
    return wrapper;
}

/**
 * Name: getResourcesFromCollection
 * Description: Used for the get the all the Resources(Files) from individual collection
 */
@AuraEnabled
public static List<ContentVersion> getResourcesFromCollection(String collectionId) {
    List<ContentVersion> result = new List<ContentVersion>();
    
    /* Check if the user has access to the collection */
    Boolean recordAccess = MSD_CORE_HEQ_CollectionController.checkCollectionAccess(UserInfo.getUserId(), collectionId);
    if (!recordAccess) {
        return result;
    }
    
    if (String.isNotBlank(collectionId)) {
        try {
            String fields = 'ContentDocumentId, MSD_CORE_HEQ_Is_Custom_Thumbnail__c, MSD_CORE_Expiration_Date__c, MSD_CORE_Fulfillment_Method__c, MSD_CORE_Therapeutic_Area__c, Id, Title, FileExtension';
            Set<Id> documentIds = new Set<Id>();
            Set<Id> finaldocumentIds = new Set<Id>();
            
            List<ContentDocumentLink> cdlinkcd = [SELECT ContentDocumentId, LinkedEntityId FROM ContentDocumentLink WHERE LinkedEntityId = :collectionId];
            
            /* Collect ContentDocumentIds linked to the collection */
            for (ContentDocumentLink cd : cdlinkcd) {
                documentIds.add(cd.ContentDocumentId);
            }

            User user = [SELECT Profile.Name, AccountId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
            Id userid;
            
            List<ContentDocumentLink> cdlink = new List<ContentDocumentLink>();
            if(documentIds.size()>0){
                if (user.Profile.Name == System.Label.MSD_CORE_HEQ_CustomerProfile){
                    userid = user.AccountId;
                    cdlink = [SELECT Id, ContentDocumentId, LinkedEntityId FROM ContentDocumentLink WHERE LinkedEntityId =: userid AND ContentDocumentId =: documentIds];
                }

                if (user.Profile.Name != System.Label.MSD_CORE_HEQ_CustomerProfile) {
                    userid = user.Id;                
                    cdlink = [SELECT Id, ContentDocumentId, LinkedEntityId FROM ContentDocumentLink WHERE ContentDocumentId =: documentIds];
                }
            }

            if(cdlink.size()>0){
                for (ContentDocumentLink cd : cdlink) {
                    finaldocumentIds.add(cd.ContentDocumentId);
                }
            }
            
            /* If there are document IDs, fetch details from ContentVersion */
            if (!finaldocumentIds.isEmpty()) {
                List<ContentVersion> contentVersions = [SELECT Id, Description, Title, MSD_CORE_S3_Source_Path__c, MSD_CORE_HEQ_Is_Custom_Thumbnail__c, ContentDocumentId, FileType, MSD_CORE_Is_Thumbnail__c, MSD_CORE_Is_Active__c, MSD_CORE_Therapeutic_Area__c, MSD_CORE_Topic__c, MSD_CORE_Video_Resource__c, MSD_CORE_Expiration_Date__c, LastModifiedDate, MSD_CORE_Resource_Code__c, MSD_CORE_Fulfillment_Method__c, CreatedDate, MSD_CORE_New_Item__c, MSD_CORE_IsNewItem__c, MSD_CORE_Resource_Type__c, MSD_CORE_HEQ_Content_Type__c, MSD_CORE_HEQ_URL__c 
                                                        FROM ContentVersion 
                                                        WHERE ContentDocumentId IN :finaldocumentIds 
                                                        //WHERE ContentDocumentId IN :documentIds 
                                                        AND MSD_CORE_Is_Active__c = true 
                                                        AND MSD_CORE_Is_Thumbnail__c = false
                                                        AND IsMajorVersion = TRUE AND IsLatest = TRUE
                                                        AND (MSD_CORE_Status__c = 'Approved for Distribution' OR MSD_CORE_Status__c = 'Completed') ];
                
                result = contentVersions;
            }
        } catch (Exception e) {
            throw new CustomException('Error retrieving resources: ' + e.getMessage()+ '----' +e.getLineNumber());
        }
    }
    return result;
}


/**
 * Name: getResourcesFromCollectionData
 * Description: Used for the get the all the Resources(Files) from individual collection
 */
@AuraEnabled
public static List<ContentVersion> getResourcesFromCollectionData(String collectionId) {
    List<ContentVersion> result = new List<ContentVersion>();
    
    Boolean recordAccess = MSD_CORE_HEQ_CollectionController.checkCollectionAccess(UserInfo.getUserId(), collectionId);
    if (!recordAccess) {
        return result;
    }
    
    if (String.isNotBlank(collectionId)) {
        try {
            
            List<MSD_CORE_HEQ_Collection__c> collectionlist = [SELECT Id, MSD_CORE_Collection_Name__c, MSD_CORE_ContentdocumentId__c FROM MSD_CORE_HEQ_Collection__c WHERE Id =: collectionId];

            Set<Id> finaldocumentIdSet = new Set<Id>();
            
            if (collectionlist.size() > 0) {
                String contentDocIdsStr = collectionlist[0].MSD_CORE_ContentdocumentId__c;
                if (String.isNotBlank(contentDocIdsStr)) {
                    List<String> contentDocIds = contentDocIdsStr.split(',');
                    for (String docId : contentDocIds) {
                        finaldocumentIdSet.add(docId.trim());
                    }
                }
            }
            
            if (!finaldocumentIdSet.isEmpty()) {
                List<ContentVersion> contentVersions = [SELECT Id, Description, Title, MSD_CORE_S3_Source_Path__c, MSD_CORE_HEQ_Is_Custom_Thumbnail__c, ContentDocumentId, FileType, MSD_CORE_Is_Thumbnail__c, MSD_CORE_Is_Active__c, MSD_CORE_Therapeutic_Area__c, MSD_CORE_Topic__c, MSD_CORE_Video_Resource__c, MSD_CORE_Expiration_Date__c, LastModifiedDate, MSD_CORE_Resource_Code__c, MSD_CORE_Fulfillment_Method__c, CreatedDate, MSD_CORE_New_Item__c, MSD_CORE_IsNewItem__c, MSD_CORE_Resource_Type__c, MSD_CORE_HEQ_Content_Type__c, MSD_CORE_HEQ_URL__c 
                                                        FROM ContentVersion 
                                                        WHERE ContentDocumentId IN :finaldocumentIdSet
                                                        AND MSD_CORE_Is_Active__c = true 
                                                        AND MSD_CORE_Is_Thumbnail__c = false
                                                        AND IsMajorVersion = TRUE AND IsLatest = TRUE
                                                        AND (MSD_CORE_Status__c = 'Approved for Distribution' OR MSD_CORE_Status__c = 'Completed') ];
                
                result = contentVersions;
            } else {
                Set<Id> documentIds = new Set<Id>();
                Set<Id> finaldocumentIds = new Set<Id>();
                
                List<ContentDocumentLink> cdlinkcd = [SELECT ContentDocumentId, LinkedEntityId FROM ContentDocumentLink WHERE LinkedEntityId = :collectionId];
                
                for (ContentDocumentLink cd : cdlinkcd) {
                    documentIds.add(cd.ContentDocumentId);
                }

                User user = [SELECT Profile.Name, AccountId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
                Id userid;
                
                List<ContentDocumentLink> cdlink = new List<ContentDocumentLink>();
                if(documentIds.size()>0){
                    if (user.Profile.Name == System.Label.MSD_CORE_HEQ_CustomerProfile){
                        userid = user.AccountId;
                        cdlink = [SELECT Id, ContentDocumentId, LinkedEntityId FROM ContentDocumentLink WHERE LinkedEntityId =: userid AND ContentDocumentId =: documentIds];
                    }

                    if (user.Profile.Name != System.Label.MSD_CORE_HEQ_CustomerProfile) {
                        userid = user.Id;                
                        cdlink = [SELECT Id, ContentDocumentId, LinkedEntityId FROM ContentDocumentLink WHERE ContentDocumentId =: documentIds];
                    }
                }

                if(cdlink.size()>0){
                    for (ContentDocumentLink cd : cdlink) {
                        finaldocumentIds.add(cd.ContentDocumentId);
                    }
                }
                
                if (!finaldocumentIds.isEmpty()) {
                    List<ContentVersion> contentVersions = [SELECT Id, Description, Title, MSD_CORE_S3_Source_Path__c, MSD_CORE_HEQ_Is_Custom_Thumbnail__c, ContentDocumentId, FileType, MSD_CORE_Is_Thumbnail__c, MSD_CORE_Is_Active__c, MSD_CORE_Therapeutic_Area__c, MSD_CORE_Topic__c, MSD_CORE_Video_Resource__c, MSD_CORE_Expiration_Date__c, LastModifiedDate, MSD_CORE_Resource_Code__c, MSD_CORE_Fulfillment_Method__c, CreatedDate, MSD_CORE_New_Item__c, MSD_CORE_IsNewItem__c, MSD_CORE_Resource_Type__c, MSD_CORE_HEQ_Content_Type__c, MSD_CORE_HEQ_URL__c 
                                                            FROM ContentVersion 
                                                            WHERE ContentDocumentId IN :finaldocumentIds 
                                                            AND MSD_CORE_Is_Active__c = true 
                                                            AND MSD_CORE_Is_Thumbnail__c = false
                                                            AND IsMajorVersion = TRUE AND IsLatest = TRUE
                                                            AND (MSD_CORE_Status__c = 'Approved for Distribution' OR MSD_CORE_Status__c = 'Completed') ];
                    
                    result = contentVersions;
                }
            }
        } catch (Exception e) {
            throw new CustomException('Error retrieving resources: ' + e.getMessage()+ '----' +e.getLineNumber());
        }
    }
    return result;
}



/**
 * Name: saveResourcesInCollection
 * Description: Used for the saving(adding) the Resources(Files) to the collection
 */
@AuraEnabled
public static String saveResourcesInCollection(String collectionId, List<String> documentIds){
    try {
        System.debug('### Calling the saveResourcesInCollection collectionId '+collectionId);
        System.debug('### Calling the saveResourcesInCollection documentIds '+documentIds);
        
        if(collectionId != null && collectionId != '' && !documentIds.isEmpty()){
            Map<String,String> mapOfContentDocumentIds = new Map<String,String>();

            Set<String> conDocIdSet = new Set<String>();

            for(ContentDocumentLink contentD: [SELECT Id,ContentDocumentId,LinkedEntityId, ContentDocument.CreatedDate FROM ContentDocumentLink WHERE LinkedEntityId =: collectionId ORDER BY ContentDocument.CreatedDate DESC]){
                mapOfContentDocumentIds.put(contentD.ContentDocumentId,contentD.Id);
                conDocIdSet.add(contentD.ContentDocumentId);
            }

            System.debug('mapOfContentDocumentIds>>>'+mapOfContentDocumentIds);
            System.debug('mapOfContentDocumentIds>>>'+mapOfContentDocumentIds.size());
            
            List<MSD_CORE_HEQ_Customer_Collection__c> customercoll = [SELECT Id, Name, MSD_CORE_Collection_Id__c, MSD_CORE_Customer_Id__c FROM MSD_CORE_HEQ_Customer_Collection__c WHERE MSD_CORE_Collection_Id__c =: collectionId];
            System.debug('customercoll>>>'+customercoll);
            System.debug('customercoll>>>'+customercoll.size());
            List<Id> acclist = new List<Id>();
            for (MSD_CORE_HEQ_Customer_Collection__c cust : customercoll) { 
                acclist.add(cust.MSD_CORE_Customer_Id__c);
            }

            System.debug('acclist>>>'+acclist);
            System.debug('acclist>>>'+acclist.size());

            
            List<ContentDocumentLink> cdlinklist = [
                SELECT Id, LinkedEntityId, ContentDocumentId 
                FROM ContentDocumentLink 
                WHERE ContentDocumentId IN :documentIds
            ];
            System.debug('cdlinklist>>>>'+cdlinklist);
            System.debug('cdlinklist>>>>'+cdlinklist.size());
            
            Map<Id, List<ContentDocumentLink>> accountContentDocumentLinkMap = new Map<Id, List<ContentDocumentLink>>();
            System.debug('### Calling the linkShadowContentDocumentToCollection cdlinklist '+cdlinklist);
            if(cdlinklist.size()>0) {
                //MSD_CORE_HEQ_ReportingDataModelHelper.linkShadowContentDocumentToCollection(cdlinklist);
            }
            
            for (ContentDocumentLink cdl : cdlinklist) {
                if (accountContentDocumentLinkMap.containsKey(cdl.LinkedEntityId)) {
                    accountContentDocumentLinkMap.get(cdl.LinkedEntityId).add(cdl);
                } else {
                    accountContentDocumentLinkMap.put(cdl.LinkedEntityId, new List<ContentDocumentLink>{cdl});
                }
            }
            
            List<ContentDocumentLink> cdl = new List<ContentDocumentLink>();
            List<ContentDocumentLink> documentLinks = new List<ContentDocumentLink>();
            
            
            for (Id accountId : acclist) {
                List<ContentDocumentLink> relatedContentDocs = accountContentDocumentLinkMap.get(accountId);
                
                if (relatedContentDocs == null || relatedContentDocs.isEmpty()) {
                    for (Id documentId : documentIds) {
                        ContentDocumentLink newLink = new ContentDocumentLink(
                            LinkedEntityId = accountId,
                            ContentDocumentId = documentId
                        );
                        cdl.add(newLink);
                    }
                }
            }


            List<MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper> lstofContentDocLinks = new List<MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper>();
            List<MSD_CORE_HEQ_Customer_Collection__c> customercollForActive = [SELECT Id, Name, MSD_CORE_Collection_Id__c, MSD_CORE_Customer_Id__c FROM MSD_CORE_HEQ_Customer_Collection__c WHERE MSD_CORE_Collection_Id__c =: collectionId and MSD_CORE_isActive__c = TRUE];
            List<Id> acclistIsActive = new List<Id>();
            for (MSD_CORE_HEQ_Customer_Collection__c cust : customercollForActive) { 
                acclistIsActive.add(cust.MSD_CORE_Customer_Id__c);
            }
            for (Id accountId : acclistIsActive) {
                List<ContentDocumentLink> relatedContentDocs = new List<ContentDocumentLink>();
                if(accountContentDocumentLinkMap.containsKey(accountId)) {
                    relatedContentDocs = accountContentDocumentLinkMap.get(accountId);                
                    if (relatedContentDocs != null || !relatedContentDocs.isEmpty()) {
                        for(ContentDocumentLink recCDL : relatedContentDocs) {
                            documentLinks.add(recCDL);
                        }
                    } 
                }
                               
            }
            if(!documentLinks.isEmpty()) {
                
                for(ContentDocumentLink rec : documentLinks) {
                    MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper recWrapper = new MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper();
                    recWrapper.collectionId = collectionId;
                    recWrapper.contentDocLink = rec;
                    lstofContentDocLinks.add(recWrapper);
                }
            }

            for(String s: documentIds){
                ContentDocumentLink cd = new ContentDocumentLink();
                cd.LinkedEntityId = collectionId;
                cd.ContentDocumentId = s;
                if(!mapOfContentDocumentIds.containsKey(s)){
                    cdl.add(cd);
                }
            }
            if(!cdl.isEmpty()){

                List<MSD_CORE_HEQ_Collection__c> collist = [SELECT Id, Name, MSD_CORE_ContentdocumentId__c FROM MSD_CORE_HEQ_Collection__c WHERE Id =: collectionId];
                if (collist.size() > 0) {
                    MSD_CORE_HEQ_Collection__c coll = collist[0];
                    Set<String> existingIds = new Set<String>();
                    if (String.isNotBlank(coll.MSD_CORE_ContentdocumentId__c)) {
                        existingIds.addAll(coll.MSD_CORE_ContentdocumentId__c.split(',\\s*'));
                    }
                    Set<String> newIds = new Set<String>(documentIds);
                    newIds.addAll(conDocIdSet);
                    existingIds.addAll(newIds);
                    coll.MSD_CORE_ContentdocumentId__c = String.join(new List<String>(existingIds), ', ');
                    
                    update coll;
                }


                insert cdl;
                System.debug('### Calling the linkShadowContentDocumentToCollection '+cdl);
                MSD_CORE_HEQ_ReportingDataModelHelper.linkShadowContentDocumentToCollection(cdl);


                for(ContentDocumentLink reccdlHere : cdl) {
                    if(acclistIsActive.contains(reccdlHere.LinkedEntityId)) {
                        MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper recWrapper = new MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper();
                        recWrapper.collectionId = collectionId;
                        recWrapper.contentDocLink = reccdlHere;
                        lstofContentDocLinks.add(recWrapper);
                    }
                    
                }

                System.debug('### Calling the createShadowContentDocumentLink lstofContentDocLinks '+lstofContentDocLinks);
                System.debug('### Calling the createShadowContentDocumentLink lstofContentDocLinks size '+lstofContentDocLinks.size());
                if(lstofContentDocLinks.size()>0) {
                    MSD_CORE_HEQ_ReportingDataModelHelper.createShadowContentDocumentLink(lstofContentDocLinks);
                }
                

                 // Update the collection
                for (MSD_CORE_HEQ_Customer_Collection__c cust : customercoll) {
                    cust = cust;
                }
                update customercoll;
            

                // Send Email 

                List<String> resourceName = new List<String>();
        
                List<ContentDocumentLink> documents = [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId =: collectionId];
                List<Id> contentdoocumentIds = new List<Id>();
                for (ContentDocumentLink doc : documents) {
                    contentdoocumentIds.add(doc.ContentDocumentId);
                }
                
                for (ContentVersion cv : [SELECT Id, Title FROM ContentVersion WHERE ContentDocumentId =: contentdoocumentIds AND IsMajorVersion = TRUE AND IsLatest  = TRUE ]) {
                    resourceName.add(cv.Title);
                }

                String resourceNamesFormatted = '<ul>';
                for (String res : resourceName) {
                    resourceNamesFormatted += '<li>' + res + '</li>';
                }
                resourceNamesFormatted += '</ul>';

                String collectionname = [SELECT Id, MSD_CORE_Collection_Name__c FROM MSD_CORE_HEQ_Collection__c WHERE Id =: collectionId LIMIT 1].MSD_CORE_Collection_Name__c;

                /* Fetch Health EQ Application Settings */
                MSD_CORE_HEQ_Portal_Setting__mdt[] heqSettings = [select id, MSD_CORE_HEQ_ORG_Wide_Address__c, DeveloperName from MSD_CORE_HEQ_Portal_Setting__mdt where DeveloperName='MSD_CORE_Health_EQ_Portal'];
                String orgwideadd = heqSettings[0].MSD_CORE_HEQ_ORG_Wide_Address__c;

                List<MSD_CORE_HEQ_Customer_Collection__c> custcoll = [SELECT Id, Name, MSD_CORE_Customer_Id__c FROM MSD_CORE_HEQ_Customer_Collection__c WHERE MSD_CORE_Collection_Id__c =: collectionId];
                
                List<Id> userIds = new List<Id>();
                for(MSD_CORE_HEQ_Customer_Collection__c cust: custcoll){
                    userIds.add(cust.MSD_CORE_Customer_Id__c);
                }

                sendEmailToCustomer(UserInfo.getUserId(), resourceNamesFormatted, collectionname, orgwideadd, userIds);

                return 'success';
            } else {
                System.debug('### Calling the createShadowContentDocumentLink lstofContentDocLinks '+lstofContentDocLinks);
                System.debug('### Calling the createShadowContentDocumentLink lstofContentDocLinks size '+lstofContentDocLinks.size());
                if(lstofContentDocLinks.size()>0) {
                    MSD_CORE_HEQ_ReportingDataModelHelper.createShadowContentDocumentLink(lstofContentDocLinks);
                }
                return 'Already added!';
            }
        }
        
        return 'No Document Selected!';
        
    } catch (Exception e) {
        System.debug('Error in saveResourcesInCollection: ' + e.getMessage());
        throw new AuraHandledException(e.getMessage());
    }
}

/**
 * Name: sendEmailToCustomer
 * Description: Used to Send Email to Customer with Resource
*/
@future
public static void sendEmailToCustomer(Id aeuserId, String resourceNamesFormatted,String collectionname, String orgwideadd, List<Id> accountIds) {
    try{
        EmailTemplate emailTemplate = [SELECT Id, Body, Subject, HtmlValue FROM EmailTemplate WHERE Name = 'MSD_CORE_HEQ_Share_Collection'  LIMIT 1];
        if (emailTemplate == null) {
            // return 'Email template not found.';
        } else {
            
            User aeuser = [SELECT Id, Name, Firstname, Lastname FROM User WHERE Id=: aeuserId LIMIT 1];
            List<User> userlist = [SELECT Id, Firstname, Lastname, Name, Email, AccountId FROM User WHERE AccountId =: accountIds];

            for(User us : userlist) {
                String emailBody = emailTemplate.HtmlValue
                    .replace('{aeName}', aeuser.FirstName + ' ' +aeuser.LastName)
                    .replace('{customerName}', us.FirstName + ' ' +us.LastName)
                    .replace('{resourceName}', resourceNamesFormatted)
                    .replace('{collectionName}', collectionname)
                    .replace('{loginBtn}', '<a href="' + System.Label.MSD_CORE_HEQ_PortalLogin + '" style="display: inline-block; color: #FFFFFF; text-decoration: none; font-size: 14px; font-weight: 700; line-height: 20px; text-align: center; background-color: #00857C; padding: 8px 16px; border-radius: 5px; font-family: Arial, sans-serif;">Login</a>')
                    .replace('{privacyLink}', '<a href="' + System.Label.MSD_CORE_HEQ_PrivacyLink + '"> Merck Privacy Statement. </a>');
                
                String formattedSubject = emailTemplate.Subject.replace('{aeName}', aeUser.Name);
                
                /* Send the email */
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                email.setToAddresses(new String[] {us.Email});
                email.setSubject(formattedSubject);
                email.setHtmlBody(emailBody);
                email.setSaveAsActivity(false);
                
                OrgWideEmailAddress[] owea = [SELECT Id FROM OrgWideEmailAddress WHERE Address = :orgwideadd LIMIT 1];
                if (!owea.isEmpty()) {
                    email.setOrgWideEmailAddressId(owea[0].Id);
                }
                
                Messaging.sendEmail(new Messaging.SingleEmailMessage[] {email});
            }
        }
    }catch(Exception e){
        System.debug('error>>'+e.getMessage()+'-->'+e.getLineNumber());
    }
}

/**
 * Name: removeResourceFromCollection
 * Description: Used for the Remove the Resource(File) to the collection
 */
@AuraEnabled
public static boolean removeResourceFromCollection(String contentDocumentId,String collectionId){
    try {
        if (String.isBlank(collectionId) || String.isBlank(contentDocumentId)) {
            return false;
        }

        List<MSD_CORE_HEQ_Collection__c> collist = [
            SELECT Id, Name, MSD_CORE_ContentdocumentId__c 
            FROM MSD_CORE_HEQ_Collection__c 
            WHERE Id =: collectionId
        ];

        if (!collist.isEmpty()) {
            MSD_CORE_HEQ_Collection__c coll = collist[0];
            Set<String> existingIds = new Set<String>();            
            if (String.isNotBlank(coll.MSD_CORE_ContentdocumentId__c)) {
                List<String> idList = coll.MSD_CORE_ContentdocumentId__c.split(',\\s*');
                existingIds.addAll(idList);
            }
            existingIds.remove(contentDocumentId.trim());

            coll.MSD_CORE_ContentdocumentId__c = String.join(new List<String>(existingIds), ', ');

            update coll;
        }



        
        List<MSD_CORE_HEQ_Customer_Collection__c> customerColl = [
            SELECT MSD_CORE_Customer_Id__c
            FROM MSD_CORE_HEQ_Customer_Collection__c
            WHERE MSD_CORE_Collection_Id__c = :collectionId
        ];
        
        Set<Id> accIdSet = new Set<Id>();
        if (!customerColl.isEmpty()) {
            for (MSD_CORE_HEQ_Customer_Collection__c cust : customerColl) {
                accIdSet.add(cust.MSD_CORE_Customer_Id__c);
            }
        }
        // Added by RD Starts
        List<ContentDocumentLink> documentLinksToCheck = [
            SELECT Id, LinkedEntityId
            FROM ContentDocumentLink
            WHERE ContentDocumentId = :contentDocumentId and LinkedEntityId != :collectionId
        ];
        
        List<Id> lstOfCollections = new List<Id>();
        
        for(ContentDocumentLink rec : documentLinksToCheck) {
            if(String.valueOf(rec.LinkedEntityId).startsWith(collectionId.left(3))) {
                lstOfCollections.add(rec.LinkedEntityId);
            }
        }
        
        List<MSD_CORE_HEQ_Customer_Collection__c> customerCollExceptLinked = new List<MSD_CORE_HEQ_Customer_Collection__c>();
        customerCollExceptLinked = [SELECT MSD_CORE_Customer_Id__c 
                                    FROM MSD_CORE_HEQ_Customer_Collection__c 
                                    WHERE MSD_CORE_Collection_Id__c IN :lstOfCollections 
                                    AND MSD_CORE_Customer_Id__c IN :accIdSet];
        
        boolean deleteOne = false;
        if(customerCollExceptLinked.size()>0) {
            deleteOne = true;
        }
        
        List<ContentDocumentLink> documentLinksToDelete = new List<ContentDocumentLink>();
        
        if(deleteOne) {
            documentLinksToDelete = [
                SELECT Id
                FROM ContentDocumentLink
                WHERE (LinkedEntityId = :collectionId)
                AND ContentDocumentId = :contentDocumentId
            ];
        } else {
            documentLinksToDelete = [
                SELECT Id
                FROM ContentDocumentLink
                WHERE (LinkedEntityId IN :accIdSet OR LinkedEntityId = :collectionId)
                AND ContentDocumentId = :contentDocumentId
            ];
        }
        
        // Added by RD Ends
        
        if (!documentLinksToDelete.isEmpty()) {
            delete documentLinksToDelete;
            System.debug('### Calling the deleteShadowCDLForSingleResource '+collectionId);
            System.debug('### Calling the deleteShadowCDLForSingleResource '+contentDocumentId);
            MSD_CORE_HEQ_ReportingDataModelHelper.deleteShadowCDLForSingleResource(collectionId, contentDocumentId);

            // Update the collection
            for (MSD_CORE_HEQ_Customer_Collection__c cust : customerColl) {
                cust = cust;
            }
            update customerColl; 

            return true;
        }
        
        return false;
        
    } catch (DmlException dmlEx) {
        throw new AuraHandledException('Error deleting ContentDocumentLinks: ' + dmlEx.getMessage());
        
    } catch (Exception e) {
        throw new AuraHandledException('An unexpected error occurred: ' + e.getMessage());
    }
}

/**
 * Name: checkCollectionAccess
 * Description: Used for the check the collection access for the individual user
 */
@AuraEnabled
public static Boolean checkCollectionAccess(Id userId, Id collectionId) {
    try{
        User user = [SELECT Profile.Name, AccountId FROM User WHERE Id = :userId LIMIT 1];
        
        if (user.Profile.Name != System.Label.MSD_CORE_HEQ_CustomerProfile) {
            MSD_CORE_HEQ_Collection__c collection = [SELECT Id FROM MSD_CORE_HEQ_Collection__c WHERE Id = :collectionId AND MSD_CORE_Account_Executive__c = :userId LIMIT 1];
            return collection != null;
        }
        if (user.Profile.Name == System.Label.MSD_CORE_HEQ_CustomerProfile){
            MSD_CORE_HEQ_Customer_Collection__c customerCollections = [
                SELECT Id FROM MSD_CORE_HEQ_Customer_Collection__c WHERE MSD_CORE_Customer_Id__c = :user.AccountId 
                AND MSD_CORE_Collection_Id__c = :collectionId 
                AND MSD_CORE_isActive__c = true
                AND MSD_CORE_Collection_Id__r.MSD_CORE_Status__c = true
            ];
            return customerCollections != null;
        }
    }catch(Exception e){
        System.debug('Error in checkUserAccess: ' + e.getMessage());
    }
    return false;
}

/**
 * Name: deleteCollection
 * Description: Used for the deleting the collection Record
 */
@AuraEnabled
public static String deleteCollection(Id collectionId) {
    String message;
    try {
        // Find the collection by Id
        MSD_CORE_HEQ_Collection__c collectionToDelete = [
            SELECT Id 
            FROM MSD_CORE_HEQ_Collection__c 
            WHERE Id = :collectionId AND MSD_CORE_Account_Executive__c = :UserInfo.getUserId() 
            LIMIT 1
        ];
        
        List<MSD_CORE_HEQ_Customer_Collection__c> customercoll = [SELECT Id, Name, MSD_CORE_Collection_Id__c, MSD_CORE_Customer_Id__c FROM MSD_CORE_HEQ_Customer_Collection__c WHERE MSD_CORE_Collection_Id__c =: collectionId];
        List<Id> acclist = new List<Id>();
        for (MSD_CORE_HEQ_Customer_Collection__c cust : customercoll) { 
            acclist.add(cust.MSD_CORE_Customer_Id__c);
        }
        List<User> userlist = [SELECT Id, Name, AccountId FROM User WHERE AccountId =: acclist];
        String str = '';
        for (User us : userlist) {
            str = MSD_CORE_HEQ_CollectionController.unShareCollection(us.Id,collectionId,null);
        }
        
        if (collectionToDelete != null) {
            MSD_CORE_HEQ_ReportingDataModelHelper.deleteShadowCDLOnDeletingCollection(collectionId);
            delete collectionToDelete;
            message = 'Collection deleted successfully';
        } else {
            message = 'Collection not found or not authorized to delete';
        }
    } catch (DmlException e) {
        message = 'DML Error: ' + e.getMessage();
    } catch (Exception e) {
        message = 'Unexpected error: ' + e.getMessage() + ' -- '+e.getLineNumber();
    }
    return message;
}

/**
 * Name: updateCollection
 * Description: Used for the updating the collection metadata along with collection banner
 */
@AuraEnabled
public static String updateCollection(String collectionId, String name, String imageUrls) {
    String message;
    try {
        // Fetch the collection to be updated
        MSD_CORE_HEQ_Collection__c collectionToUpdate = [
            SELECT Id, MSD_CORE_Collection_Name__c, MSD_CORE_Header_Image_Link__c, MSD_CORE_Account_Executive__c
            FROM MSD_CORE_HEQ_Collection__c
            WHERE Id = :collectionId AND MSD_CORE_Account_Executive__c = :UserInfo.getUserId()
            LIMIT 1
        ];
        
        if (collectionToUpdate == null) {
            message = 'Collection not found or does not belong to the current user.';
            return message;
        }
        
        // Check for duplicate names
        List<MSD_CORE_HEQ_Collection__c> existingCollections = [
            SELECT Id
            FROM MSD_CORE_HEQ_Collection__c
            WHERE MSD_CORE_Collection_Name__c = :name AND Id != :collectionId AND MSD_CORE_Account_Executive__c = :UserInfo.getUserId()
        ];
        
        if (!existingCollections.isEmpty()) {
            message = 'Repeated Name';
            return message;
        }
        
        // Update collection fields
        collectionToUpdate.MSD_CORE_Collection_Name__c = name;
        collectionToUpdate.MSD_CORE_Header_Image_Link__c = imageUrls;
        update collectionToUpdate;

        // Re-share updated collection with associated customers
        List<MSD_CORE_HEQ_Customer_Collection__c> customerCollections = [
            SELECT Id, MSD_CORE_Customer_Id__c, MSD_CORE_isActive__c 
            FROM MSD_CORE_HEQ_Customer_Collection__c 
            WHERE MSD_CORE_Collection_Id__c = :collectionId AND MSD_CORE_isActive__c = true
        ];
        
        if (!customerCollections.isEmpty()) {
            List<Id> customerAccountIds = new List<Id>();
            for (MSD_CORE_HEQ_Customer_Collection__c custCol : customerCollections) {
                customerAccountIds.add(custCol.MSD_CORE_Customer_Id__c);
            }

            // Fetch existing ContentDocumentLinks and update them if necessary
            List<ContentDocumentLink> documentLinks = new List<ContentDocumentLink>();
            List<Id> contentDocumentIds = new List<Id>();

            // Assume imageUrls is in ContentVersion format, fetch its ContentDocumentId
            List<ContentVersion> contentVersions = [
                SELECT ContentDocumentId
                FROM ContentVersion 
                WHERE Id = :imageUrls AND IsMajorVersion = TRUE AND IsLatest  = TRUE 
            ];
            if (!contentVersions.isEmpty()) {
                contentDocumentIds.add(contentVersions[0].ContentDocumentId);
            }

            // Remove any existing document links for this collection that no longer match updated content
            List<ContentDocumentLink> existingLinks = [
                SELECT Id, LinkedEntityId, ContentDocumentId
                FROM ContentDocumentLink
                WHERE LinkedEntityId IN :customerAccountIds AND ContentDocumentId IN :contentDocumentIds
            ];
            
            // Identify new document links and link them to updated collection
            Set<String> existingLinkSet = new Set<String>();
            for (ContentDocumentLink existingLink : existingLinks) {
                existingLinkSet.add(existingLink.LinkedEntityId + '-' + existingLink.ContentDocumentId);
            }

            for (Id accountId : customerAccountIds) {
                for (Id contentDocumentId : contentDocumentIds) {
                    String uniqueKey = accountId + '-' + contentDocumentId;
                    if (!existingLinkSet.contains(uniqueKey)) {
                        ContentDocumentLink docLink = new ContentDocumentLink();
                        docLink.LinkedEntityId = accountId;
                        docLink.ContentDocumentId = contentDocumentId;
                        documentLinks.add(docLink);
                    }
                }
            }

            if (!documentLinks.isEmpty()) {
                insert documentLinks;
            }

            // Optionally, notify customers about the updated collection (e.g., via email)
            message = 'Success';
        } else {
            message = 'Success';
        }
    } catch (DmlException e) {
        message = 'DML Error: ' + e.getMessage();
    } catch (Exception e) {
        message = 'Unexpected error: ' + e.getMessage();
    }

    return message;
}

/**
 * Name: duplicateCollection
 * Description: Used for the duplicate the collection record
 */
@AuraEnabled 
public static Map<String, Object> duplicateCollection(String collectionId, String newName, String versionId) {
    Map<String, Object> result = new Map<String, Object>();
    List<String> newResourceIds = new List<String>();
    try {
        // Query the original collection to duplicate
        MSD_CORE_HEQ_Collection__c originalCollection = [
            SELECT Id, MSD_CORE_Collection_Name__c, MSD_CORE_Header_Image_Link__c, MSD_CORE_Account_Executive__c
            FROM MSD_CORE_HEQ_Collection__c
            WHERE Id = :collectionId AND MSD_CORE_Account_Executive__c = :UserInfo.getUserId()
            LIMIT 1
        ];
        
        // Check if the original collection exists
        if (originalCollection == null) {
            throw new AuraHandledException('Original collection not found or does not belong to the current user.');
        }
        
        // Check for existing collections with the new name
        List<MSD_CORE_HEQ_Collection__c> existingCollections = [
            SELECT Id
            FROM MSD_CORE_HEQ_Collection__c
            WHERE MSD_CORE_Collection_Name__c = :newName AND MSD_CORE_Account_Executive__c = :UserInfo.getUserId()
        ];
        
        if (!existingCollections.isEmpty()) {
            throw new AuraHandledException('A collection with the provided name already exists.');
        }
        
        // Create a new collection with the specified name and image URLs
        MSD_CORE_HEQ_Collection__c newCollection = new MSD_CORE_HEQ_Collection__c(
            MSD_CORE_Collection_Name__c = newName,
            MSD_CORE_Header_Image_Link__c = versionId,
            MSD_CORE_Account_Executive__c = originalCollection.MSD_CORE_Account_Executive__c
        );
        
        // Insert the new collection record
        insert newCollection;
        
        // Query to get ContentDocumentIds linked to the original collection
        List<ContentDocumentLink> originalDocLinks = [
            SELECT ContentDocumentId
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :collectionId
        ];
        
        // Extract ContentDocumentIds
        Set<Id> contentDocumentIds = new Set<Id>();
        for (ContentDocumentLink cdl : originalDocLinks) {
            contentDocumentIds.add(cdl.ContentDocumentId);
        }
        
        // Create new ContentDocumentLinks for the new collection
        List<ContentDocumentLink> newCDLs = new List<ContentDocumentLink>();
        for (Id docId : contentDocumentIds) {
            ContentDocumentLink cdl = new ContentDocumentLink(
                LinkedEntityId = newCollection.Id,
                ContentDocumentId = docId,
                ShareType = 'V'
            );
            newCDLs.add(cdl);
            newResourceIds.add(cdl.Id);
        }
        
        // Insert new ContentDocumentLinks
        insert newCDLs;
        
        List<MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper> lstofContentDocLinks = new List<MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper>();
        
        System.debug('### Calling the linkShadowContentDocumentToCollection newCDLs '+newCDLs);
        MSD_CORE_HEQ_ReportingDataModelHelper.linkShadowContentDocumentToCollection(newCDLs);			
        
        
        result.put('success', true);
        result.put('message', 'Success: New collection created with ID ' + newCollection.Id + ' and ' + contentDocumentIds.size() + ' resources linked.');
        result.put('newCollectionId', newCollection.Id);
        result.put('newResourceIds', new List<Id>(contentDocumentIds));
        
    } catch (Exception e) {
        result.put('success', false);
        result.put('message', 'Error: ' + e.getMessage());
    }
    
    return result;
}

/**
 * Name: getExistingCopiesCount
 * Description: Used for the get the existing collection count
 */
@AuraEnabled
public static Integer getExistingCopiesCount(String nameLike) {
    String likePattern = 'Copy of ' + nameLike + '%';
    List<MSD_CORE_HEQ_Collection__c> collections = [
        SELECT Id 
        FROM MSD_CORE_HEQ_Collection__c 
        WHERE MSD_CORE_Collection_Name__c LIKE :likePattern 
        AND MSD_CORE_Account_Executive__c = :UserInfo.getUserId()
    ];
    return collections.size();
}

/**
 * Name: addResourceToCollection
 * Description: Use to add resources to the collection
 */
@AuraEnabled
public static string addResourceToCollection(String collectionId, String resourceId){
    try {
        String returnmessage;
        List<String> documentIds = new List<String>{resourceId};
        returnmessage = saveResourcesInCollection(collectionId, documentIds);

        if(returnmessage == 'Already added!') {
            returnmessage = 'Resource already mapped!';
        } else if(returnmessage == 'success'){
            MSD_CORE_HEQ_Collection__c collection = [SELECT Id, Name, MSD_CORE_Collection_Name__c FROM MSD_CORE_HEQ_Collection__c WHERE Id =: collectionId LIMIT 1];
            returnmessage = collection.MSD_CORE_Collection_Name__c;
        } 
        return returnmessage;
    } catch (Exception e) {
        throw new AuraHandledException(e.getMessage() +'----'+ e.getLineNumber());
    }
}

/**
 * Name: getSharedCustomer
 * Description: Use to get shared customer
 */
@AuraEnabled
public static List<Map<String, Object>> getSharedCustomer(String collectionId) {
    
    List<Map<String, Object>> resultList = new List<Map<String, Object>>();
    Map<Id, User> userMap = new Map<Id, User>();
    Map<Id, Boolean> isInvitedMap = new Map<Id, Boolean>();
    List<Id> nonPortalAccountIds = new List<Id>();
    List<Id> portalAccountIds = new List<Id>();
    Map<Id, String> lastAccessedDateMap = new Map<Id, String>();
    try {
        List<MSD_CORE_HEQ_Customer_Collection__c> customercollection = [SELECT Id, Name, MSD_CORE_Last_accessed_date__c, MSD_CORE_isActive__c, MSD_CORE_Collection_Id__c, MSD_CORE_Customer_Id__c FROM MSD_CORE_HEQ_Customer_Collection__c WHERE MSD_CORE_Collection_Id__c =: collectionId AND MSD_CORE_isActive__c = true];
        List<Id> personaccids = new List<Id>();
        if (customercollection.size() > 0) {
            
            for (MSD_CORE_HEQ_Customer_Collection__c col : customercollection) {
                personaccids.add(col.MSD_CORE_Customer_Id__c);
                lastAccessedDateMap.put(col.MSD_CORE_Customer_Id__c, col.MSD_CORE_Last_accessed_date__c != null ? col.MSD_CORE_Last_accessed_date__c.format('MM/dd/yyyy, hh:mm a') : null);
            }
            List<Id> accountIds = MSD_CORE_FBEAccountMappingHelper.getFBEAccountMapping(UserInfo.getUserId());
            if (accountIds.isEmpty()) {
                return resultList;
            }
            
            List<Account> accountList = [SELECT Id, Name, FirstName, LastName, IsPersonAccount, IsCustomerPortal, MSD_CORE_HEQ_Email__c 
                                        FROM Account 
                                        WHERE Id IN :accountIds];
            for (Account acc : accountList) {
                if (acc.IsPersonAccount && !acc.IsCustomerPortal) {
                    nonPortalAccountIds.add(acc.Id);
                }
                if(acc.IsPersonAccount && acc.IsCustomerPortal){
                    portalAccountIds.add(acc.Id);
                }
            }

            for (User u : [SELECT Id, FirstName, LastName, Name, Email, LastLoginDate, AccountId FROM User WHERE AccountId IN :portalAccountIds]) {
                userMap.put(u.AccountId, u);
            }

            if (!nonPortalAccountIds.isEmpty()) {
                for (MSD_CORE_HEQ_UserPreference__c customObject : [SELECT MSD_CORE_Account__c, MSD_CORE_Is_Invited__c FROM MSD_CORE_HEQ_UserPreference__c WHERE MSD_CORE_Account__c IN :nonPortalAccountIds]) {
                    isInvitedMap.put(customObject.MSD_CORE_Account__c, customObject.MSD_CORE_Is_Invited__c);
                }
            }
            
            List<Account> acclist = [SELECT Id, Name, IsCustomerPortal, IsPersonAccount, FirstName, LastName, MSD_CORE_HEQ_Email__c FROM Account WHERE Id =: personaccids];
            for(Account acc : acclist) {
                Map<String, Object> resultMap = new Map<String, Object>();

                if (acc.IsPersonAccount && acc.IsCustomerPortal) {
                    User personUser = userMap.get(acc.Id);
                    if (personUser != null) {
                        resultMap.put('Id', personUser.Id);
                        resultMap.put('FirstName', personUser.FirstName);
                        resultMap.put('LastName', personUser.LastName);
                        resultMap.put('Name', personUser.Name);
                        resultMap.put('Email', personUser.Email);
                        resultMap.put('LastLoginDate', personUser.LastLoginDate);
                        resultMap.put('LastAccessedDate', lastAccessedDateMap.get(acc.Id));
                        resultMap.put('IsRegister', true);
                        resultMap.put('AccountName', acc.Name);
                    }
                } else {
                    resultMap.put('Id', acc.Id);
                    resultMap.put('FirstName', acc.FirstName);
                    resultMap.put('LastName', acc.LastName);
                    resultMap.put('Name', acc.Name);
                    resultMap.put('Email', acc.MSD_CORE_HEQ_Email__c);
                    resultMap.put('IsRegister', false);
                    
                    Boolean isInvited = isInvitedMap.get(acc.Id);
                    resultMap.put('isInvited', isInvited != null ? isInvited : false);
                }
                resultList.add(resultMap);
            }
            System.debug('resultList>>>>'+resultList);
        }
    } catch (Exception e) {
        System.debug('Error getSharedCustomer ::>'+e.getMessage() +'---'+e.getLineNumber());
        resultList = new List<Map<String, Object>> ();
    }
    return resultList;
}

/**
 * Name: shareCollection
 * Description: Use to share the collection
 */
@AuraEnabled
public static String shareCollection(String customerData, String collectionId) {
    String returnmessage = '';
    List<Id> customerIds = new List<Id>();
    List<Id> personaccountIds = new List<Id>();

    try {
        System.debug('### customerData>>>>'+customerData);
        List<CustomerData> customers = (List<CustomerData>) JSON.deserialize(customerData, List<CustomerData>.class);
        System.debug('### customers '+customers );
        System.debug('### collectionId '+collectionId );
    
        for (CustomerData customer : customers) {
            if (customer.isregister == 'true') {
                customerIds.add(customer.id);
                System.debug('customerIds==>>' + customerIds);
            } else {
                personaccountIds.add(customer.id);
                System.debug('personaccountIds==>>' + personaccountIds);
            }
        }

        List<User> userlist = [SELECT Id, Firstname, Lastname, Name, Email, AccountId FROM User WHERE Id =: customerIds];
        
        List<MSD_CORE_HEQ_Customer_Collection__c> collectionlist = new List<MSD_CORE_HEQ_Customer_Collection__c>();
        
        // Register Acc
        List<Id> accountIds = new List<Id>();

        // Un-Register Acc
        List<Id> unregaccountIds = new List<Id>();

        List<Account> accounts = [SELECT Id FROM Account WHERE Id IN :personaccountIds];

        List<MSD_CORE_HEQ_Customer_Collection__c> existingCollections = [SELECT Id, MSD_CORE_Collection_Id__c, MSD_CORE_Customer_Id__c, MSD_CORE_isActive__c, MSD_CORE_Last_Shared_Date__c 
            FROM MSD_CORE_HEQ_Customer_Collection__c 
            WHERE MSD_CORE_Collection_Id__c = :collectionId AND MSD_CORE_Customer_Id__c IN :personaccountIds];

        Map<Id, MSD_CORE_HEQ_Customer_Collection__c> collectionMap = new Map<Id, MSD_CORE_HEQ_Customer_Collection__c>();
        for (MSD_CORE_HEQ_Customer_Collection__c col : existingCollections) {
            collectionMap.put(col.MSD_CORE_Customer_Id__c, col);
        }

        List<MSD_CORE_HEQ_Customer_Collection__c> collectionListToUpdate = new List<MSD_CORE_HEQ_Customer_Collection__c>();

        for (Account acc : accounts) {
            unregaccountIds.add(acc.Id);
            if (collectionMap.containsKey(acc.Id)) {
                MSD_CORE_HEQ_Customer_Collection__c existingCollection = collectionMap.get(acc.Id);
                
                if(existingCollection.MSD_CORE_isActive__c){
                    returnmessage = 'Already Shared!';
                    return returnmessage;
                } else {
                    existingCollection.MSD_CORE_isActive__c = true;
                    existingCollection.MSD_CORE_Last_Shared_Date__c = System.now();
                }
                collectionListToUpdate.add(existingCollection);
            } else {
                MSD_CORE_HEQ_Customer_Collection__c newCollection = new MSD_CORE_HEQ_Customer_Collection__c();
                newCollection.MSD_CORE_Collection_Id__c = collectionId;
                newCollection.MSD_CORE_Customer_Id__c = acc.Id;
                newCollection.MSD_CORE_isActive__c = true;
                newCollection.MSD_CORE_Last_Shared_Date__c = System.now();
                collectionlist.add(newCollection);
            }
        }
        if (!collectionListToUpdate.isEmpty()) {
            update collectionListToUpdate;
        }

        // Register
        for (User user : userlist) {
            if (user.AccountId != null) {
                accountIds.add(user.AccountId);
            }
        }

        List<MSD_CORE_HEQ_Customer_Collection__c> existingCollections1 = [SELECT Id, MSD_CORE_Collection_Id__c, MSD_CORE_Customer_Id__c, MSD_CORE_isActive__c 
            FROM MSD_CORE_HEQ_Customer_Collection__c 
            WHERE MSD_CORE_Collection_Id__c = :collectionId AND MSD_CORE_Customer_Id__c IN :accountIds];

        Map<Id, MSD_CORE_HEQ_Customer_Collection__c> collectionMap1 = new Map<Id, MSD_CORE_HEQ_Customer_Collection__c>();
        for (MSD_CORE_HEQ_Customer_Collection__c collection : existingCollections1) {
            collectionMap1.put(collection.MSD_CORE_Customer_Id__c, collection);
        }

        List<MSD_CORE_HEQ_Customer_Collection__c> collectionsToUpdate = new List<MSD_CORE_HEQ_Customer_Collection__c>();

        for (User user : userlist) {
            if (user.AccountId != null) {
                MSD_CORE_HEQ_Customer_Collection__c existingCollection = collectionMap1.get(user.AccountId);
                
                if (existingCollection != null) {
                    if(existingCollection.MSD_CORE_isActive__c){
                        returnmessage = 'Already Shared!';
                        return returnmessage;
                    } else {
                        existingCollection.MSD_CORE_isActive__c = true;
                        existingCollection.MSD_CORE_Last_Shared_Date__c = System.now();
                    }
                    collectionsToUpdate.add(existingCollection);
                } else {
                    MSD_CORE_HEQ_Customer_Collection__c newCollection = new MSD_CORE_HEQ_Customer_Collection__c();
                    newCollection.MSD_CORE_Collection_Id__c = collectionId;
                    newCollection.MSD_CORE_Customer_Id__c = user.AccountId;
                    newCollection.MSD_CORE_isActive__c = true;
                    newCollection.MSD_CORE_Last_Shared_Date__c = System.now();
                    collectionlist.add(newCollection);
                }
            }
        }

        if (!collectionsToUpdate.isEmpty()) {
            update collectionsToUpdate;
        }

        if(!collectionlist.isEmpty()){
            insert collectionlist;
        }
        
        List<String> resourceName = new List<String>();
        
        List<ContentDocumentLink> documents = [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId =: collectionId];
        List<Id> contentdoocumentIds = new List<Id>();
        for (ContentDocumentLink doc : documents) {
            contentdoocumentIds.add(doc.ContentDocumentId);
        }
        
        for (ContentVersion cv : [SELECT Id, Title FROM ContentVersion WHERE ContentDocumentId =: contentdoocumentIds AND IsMajorVersion = TRUE AND IsLatest  = TRUE ]) {
            resourceName.add(cv.Title);
        }
        
        List<ContentDocumentLink> documentLinks = new List<ContentDocumentLink>();
        List<ContentDocumentLink> lstOfdocumentLinksExisting = new List<ContentDocumentLink>();
        System.debug('### accountIds '+accountIds );
        System.debug('### unregaccountIds '+unregaccountIds );
        System.debug('### contentdoocumentIds '+contentdoocumentIds );
        
        // Register User
        List<ContentDocumentLink> existingLinks = [
            SELECT Id, LinkedEntityId, ContentDocumentId 
            FROM ContentDocumentLink 
            WHERE LinkedEntityId IN :accountIds 
            AND ContentDocumentId IN :contentdoocumentIds
        ];
        Set<String> existingLinksSet = new Set<String>();
        for (ContentDocumentLink link : existingLinks) {
            existingLinksSet.add(link.LinkedEntityId + '-' + link.ContentDocumentId);
            lstOfdocumentLinksExisting.add(link);
        }
        System.debug('### lstOfdocumentLinksExisting '+lstOfdocumentLinksExisting );
        for (Id accountId : accountIds) {
            for (Id documentId : contentdoocumentIds) {
                String uniqueKey = accountId + '-' + documentId;
                if (!existingLinksSet.contains(uniqueKey)) {
                    ContentDocumentLink docLink = new ContentDocumentLink();
                    docLink.LinkedEntityId = accountId;
                    docLink.ContentDocumentId = documentId;
                    docLink.Visibility = 'AllUsers';
                    documentLinks.add(docLink);
                } else {
                    System.debug('Link already exists');
                }
            }
        }

        // Un-Register User
        List<ContentDocumentLink> cdlinkunregisteruser = unregisterUserDocumentLink(unregaccountIds,contentdoocumentIds);
        lstOfdocumentLinksExisting.addAll(cdlinkunregisteruser);
        System.debug('lstOfdocumentLinksExisting>>>'+lstOfdocumentLinksExisting);
        System.debug('lstOfdocumentLinksExisting>>>'+lstOfdocumentLinksExisting.size());

        List<Id> allcustomerids = new List<Id>();
        allcustomerids.addAll(accountIds);
        allcustomerids.addAll(personaccountIds);
        Set<Id> accountIdsSet = new Set<Id>(allcustomerids);

        List<MSD_CORE_HEQ_Collection__c> collectionbanner = [SELECT Id, MSD_CORE_Header_Image_Link__c FROM MSD_CORE_HEQ_Collection__c WHERE Id =: collectionId];
        List<ContentVersion> cdbannerdocids = new List<ContentVersion>();
        if (collectionbanner.size()>0) {
            if (collectionbanner[0].MSD_CORE_Header_Image_Link__c != null || collectionbanner[0].MSD_CORE_Header_Image_Link__c != '') {
                cdbannerdocids = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id =: collectionbanner[0].MSD_CORE_Header_Image_Link__c AND IsMajorVersion = TRUE AND IsLatest  = TRUE ];
            }
        }

        List<Id> lstOfCDIdsForBanners = new List<Id>();

        // Collection Banner
        if (cdbannerdocids.size()>0) {
            Set<Id> contentDocumentIdSet = new Set<Id>();
            contentDocumentIdSet.add(cdbannerdocids[0].ContentDocumentId);
            List<ContentDocumentLink> existingcdLinks = [SELECT LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId IN :accountIdsSet AND ContentDocumentId IN :contentDocumentIdSet];
            Set<String> existingLinkKeys = new Set<String>();
            for (ContentDocumentLink existingLink : existingcdLinks) {
                existingLinkKeys.add(existingLink.LinkedEntityId + '-' + existingLink.ContentDocumentId);
            }
            for (Id accountId : allcustomerids) {
                String currentKey = accountId + '-' + cdbannerdocids[0].ContentDocumentId;
                if (!existingLinkKeys.contains(currentKey)) {
                    ContentDocumentLink docLink = new ContentDocumentLink();
                    docLink.LinkedEntityId = accountId;
                    docLink.ContentDocumentId = cdbannerdocids[0].ContentDocumentId;
                    docLink.Visibility = 'AllUsers';
                    lstOfCDIdsForBanners.add(cdbannerdocids[0].ContentDocumentId);
                    documentLinks.add(docLink);
                }
            }
        }

        if (!documentLinks.isEmpty()) {
            insert documentLinks;
        }
        
        List<MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper> lstofContentDocLinks = new List<MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper>();
        
        for(ContentDocumentLink rec : documentLinks) {
            if(!lstOfCDIdsForBanners.contains(rec.ContentDocumentId)) {
                MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper recWrapper = new MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper();
                recWrapper.collectionId = collectionId;
                recWrapper.contentDocLink = rec;
                lstofContentDocLinks.add(recWrapper);
            }            
        }
        for(ContentDocumentLink rec : lstOfdocumentLinksExisting) {
            MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper recWrapper = new MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper();
            recWrapper.collectionId = collectionId;
            recWrapper.contentDocLink = rec;
            lstofContentDocLinks.add(recWrapper);
        }
        System.debug('### Calling the createShadowContentDocumentLink lstofContentDocLinks '+lstofContentDocLinks);
        System.debug('### Calling the createShadowContentDocumentLink lstofContentDocLinks size '+lstofContentDocLinks.size());
        MSD_CORE_HEQ_ReportingDataModelHelper.createShadowContentDocumentLink(lstofContentDocLinks);
        
        String resourceNamesFormatted = '<ul>';
        for (String res : resourceName) {
            resourceNamesFormatted += '<li>' + res + '</li>';
        }
        resourceNamesFormatted += '</ul>';
        
        /* Fetch Health EQ Application Settings */
        MSD_CORE_HEQ_Portal_Setting__mdt[] heqSettings = [select id, MSD_CORE_HEQ_ORG_Wide_Address__c, DeveloperName from MSD_CORE_HEQ_Portal_Setting__mdt where DeveloperName='MSD_CORE_Health_EQ_Portal'];
        String orgwideadd = heqSettings[0].MSD_CORE_HEQ_ORG_Wide_Address__c;
        
        String collectionname = [SELECT Id, MSD_CORE_Collection_Name__c FROM MSD_CORE_HEQ_Collection__c WHERE Id =: collectionId LIMIT 1].MSD_CORE_Collection_Name__c;
        
        EmailTemplate emailTemplate = [SELECT Id, Body, Subject, HtmlValue FROM EmailTemplate WHERE Name = 'MSD_CORE_HEQ_Share_Collection'  LIMIT 1];
        if (emailTemplate == null) {
            return 'Email template not found.';
        } else {
            
            User aeuser = [SELECT Id, Name, Firstname, Lastname FROM User WHERE Id=: UserInfo.getUserId() LIMIT 1];
            for(User us : userlist) {
                String emailBody = emailTemplate.HtmlValue
                    .replace('{aeName}', aeuser.FirstName + ' ' +aeuser.LastName)
                    .replace('{customerName}', us.FirstName + ' ' +us.LastName)
                    .replace('{resourceName}', resourceNamesFormatted)
                    .replace('{collectionName}', collectionname)
                    .replace('{loginBtn}', '<a href="' + System.Label.MSD_CORE_HEQ_PortalLogin + '" style="display: inline-block; color: #FFFFFF; text-decoration: none; font-size: 14px; font-weight: 700; line-height: 20px; text-align: center; background-color: #00857C; padding: 8px 16px; border-radius: 5px; font-family: Arial, sans-serif;">Login</a>')
                    .replace('{privacyLink}', '<a href="' + System.Label.MSD_CORE_HEQ_PrivacyLink + '"> Merck Privacy Statement. </a>');
                
                String formattedSubject = emailTemplate.Subject.replace('{aeName}', aeUser.Name);
                
                /* Send the email */
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                email.setToAddresses(new String[] {us.Email});
                email.setSubject(formattedSubject);
                email.setHtmlBody(emailBody);
                email.setSaveAsActivity(false);
                
                OrgWideEmailAddress[] owea = [SELECT Id FROM OrgWideEmailAddress WHERE Address = :orgwideadd LIMIT 1];
                if (!owea.isEmpty()) {
                    email.setOrgWideEmailAddressId(owea[0].Id);
                }
                
                Messaging.sendEmail(new Messaging.SingleEmailMessage[] {email});
            }
        }

        if(personaccountIds.size()>0){
            User aeuser = [SELECT Id, Name, Firstname, Lastname FROM User WHERE Id=: UserInfo.getUserId() LIMIT 1];
            for (Account acc : [SELECT Id, FirstName, LastName, MSD_CORE_HEQ_Email__c FROM Account WHERE Id =: personaccountIds]) {
                MSD_CORE_HEQ_AuthController.sendRegistrationInvite(acc.Id);
            }
        }
        
        returnmessage = 'Success';
    } catch (Exception e) {
        System.debug('Error shareCollection ::>'+e.getMessage() +'---'+e.getLineNumber());

        String logMessage = ''
            + '=== ERROR LOG ===\n'
            + 'Timestamp       : ' + String.valueOf(Datetime.now()) + '\n'
            + 'Functionality   : Share Collection - shareCollection()\n'
            + 'Error Message   : ' + e.getMessage() + '\n'
            + 'Line Number     : ' + String.valueOf(e.getLineNumber()) + '\n'
            + 'Collection ID: ' + collectionId + '\n'
            + 'Customer Data: ' + customerData + '\n'
            + 'Exception Type  : ' + e.getTypeName() + '\n'
            + 'Stack Trace     : ' + e.getStackTraceString() + '\n'
            + '==================';
        MSD_CORE_HEQ_SystemLoggerService.logEvent('Share Collection - shareCollectionMethod', 'Error', 'Failed', logMessage, '');

        returnmessage = 'Error ::>' +e.getMessage() + '---' +e.getLineNumber();
    }

    //General Request Logger
    String payload = 
        '=== Request LOG ===\n' +
        'Timestamp: ' + String.valueOf(Datetime.now()) + '\n' +
        'Functionality   : Share Collection - shareCollection()\n' +
        'Collection ID: ' + collectionId + '\n' +
        'Customer Data: ' + customerData + '\n' +
        'Customer IDs: ' + String.join(customerIds, ', ') + '\n' +
        'Person Account IDs: ' + String.join(personaccountIds, ', ') + '\n'
        + '==================';

    MSD_CORE_HEQ_SystemLoggerService.logEvent('Share Collection - shareCollectionMethod', 'Request', 'Success', payload, '');

    return returnmessage;
}

/**
* Name: unregisterUserDocumentLink
* Description: Create ContentDocumentLink Record for the Un-register user
*/
public static List<ContentDocumentLink> unregisterUserDocumentLink(List<Id> unregaccountIds, List<Id> contentdoocumentIds) {
    try {
        System.debug('unregaccountIds>>>'+unregaccountIds);
        System.debug('contentdoocumentIds>>>'+contentdoocumentIds);
        List<ContentDocumentLink> lstOfdocumentLinksExisting = new List<ContentDocumentLink>();
        List<ContentDocumentLink> documentLinks = new List<ContentDocumentLink>();
        List<ContentDocumentLink> existingLinksunregister = [
            SELECT Id, LinkedEntityId, ContentDocumentId 
            FROM ContentDocumentLink 
            WHERE LinkedEntityId IN :unregaccountIds 
            AND ContentDocumentId IN :contentdoocumentIds
        ];
        Set<String> existingLinksSetUnregister = new Set<String>();
        if(existingLinksunregister.size()>0){
            for (ContentDocumentLink link : existingLinksunregister) {
                existingLinksSetUnregister.add(link.LinkedEntityId + '-' + link.ContentDocumentId);
                lstOfdocumentLinksExisting.add(link);
            }
        }
        System.debug('### lstOfdocumentLinksExisting '+lstOfdocumentLinksExisting );
        if(unregaccountIds.size()>0){
            for (Id accountId : unregaccountIds) {
                for (Id documentId : contentdoocumentIds) {
                    String uniqueKey = accountId + '-' + documentId;
                    if (!existingLinksSetUnregister.contains(uniqueKey)) {
                        ContentDocumentLink docLink = new ContentDocumentLink();
                        docLink.LinkedEntityId = accountId;
                        docLink.ContentDocumentId = documentId;
                        documentLinks.add(docLink);
                    } else {
                        System.debug('Link already exists');
                    }
                }
            }
        }
        System.debug('documentLinks>>>'+documentLinks);
        if(documentLinks.size()>0){
            Database.insert(documentLinks, false);
        }
        System.debug('lstOfdocumentLinksExisting>>'+lstOfdocumentLinksExisting);
        return lstOfdocumentLinksExisting;
    } catch(Exception e) {
        System.debug('Error In unregisterUserDocumentLink >>'+e.getMessage()+ '----'+e.getLineNumber());
        return new List<ContentDocumentLink>();
    }
}

/**
* Name: unShareCollection
* Description: Use to get shared customer
*/
@AuraEnabled
public static String unShareCollection(String customerId, String collectionId, String unregistercustomer) {
    String returnmessage;
    try {
        System.debug('****unShareCollection*****');

        if (unregistercustomer != null) {
            MSD_CORE_HEQ_Customer_Collection__c extcolunregister = [SELECT Id, MSD_CORE_Collection_Id__c, MSD_CORE_Customer_Id__c, MSD_CORE_isActive__c FROM MSD_CORE_HEQ_Customer_Collection__c WHERE MSD_CORE_Collection_Id__c =: collectionId AND MSD_CORE_Customer_Id__c =: unregistercustomer LIMIT 1];
            extcolunregister.MSD_CORE_isActive__c = false;
            update extcolunregister;
            return 'Success';
        }

        // Person Account
        Id personAccount = [SELECT Id, AccountId FROM User WHERE Id =: customerId].AccountId;
        
        // Customer Collection
        MSD_CORE_HEQ_Customer_Collection__c extcol = [SELECT Id, MSD_CORE_Collection_Id__c, MSD_CORE_Customer_Id__c, MSD_CORE_isActive__c FROM MSD_CORE_HEQ_Customer_Collection__c WHERE MSD_CORE_Collection_Id__c =: collectionId AND MSD_CORE_Customer_Id__c =: personAccount LIMIT 1];
        extcol.MSD_CORE_isActive__c = false;
        
        // Storing All Collection id except collectionId(mycollection)
        Set<Id> setOfCollIdsExceptUnshareCollection = new Set<Id>();
        for(MSD_CORE_HEQ_Collection__c col: [SELECT Id, Name FROM MSD_CORE_HEQ_Collection__c WHERE Id !=:collectionId]){
            setOfCollIdsExceptUnshareCollection.add(col.Id);
        }
        
        // Getting all the shared customer collection except unshare collection with personaccoumt
        Set<Id> setOfCollIdsExceptUnshareCollectionFinal = new Set<Id>();
        for(MSD_CORE_HEQ_Customer_Collection__c rec : [SELECT Id, MSD_CORE_Collection_Id__c, MSD_CORE_Customer_Id__c, MSD_CORE_isActive__c FROM MSD_CORE_HEQ_Customer_Collection__c WHERE MSD_CORE_Collection_Id__c IN: setOfCollIdsExceptUnshareCollection AND MSD_CORE_Customer_Id__c =: personAccount AND MSD_CORE_isActive__c = true]) {
            setOfCollIdsExceptUnshareCollectionFinal.add(rec.MSD_CORE_Collection_Id__c);
        }
        System.debug('### setOfCollIdsExceptUnshareCollectionFinal '+setOfCollIdsExceptUnshareCollectionFinal);
        
        Set<Id> allDocLinksWithUser = new Set<Id>();
        if (setOfCollIdsExceptUnshareCollectionFinal.size() > 0) {
            Set<Id> mainDocLinks = new Set<Id>();
            for(ContentDocumentLink rec : [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId IN : setOfCollIdsExceptUnshareCollectionFinal]) {
                mainDocLinks.add(rec.ContentDocumentId);
                System.debug('### rec.ContentDocumentId '+rec.ContentDocumentId);                
            }
            System.debug('### mainDocLinks '+mainDocLinks);
            
            for(ContentDocumentLink rec : [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE ContentDocumentId = :mainDocLinks and linkedEntityid =:personAccount]) {
                allDocLinksWithUser.add(rec.ContentDocumentId);                
            }
        }
        
        Set<Id> setOfUserCollDocLinks = new Set<Id>();
        for(ContentDocumentLink rec : [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :collectionId ]) {
            setOfUserCollDocLinks.add(rec.ContentDocumentId);
        }
        System.debug('### setOfUserCollDocLinks '+setOfUserCollDocLinks);
        
        Set<Id> deleteidset = new Set<Id>();
        
        for(Id idVal : allDocLinksWithUser){
            if(setOfUserCollDocLinks.contains(idVal)){
                deleteidset.add(idVal);
                setOfUserCollDocLinks.remove(idVal);
            }
        }
        System.debug('deleteidset>>>'+deleteidset);
        System.debug('setOfUserCollDocLinks>>'+setOfUserCollDocLinks);
        
        List<ContentDocumentLink> lstOfDocLinksToBeDeleted = [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE ContentDocumentId = :setOfUserCollDocLinks and linkedEntityid =:personAccount];
        System.debug('lstOfDocLinksToBeDeleted>>'+lstOfDocLinksToBeDeleted);
        if(lstOfDocLinksToBeDeleted.size() > 0) {
            Database.Delete (lstOfDocLinksToBeDeleted, false);
        }
        if(extcol != NULL) {
            update extcol;
        }            
        returnmessage = 'Success';
        System.debug('### Calling the deleteShadowCDL deleteShadowCDL '+collectionId);
        System.debug('### Calling the deleteShadowCDL customerId '+customerId);
        MSD_CORE_HEQ_ReportingDataModelHelper.deleteShadowCDL(collectionId, customerId);
    } catch (Exception e) {
        System.debug('Error shareCollection ::>'+e.getMessage() +'---'+e.getLineNumber());
        returnmessage = 'Error ::>' +e.getMessage() + '---' +e.getLineNumber();
    }
    return returnmessage;
}


/**
* Name: getImages
* Description: Used for the get the collection banner images
*/
@AuraEnabled
public static List<ContentWrapper> getImages() {
    List<ContentWrapper> result = new List<ContentWrapper>();
    try {
        List<ContentVersion> images = [
            SELECT Id, Title, FileType
            FROM ContentVersion 
            WHERE MSD_CORE_HEQ_Content_Type__c = 'Collection Banner Image' 
            AND MSD_CORE_Status__c = 'Approved for Distribution' 
            AND MSD_CORE_Is_Active__c = true AND IsMajorVersion = TRUE AND IsLatest  = TRUE 
        ];
        for (ContentVersion image : images) {
            ContentWrapper wrapper = new ContentWrapper();
            wrapper.id = image.Id;
            wrapper.title = image.Title;
            result.add(wrapper);
        }
    } catch (Exception e) {
        System.debug('Error in getImages: ' + e.getMessage());
    }
    return result;
}

/**
* Name: getResourceTitlesAndCodes
* Description: Used for the get the Resources Name and Resource Code for the individual collection(Popup box)
*/
@AuraEnabled
public static List<Map<String, String>> getResourceTitlesAndCodes(String collectionId) {
    try {
        // Prepare the result list
        List<Map<String, String>> result = new List<Map<String, String>>();
        
        // Check if the collectionId is valid
        if (String.isNotBlank(collectionId)) {
            // Get all ContentDocumentIds linked to the collection
            Set<Id> documentIds = new Set<Id>();
            for (ContentDocumentLink cd : [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId =: collectionId]) {
                documentIds.add(cd.ContentDocumentId);
            }
            
            // If there are document IDs, proceed to query ContentVersion
            if (!documentIds.isEmpty()) {
                // Query only the Title and Resource Code for each ContentVersion
                for (ContentVersion cv : [
                    SELECT ContentDocumentId, Title, MSD_CORE_Resource_Code__c 
                    FROM ContentVersion 
                    WHERE ContentDocumentId IN :documentIds 
                    AND MSD_CORE_Is_Active__c = true 
                    AND MSD_CORE_Is_Thumbnail__c = false AND IsMajorVersion = TRUE AND IsLatest  = TRUE 
                    AND (MSD_CORE_Status__c = 'Approved for Distribution' OR MSD_CORE_Status__c = 'Completed')
                ]   ) {
                    // Prepare the map for each result
                    Map<String, String> recordMap = new Map<String, String>();
                    recordMap.put('Title', cv.Title);
                    recordMap.put('ResourceCode', cv.MSD_CORE_Resource_Code__c);
                    result.add(recordMap);
                }
            }
        }
        
        // Return the result list
        return result;
        
    } catch (Exception e) {
        throw new CustomException(e.getMessage());
    }
}

/**
* Name: getResourceData
* Description: Used for the get the Resources Metadata
*/
@AuraEnabled
public static ContentVersion getResourceData(String resourceId) {
    return [SELECT Id, Description, Title, ContentDocumentId, MSD_CORE_HEQ_Is_Custom_Thumbnail__c, MSD_CORE_S3_Source_Path__c, FileType, MSD_CORE_Is_Thumbnail__c, MSD_CORE_HEQ_URL__c, MSD_CORE_Is_Active__c, MSD_CORE_Therapeutic_Area__c, MSD_CORE_Topic__c, MSD_CORE_Video_Resource__c, MSD_CORE_Expiration_Date__c, LastModifiedDate, MSD_CORE_Resource_Code__c, MSD_CORE_Fulfillment_Method__c, CreatedDate, MSD_CORE_New_Item__c, MSD_CORE_IsNewItem__c, MSD_CORE_Resource_Type__c, MSD_CORE_HEQ_Content_Type__c FROM ContentVersion WHERE Id =: resourceId AND MSD_CORE_Is_Active__c = true  AND IsMajorVersion = TRUE AND IsLatest  = TRUE 
    AND MSD_CORE_Is_Thumbnail__c = false
    AND (MSD_CORE_Status__c = 'Approved for Distribution' OR MSD_CORE_Status__c = 'Completed') LIMIT 1];
}

/**
* Name: getCollectionList
* Description: Used for the get the collection records
*/
@AuraEnabled
public static List<MSD_CORE_HEQ_Collection__c> getCollectionList(String collectionId) {
    return [SELECT Id, MSD_CORE_Collection_Name__c, MSD_CORE_Header_Image_Link__c, LastModifiedDate FROM MSD_CORE_HEQ_Collection__c WHERE MSD_CORE_Account_Executive__c = :UserInfo.getUserId() AND MSD_CORE_Status__c = true];
}

/**
* Name: recordDownloadAndPreview
* Description: 
*/
@AuraEnabled
public static void recordDownloadAndPreview(String resourceId, Boolean isDownload, String collectionIdParam) {
    try {
        List<ContentVersion> lstOfCV = new List<ContentVersion>();
        lstOfCV = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE ID=:resourceId AND IsMajorVersion = TRUE AND IsLatest  = TRUE ];
        String userId = UserInfo.getUserId();
        if(lstOfCV.size()>0 && lstOfCV[0].ContentDocumentId != NULL) {
            MSD_CORE_HEQ_ReportingDataModelHelper.createUserActivity(lstOfCV[0].ContentDocumentId, userId, isDownload, collectionIdParam);
        }
        
    } catch(Exception e) {
        System.debug('Exception Occurred : ' +e.getMessage());
        System.debug('Exception Stack Trace : ' +e.getStackTraceString());  
    }
    
}

/* Wrapper class */
public class ContentWrapper {
    @AuraEnabled
    public Id id { get; set; }
    @AuraEnabled
    public String title { get; set; }
    @AuraEnabled
    public String fileType { get; set; }
}

public class CollectionWrapper {
    @AuraEnabled
    public Id id { get; set; }
    @AuraEnabled
    public String name { get; set; }
    @AuraEnabled
    public String imageUrl { get; set; }
    @AuraEnabled
    public String createdDate { get; set; }
    @AuraEnabled
    public Integer resourceCount { get; set; }
    @AuraEnabled
    public String sharedBy { get; set; }
    @AuraEnabled
    public Integer sharedCollectionCount { get; set; }
    @AuraEnabled
    public String latestFileId { get; set; }
    @AuraEnabled
    public String collUpdate { get; set; } 
    @AuraEnabled
    public String custLastModified {get; set;}
    @AuraEnabled
    public String sharedOnDate{get; set;}
}

public class CustomerData {
    public String id;
    public String name;
    public String email;
    public String isregister;
}

public class CustomException extends Exception {}
}