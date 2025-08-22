@isTest
public class MSD_CORE_HEQ_SearchCategoryTest {
     
    @testSetup
    static void setupTestData() {
        // Create a Profile for testing
        Profile testProfile = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        
        // Create test user
        User testUser = new User(
            Alias = 'HEQuser',
            Email = 'HEQTstuser@msd.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'User',
            FirstName= 'HEQTst',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = testProfile.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'HEQTstuser@msd.com'
        );
        insert testUser;
        
        // Create Search Categories
        MSD_CORE_HEQ_Search_Category__c parentCategory = new MSD_CORE_HEQ_Search_Category__c(
            Name = 'Parent Category',
            MSD_CORE_HEQ_IsActive__c = true,
            MSD_CORE_HEQ_Profile__c = 'All'
        );
        insert parentCategory;
        
        MSD_CORE_HEQ_Search_Category__c childCategory = new MSD_CORE_HEQ_Search_Category__c(
            Name = 'Child Category',
            MSD_CORE_HEQ_IsActive__c = true,
            MSD_CORE_HEQ_Parent_Category__c = parentCategory.Id,
            MSD_CORE_HEQ_Profile__c = 'Standard User'
        );
        insert childCategory;
        
        // Create a saved search for the test user
        MSD_CORE_HEQ_Saved_Search__c savedSearch = new MSD_CORE_HEQ_Saved_Search__c(
            MSD_CORE_Search_Name__c = 'Test Search',
            MSD_CORE_Selected_Filters__c = 'Filter1,Filter2',
            MSD_CORE_HeqUser__c = testUser.Id
        );
        insert savedSearch;
    }
    
    @isTest
    static void testGetSearchCategory() {
        User testUser = new User(LastName = 'Userton',
                             FirstName='User',
                             Alias = 'usus',
                             Email = 'user.test@merck.com',
                             Username = Math.random() + '@' + Math.random(),
                             ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1].Id,
                             UserRoleId = [SELECT Id FROM UserRole WHERE Name = 'System Administrator' LIMIT 1].Id,
                             TimeZoneSidKey = 'GMT',
                             LanguageLocaleKey = 'en_US',
                             EmailEncodingKey = 'UTF-8',
                             LocaleSidKey = 'en_US',
                             ISActive = true
                            );
    	insert testUser;
        
        String conId = '';
        System.runAs(testUser) {
            Veeva_Settings_vod__c vsc = new Veeva_Settings_vod__c();
            insert vsc;
            Account acc = new Account(Name = 'Test Account');
            insert acc;
            Contact con = new Contact(FirstName = 'Test', LastName = 'LastName', AccountId = acc.Id, Email = 'Test1234@merck.com');
            insert con;
            conId = con.Id;
        }
        User userr = new User(
            FirstName='Test',
            LastName = 'User1234',
            Alias = 'ndebe',
            Email = 'test1234@merck.com',
            Username = 'test'+String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','')+'@merck.com',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'HEQ Customer'].Id,
            TimeZoneSidKey = 'GMT',
            LanguageLocaleKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LocaleSidKey = 'en_US',
            ContactId = conId
        );
        insert userr;
        System.runAs(userr) {
            Test.startTest();
            List<MSD_CORE_HEQ_SearchCategoryController.SearchCategoryWrapper> categories = MSD_CORE_HEQ_SearchCategoryController.getSearchCategory();
            System.assertNotEquals(null, categories, 'Search categories should not be null');
            Test.stopTest();
        }
    }
    
    @isTest
    static void testSaveSearch() {
        User testUser = [SELECT Id FROM User WHERE Alias = 'HEQuser' LIMIT 1];
        System.runAs(testUser) {
            // Create and insert a saved search with a specific name
            MSD_CORE_HEQ_Saved_Search__c existingSearch = new MSD_CORE_HEQ_Saved_Search__c(
                MSD_CORE_Search_Name__c = 'Existing Search',
                MSD_CORE_Selected_Filters__c = 'Filter1, Filter2',
                MSD_CORE_HeqUser__c = testUser.Id
            );
            insert existingSearch;
            
            Test.startTest();
            // Attempt to save a search with the same name to trigger the "name already used" condition
            String message = MSD_CORE_HEQ_SearchCategoryController.saveSearch('Existing Search', 'Filter1, Filter2');
            System.assertEquals(System.Label.MSD_CORE_Name_already_used, message, 'The search name should be flagged as already used');
            Test.stopTest();
        }
    }
    
    @isTest
    static void testSaveSearchDmlException() {
        User testUser = [SELECT Id FROM User WHERE Alias = 'HEQuser' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            // Attempt to save a search with missing required field to trigger DML exception
            String message = MSD_CORE_HEQ_SearchCategoryController.saveSearch(null, null);  // Both parameters are null
            System.assert(message.contains('DML Error'), 'The error message should indicate a DML error');
            Test.stopTest();
        }
    }

    @isTest
static void testRenameSavedSearch() {
    User testUser = [SELECT Id FROM User WHERE Alias = 'HEQuser' LIMIT 1];
    System.runAs(testUser) {
        // Fetch the saved search to rename
        MSD_CORE_HEQ_Saved_Search__c savedSearch = [SELECT Id, MSD_CORE_Search_Name__c FROM MSD_CORE_HEQ_Saved_Search__c LIMIT 1];

        // Create another saved search with a different name to trigger renaming logic
        MSD_CORE_HEQ_Saved_Search__c anotherSearch = new MSD_CORE_HEQ_Saved_Search__c(
            MSD_CORE_Search_Name__c = 'Another Search',
            MSD_CORE_Selected_Filters__c = 'Filter3, Filter4',
            MSD_CORE_HeqUser__c = testUser.Id
        );
        insert anotherSearch;

        // Wrap the test logic with Test.startTest() and Test.stopTest()
        Test.startTest();

        // Try renaming to a name that already exists for the user
        String message = MSD_CORE_HEQ_SearchCategoryController.renameSavedSearch(savedSearch.Id, 'Another Search');
        System.assertEquals(System.Label.MSD_CORE_Name_already_used, message, 'The search name should be flagged as already used');

        Test.stopTest();

        // Test renaming successfully to a new name
        //Test.startTest();

        message = MSD_CORE_HEQ_SearchCategoryController.renameSavedSearch(savedSearch.Id, 'Renamed Search');
        System.assertEquals('Search renamed successfully.', message, 'The search should be renamed successfully');

        //Test.stopTest();

        // Verify if the name is updated
        savedSearch = [SELECT MSD_CORE_Search_Name__c FROM MSD_CORE_HEQ_Saved_Search__c WHERE Id = :savedSearch.Id];
        System.assertEquals('Renamed Search', savedSearch.MSD_CORE_Search_Name__c, 'The search name should be updated');
    }
}

    @isTest
    static void testDeleteSavedSearch() {
        User testUser = [SELECT Id FROM User WHERE Alias = 'HEQuser' LIMIT 1];
        System.runAs(testUser) {
            MSD_CORE_HEQ_Saved_Search__c savedSearch = [SELECT Id FROM MSD_CORE_HEQ_Saved_Search__c LIMIT 1];
            Test.startTest();
            MSD_CORE_HEQ_SearchCategoryController.deleteSavedSearch(savedSearch.Id);
            Test.stopTest();
            List<MSD_CORE_HEQ_Saved_Search__c> searches = [SELECT Id FROM MSD_CORE_HEQ_Saved_Search__c WHERE Id = :savedSearch.Id];
            System.assertEquals(0, searches.size(), 'The saved search should be deleted');
        }
    }
    
    @isTest
    static void testGetSavedSearches() {
        User testUser = [SELECT Id FROM User WHERE Alias = 'HEQuser' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            List<MSD_CORE_HEQ_Saved_Search__c> searches = MSD_CORE_HEQ_SearchCategoryController.getSavedSearches();
            System.assert(searches.size() > 0, 'There should be at least one saved search for the test user');
            Test.stopTest();
        }
    }

    @isTest
    static void testGetSavedItems() {
        User testUser = [SELECT Id FROM User WHERE Alias = 'HEQuser' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();
            List<MSD_CORE_HEQ_Saved_Search__c> items = MSD_CORE_HEQ_SearchCategoryController.getSaveditems();
            System.assert(items.size() > 0, 'There should be at least one saved item for the test user');
            Test.stopTest();
        }
    }
}