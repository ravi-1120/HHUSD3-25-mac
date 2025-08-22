/**
* Component Name:      MSD_CORE_HEQ_SearchCategoryController
* Created By:          Ravi Modi (Focal CXM)
* Created Date:        18th July 2024
* @description:        Server side controller for hEQ_SearchCategory LWC component
* Test Class:          MSD_CORE_HEQ_SearchCategoryController
*/ 

public without sharing class MSD_CORE_HEQ_SearchCategoryController {
    
    /**
* Method Name  :   getSearchCategory
* @description :   Use to get HEQ Search Category Object Records 
* param        :   profile 
* @return      :   List<SearchCategoryWrapper>
* Created By   :   Devansh Shukla (Focal CXM)
* Modified By  :   Ravi Modi (Focal CXM)
* Created Date :   30th July 2024
*/
    @AuraEnabled
    public static List<SearchCategoryWrapper> getSearchCategory() {
        List<SearchCategoryWrapper> rootCategories = new List<SearchCategoryWrapper>();

        try {
            // Fetch current user details (Profile and AccountId)
            User currentUser = [
                SELECT Id, AccountId, Profile.Name
                FROM User
                WHERE Id = :UserInfo.getUserId()
                LIMIT 1
            ];
            String userProfileName = currentUser.Profile.Name;

            // Step 1: Fetch active search categories
            List<MSD_CORE_HEQ_Search_Category__c> searchCategoryRecords = [
                SELECT Id, Name, MSD_CORE_HEQ_IsActive__c, MSD_CORE_HEQ_Order__c,
                    MSD_CORE_HEQ_Parent_Category__c, MSD_CORE_HEQ_Parent_Category__r.Name,
                    MSD_CORE_HEQ_Profile__c
                FROM MSD_CORE_HEQ_Search_Category__c
                WHERE MSD_CORE_HEQ_IsActive__c = true
                ORDER BY MSD_CORE_HEQ_Parent_Category__c, MSD_CORE_HEQ_Order__c
            ];

            // Step 2: Prepare map of search categories relevant to the profile
            Map<Id, SearchCategoryWrapper> searchCategoryMap = new Map<Id, SearchCategoryWrapper>();
            Set<Id> searchCategoryIds = new Set<Id>();

            for (MSD_CORE_HEQ_Search_Category__c record : searchCategoryRecords) {
                if (record.MSD_CORE_HEQ_Profile__c == 'All' || record.MSD_CORE_HEQ_Profile__c == userProfileName) {
                    SearchCategoryWrapper wrapper = new SearchCategoryWrapper(
                        record.Id,
                        record.Name,
                        record.Name,
                        record.MSD_CORE_HEQ_Parent_Category__r != null ? record.MSD_CORE_HEQ_Parent_Category__r.Name : null
                    );
                    searchCategoryMap.put(record.Id, wrapper);
                    searchCategoryIds.add(record.Id);
                }
            }

            if (searchCategoryIds.isEmpty()) {
                // No search categories to process, return early
                return rootCategories;
            }

            // Step 3: Collect content document IDs relevant to the user
            Set<Id> userContentDocumentIds = new Set<Id>();

            List<ContentVersion> activeContentVersions;

            if (userProfileName == LABEL.MSD_CORE_HEQ_CustomerProfile) {
                // Customer Profile: Get ContentDocumentLinks linked to the user's Account
                if (currentUser.AccountId != null) {
                    List<ContentDocumentLink> userContentDocs = [
                        SELECT ContentDocumentId
                        FROM ContentDocumentLink
                        WHERE LinkedEntityId = :currentUser.AccountId
                    ];

                    for (ContentDocumentLink link : userContentDocs) {
                        userContentDocumentIds.add(link.ContentDocumentId);
                    }
                    
                    activeContentVersions = [
                        SELECT ContentDocumentId
                        FROM ContentVersion
                        WHERE ContentDocumentId IN :userContentDocumentIds
                        AND MSD_CORE_Is_Active__c = true
                        AND MSD_CORE_Status__c = 'Approved for Distribution'
                        AND IsLatest = true
                        AND IsMajorVersion = true
                    ];
                }
            } else {
                // Other Profiles: Get ContentDocumentLinks linked to search categories
                // List<ContentDocumentLink> allContentDocs = [
                //     SELECT ContentDocumentId
                //     FROM ContentDocumentLink
                //     WHERE LinkedEntityId IN :searchCategoryIds
                // ];

                // for (ContentDocumentLink link : allContentDocs) {
                //     userContentDocumentIds.add(link.ContentDocumentId);
                // }

                activeContentVersions = [
                    SELECT ContentDocumentId
                    FROM ContentVersion
                    WHERE MSD_CORE_Is_Active__c = true
                    AND MSD_CORE_Status__c = 'Approved for Distribution'
                    AND IsLatest = true
                    AND IsMajorVersion = true
                ];
            }

            // if (userContentDocumentIds.isEmpty()) {
            //     // No content documents to process, return early
            //     return rootCategories;
            // }

            // Step 4: Filter active, approved ContentDocumentIds
            Set<Id> activeContentDocumentIds = new Set<Id>();

            // List<ContentVersion> activeContentVersions = [
            //     SELECT ContentDocumentId
            //     FROM ContentVersion
            //     WHERE ContentDocumentId IN :userContentDocumentIds
            //     AND MSD_CORE_Is_Active__c = true
            //     AND MSD_CORE_Status__c = 'Approved for Distribution'
            //     AND IsLatest = true
            //     AND IsMajorVersion = true
            // ];

            for (ContentVersion version : activeContentVersions) {
                activeContentDocumentIds.add(version.ContentDocumentId);
            }

            if (activeContentDocumentIds.isEmpty()) {
                // No active documents to process, return early
                return rootCategories;
            }

            // Step 5: Aggregate counts of active documents linked to search categories
            Map<Id, Integer> contentDocumentCountMap = new Map<Id, Integer>();

            List<AggregateResult> contentDocumentResults = [
                SELECT LinkedEntityId, COUNT(Id)
                FROM ContentDocumentLink
                WHERE LinkedEntityId IN :searchCategoryIds
                AND ContentDocumentId IN :activeContentDocumentIds
                GROUP BY LinkedEntityId
            ];

            for (AggregateResult result : contentDocumentResults) {
                Id linkedEntityId = (Id) result.get('LinkedEntityId');
                Integer count = (Integer) result.get('expr0');
                contentDocumentCountMap.put(linkedEntityId, count);
            }

            if(userProfileName != LABEL.MSD_CORE_HEQ_CustomerProfile) {
                userProfileName = LABEL.MSD_CORE_HEQ_AEProfile;
            }

            // Step 6: Build the category hierarchy and assign document counts
            for (MSD_CORE_HEQ_Search_Category__c record : searchCategoryRecords) {
                if (record.MSD_CORE_HEQ_Profile__c == 'All' || record.MSD_CORE_HEQ_Profile__c == userProfileName) {
                    SearchCategoryWrapper wrapper = searchCategoryMap.get(record.Id);

                    // Set content document count
                    Integer documentCount = contentDocumentCountMap.get(wrapper.id);
                    system.debug('documentCount---->>>>'+documentCount);
                    wrapper.contentDocumentCount = (documentCount != null) ? documentCount : 0;

                    // Build hierarchy - add to parent or root category list
                    if (record.MSD_CORE_HEQ_Parent_Category__c != null) {
                        SearchCategoryWrapper parentWrapper = searchCategoryMap.get(record.MSD_CORE_HEQ_Parent_Category__c);
                        if (parentWrapper != null) {
                            parentWrapper.childCategories.add(wrapper);
                        }
                    } else {
                        rootCategories.add(wrapper);
                    }
                }
            }

        } catch (Exception e) {
            System.debug('Error in getSearchCategory: ' + e.getMessage() + ' at line: ' + e.getLineNumber());
        }

        return rootCategories;
    }


    // For Testing purpose
    @AuraEnabled
    public static List<SearchCategoryWrapper> getSearchCategoryStructure() {
        List<SearchCategoryWrapper> rootCategories = new List<SearchCategoryWrapper>();
        User currentUser = [
            SELECT Id, AccountId, Profile.Name
            FROM User
            WHERE Id = :UserInfo.getUserId()
            LIMIT 1
        ];
        String userProfileName = currentUser.Profile.Name;

        // Fetch active search categories
        List<MSD_CORE_HEQ_Search_Category__c> searchCategoryRecords = [
            SELECT Id, Name, MSD_CORE_HEQ_IsActive__c, MSD_CORE_HEQ_Order__c,
                MSD_CORE_HEQ_Parent_Category__c, MSD_CORE_HEQ_Parent_Category__r.Name,
                MSD_CORE_HEQ_Profile__c
            FROM MSD_CORE_HEQ_Search_Category__c
            WHERE MSD_CORE_HEQ_IsActive__c = true
            ORDER BY MSD_CORE_HEQ_Parent_Category__c, MSD_CORE_HEQ_Order__c
        ];

        // Build the hierarchy without document counts
        Map<Id, SearchCategoryWrapper> searchCategoryMap = new Map<Id, SearchCategoryWrapper>();
        
        for (MSD_CORE_HEQ_Search_Category__c record : searchCategoryRecords) {
            if (record.MSD_CORE_HEQ_Profile__c == 'All' || record.MSD_CORE_HEQ_Profile__c == userProfileName) {
                SearchCategoryWrapper wrapper = new SearchCategoryWrapper(
                    record.Id,
                    record.Name,
                    record.Name,
                    record.MSD_CORE_HEQ_Parent_Category__r != null ? record.MSD_CORE_HEQ_Parent_Category__r.Name : null
                );
                searchCategoryMap.put(record.Id, wrapper);
                
                if (record.MSD_CORE_HEQ_Parent_Category__c != null) {
                    SearchCategoryWrapper parentWrapper = searchCategoryMap.get(record.MSD_CORE_HEQ_Parent_Category__c);
                    if (parentWrapper != null) {
                        parentWrapper.childCategories.add(wrapper);
                    }
                } else {
                    rootCategories.add(wrapper);
                }
            }
        }

        return rootCategories;
    }

    // Asynchronous method to get document counts
    @AuraEnabled
    public static Map<Id, Integer> getSearchCategoryDocumentCounts() {
        Map<Id, Integer> contentDocumentCountMap = new Map<Id, Integer>();
        User currentUser = [
            SELECT Id, AccountId, Profile.Name
            FROM User
            WHERE Id = :UserInfo.getUserId()
            LIMIT 1
        ];
        String userProfileName = currentUser.Profile.Name;

        // Get relevant search category IDs
        Set<Id> searchCategoryIds = new Set<Id>();
        for (MSD_CORE_HEQ_Search_Category__c record : [
            SELECT Id FROM MSD_CORE_HEQ_Search_Category__c 
            WHERE MSD_CORE_HEQ_IsActive__c = true 
            AND (MSD_CORE_HEQ_Profile__c = 'All' OR MSD_CORE_HEQ_Profile__c = :userProfileName)
        ]) {
            searchCategoryIds.add(record.Id);
        }

        if (searchCategoryIds.isEmpty()) {
            return contentDocumentCountMap;
        }

        // Get active content documents based on profile
        Set<Id> activeContentDocumentIds = new Set<Id>();
        if (userProfileName == LABEL.MSD_CORE_HEQ_CustomerProfile && currentUser.AccountId != null) {
            // Customer profile - get documents linked to account
            Set<Id> customercontentdocumentids = new Set<Id>();
            for (ContentDocumentLink link : [
                SELECT ContentDocumentId FROM ContentDocumentLink 
                WHERE LinkedEntityId = :currentUser.AccountId
            ]) {
                customercontentdocumentids.add(link.ContentDocumentId);
            }

            for (ContentVersion cvlink : [SELECT ContentDocumentId FROM ContentVersion 
                                            WHERE ContentDocumentId = :customercontentdocumentids 
                                            AND MSD_CORE_Is_Active__c = true 
                                            AND MSD_CORE_Status__c = 'Approved for Distribution' 
                                            AND IsLatest = true 
                                            AND IsMajorVersion = true]) {
                activeContentDocumentIds.add(cvlink.ContentDocumentId);   
            }
        } else {
            // Other profiles - get all active documents
            for (ContentVersion version : [
                SELECT ContentDocumentId FROM ContentVersion
                WHERE MSD_CORE_Is_Active__c = true
                AND MSD_CORE_Status__c = 'Approved for Distribution'
                AND IsLatest = true
                AND IsMajorVersion = true
            ]) {
                activeContentDocumentIds.add(version.ContentDocumentId);
            }
        }

        if (activeContentDocumentIds.isEmpty()) {
            return contentDocumentCountMap;
        }

        // Get document counts per category
        for (AggregateResult result : [
            SELECT LinkedEntityId, COUNT(Id)
            FROM ContentDocumentLink
            WHERE LinkedEntityId IN :searchCategoryIds
            AND ContentDocumentId IN :activeContentDocumentIds
            GROUP BY LinkedEntityId
        ]) {
            contentDocumentCountMap.put(
                (Id)result.get('LinkedEntityId'),
                (Integer)result.get('expr0')
            );
        }

        return contentDocumentCountMap;
    }
    
    public class SearchCategoryWrapper {
        @AuraEnabled
        public Id id;
        @AuraEnabled
        public String developerName;
        @AuraEnabled
        public String name;
        @AuraEnabled
        public String parentCategoryName;
        @AuraEnabled
        public List<SearchCategoryWrapper> childCategories;
        @AuraEnabled
        public Integer contentDocumentCount;

        public SearchCategoryWrapper(Id id, String developerName, String name, String parentCategoryName) {
            this.id = id;
            this.developerName = developerName;
            this.name = name;
            this.parentCategoryName = parentCategoryName;
            this.childCategories = new List<SearchCategoryWrapper>();
            this.contentDocumentCount = 0;
        }
    }  

    @AuraEnabled
    public static String saveSearch(String searchName, String selectedFilters) {
        String message;
        Id currentUserId = UserInfo.getUserId();
        
        try {
            // Check for existing search with the same name for the current user
            List<MSD_CORE_HEQ_Saved_Search__c> existingSearches = [
                SELECT Id 
                FROM MSD_CORE_HEQ_Saved_Search__c 
                WHERE MSD_CORE_Search_Name__c = :searchName 
                AND MSD_CORE_HeqUser__c = :currentUserId
            ];
            
            if (!existingSearches.isEmpty()) {
                message = System.Label.MSD_CORE_Name_already_used;
                return message;
            }
            
            // Create and insert new search record
            MSD_CORE_HEQ_Saved_Search__c newSearch = new MSD_CORE_HEQ_Saved_Search__c(
                MSD_CORE_Search_Name__c = searchName,
                MSD_CORE_Selected_Filters__c = selectedFilters,
                MSD_CORE_HeqUser__c = currentUserId
            );
            insert newSearch;
            message = 'Search saved successfully.';
        } catch (DmlException e) {
            message = 'DML Error: ' + e.getMessage();
        } catch (Exception e) {
            message = 'Unexpected error: ' + e.getMessage();
        }
        
        return message;
    }
    
    @AuraEnabled(cacheable=true)
    public static List<MSD_CORE_HEQ_Saved_Search__c> getSavedSearches() {
        Id currentUserId = UserInfo.getUserId();
        return [SELECT Id, MSD_CORE_Selected_Filters__c,MSD_CORE_Search_Name__c FROM MSD_CORE_HEQ_Saved_Search__c WHERE MSD_CORE_HeqUser__c = :currentUserId ORDER BY CreatedDate DESC];
    }
    
    @AuraEnabled(cacheable=true)
    public static List<MSD_CORE_HEQ_Saved_Search__c> getSaveditems() {
        Id currentUserId = UserInfo.getUserId();
        return [SELECT Id,MSD_CORE_Selected_Filters__c,MSD_CORE_Search_Name__c FROM MSD_CORE_HEQ_Saved_Search__c WHERE MSD_CORE_HeqUser__c = :currentUserId];
    }
    
    @AuraEnabled
    public static void deleteSavedSearch(Id searchId) {
        try {
            MSD_CORE_HEQ_Saved_Search__c searchToDelete = [SELECT Id FROM MSD_CORE_HEQ_Saved_Search__c WHERE Id = :searchId LIMIT 1];
            delete searchToDelete;
        } catch (Exception e) {
            throw new AuraHandledException('Unable to delete saved search: ' + e.getMessage());
        }
    }
    
    // @AuraEnabled
    // public static void renameSavedSearch(Id searchId, String newName) {
    //     try {
    //         MSD_CORE_HEQ_Saved_Search__c searchToRename = [SELECT Id, MSD_CORE_Search_Name__c FROM MSD_CORE_HEQ_Saved_Search__c WHERE Id = :searchId LIMIT 1];
    //         searchToRename.MSD_CORE_Search_Name__c = newName;
    //         update searchToRename;
    //     } catch (Exception e) {
    //         throw new AuraHandledException('Unable to rename saved search: ' + e.getMessage());
    //     }
    // }
    @AuraEnabled
    public static String renameSavedSearch(Id searchId, String newName) {
        String message;
        Id currentUserId = UserInfo.getUserId();
        
        try {
            // Check for existing search with the same name for the current user, excluding the current searchId
            List<MSD_CORE_HEQ_Saved_Search__c> existingSearches = [
                SELECT Id 
                FROM MSD_CORE_HEQ_Saved_Search__c 
                WHERE MSD_CORE_Search_Name__c = :newName 
                AND MSD_CORE_HeqUser__c = :currentUserId 
                AND Id != :searchId
            ];
            
            if (!existingSearches.isEmpty()) {
                message = System.Label.MSD_CORE_Name_already_used;
                return message;
            }
            
            // Find the search record to rename
            MSD_CORE_HEQ_Saved_Search__c searchToRename = [
                SELECT Id, MSD_CORE_Search_Name__c 
                FROM MSD_CORE_HEQ_Saved_Search__c 
                WHERE Id = :searchId 
                LIMIT 1
            ];
            
            // Update the name
            searchToRename.MSD_CORE_Search_Name__c = newName;
            update searchToRename;
            
            message = 'Search renamed successfully.';
        } catch (DmlException e) {
            message = 'DML Error: ' + e.getMessage();
        } catch (Exception e) {
            message = 'Unexpected error: ' + e.getMessage();
        }
        
        return message;
    }
}