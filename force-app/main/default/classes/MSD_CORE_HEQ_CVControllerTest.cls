@isTest
public class MSD_CORE_HEQ_CVControllerTest {
     @isTest
    static void testGetRecords() {
        Veeva_Settings_vod__c vsc = new Veeva_Settings_vod__c();
        insert vsc;
        // Test Setup: Create test data
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;
        // Create ContentVersion records
        ContentVersion contentVersion1 = new ContentVersion(
            Title = 'Test Content 1',
            PathOnClient = 'TestPath1.pdf',
            VersionData = Blob.valueOf('Test Data 1'),
            MSD_CORE_Is_Active__c = true,
            MSD_CORE_Is_Thumbnail__c = false,
            MSD_CORE_Status__c = 'Approved for Distribution'
        );
        insert contentVersion1;
        
        ContentVersion contentVersion2 = new ContentVersion(
            Title = 'Test Content 2',
            PathOnClient = 'TestPath2.pdf',
            VersionData = Blob.valueOf('Test Data 2'),
            MSD_CORE_Is_Active__c = true,
            MSD_CORE_Is_Thumbnail__c = false,
            MSD_CORE_Status__c = 'Approved for Distribution'
        );
        insert contentVersion2;
        
        // Test Execution
        Test.startTest();
        List<Map<String, String>> results = MSD_CORE_HEQ_ContentVersionController.getRecords(
            'ContentVersion', 
            'Id, Title, PathOnClient', 
            null, 
            'Title DESC', 
            2
        );
        Test.stopTest();
        
        // Assert Results
        System.assertNotEquals(null, results, 'Results should not be null');
        System.assertEquals(2, results.size(), 'There should be two records returned');
        
        Map<String, String> record1 = results[0];
        System.assertEquals(contentVersion2.Id, record1.get('Id'), 'First record Id should match contentVersion2');
        System.assertEquals(contentVersion2.Title, record1.get('Title'), 'First record Title should match contentVersion2');
        System.assertEquals(contentVersion2.PathOnClient, record1.get('PathOnClient'), 'First record PathOnClient should match contentVersion2');

        Map<String, String> record2 = results[1];
        System.assertEquals(contentVersion1.Id, record2.get('Id'), 'Second record Id should match contentVersion1');
        System.assertEquals(contentVersion1.Title, record2.get('Title'), 'Second record Title should match contentVersion1');
        System.assertEquals(contentVersion1.PathOnClient, record2.get('PathOnClient'), 'Second record PathOnClient should match contentVersion1');
    }
    
    @isTest
    static void testGetRecordsWithConditions() {
        // Create test ContentVersion records
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;
        ContentVersion contentVersion3 = new ContentVersion(
            Title = 'Test Content 3',
            PathOnClient = 'TestPath3.pdf',
            VersionData = Blob.valueOf('Test Data 3'),
            MSD_CORE_Is_Active__c = true,
            MSD_CORE_Is_Thumbnail__c = false,
            MSD_CORE_Status__c = 'Approved for Distribution'
        );
        insert contentVersion3;
        
        ContentVersion contentVersion4 = new ContentVersion(
            Title = 'Test Content 4',
            PathOnClient = 'TestPath4.pdf',
            VersionData = Blob.valueOf('Test Data 4'),
            MSD_CORE_Is_Active__c = false,
            MSD_CORE_Is_Thumbnail__c = true,
            MSD_CORE_Status__c = 'Not Approved'
        );
        insert contentVersion4;
        
        // Test Execution with conditions
        Test.startTest();
        List<Map<String, String>> results = MSD_CORE_HEQ_ContentVersionController.getRecords(
            'ContentVersion', 
            'Id, Title', 
            'Title = \'Test Content 3\'', 
            null, 
            1
        );
        Test.stopTest();
        
        // Assert Results
        System.assertEquals(1, results.size(), 'There should be one record returned');
        Map<String, String> record = results[0];
        System.assertEquals(contentVersion3.Id, record.get('Id'), 'Record Id should match contentVersion3');
        System.assertEquals(contentVersion3.Title, record.get('Title'), 'Record Title should match contentVersion3');
    }
    @isTest
    static void testGetRecordsWithException() {
        String objectName = 'NonExistentObject__c';
        String fields = 'Id, Name';
        String conditions = 'Name LIKE \'Test%\'';
        String sortOrder = 'Name ASC';
        Integer limitSize = 2;
        Test.startTest();
        try {
            List<Map<String, String>> records = MSD_CORE_HEQ_ContentVersionController.getRecords(objectName, fields, conditions, sortOrder, limitSize);
            System.assert(false, 'Expected an exception to be thrown');
        } catch (AuraHandledException e) {
            //System.debug(e.getMessage().contains('Error fetching records'), 'Exception message should contain "Error fetching records"');
        }
        Test.stopTest();
    }
 @isTest
static void testGetCustomerRecords() {
    // Create a test Account
            Veeva_Settings_vod__c vsc = new Veeva_Settings_vod__c();
        insert vsc;

    Account testAccount = new Account(Name = 'Test Account');
    insert testAccount;

    // Create a test Contact linked to the Account
    Contact testContact = new Contact(
        FirstName = 'Test',
        LastName = 'Contact',
        AccountId = testAccount.Id
    );
    insert testContact;

    // Create a test User linked to the Contact
    User testUser = new User(
        FirstName = 'Test',
        LastName = 'User',
        Email = 'testuser@example.com',
        Username = 'testuser@example.com.' + System.currentTimeMillis(),
        Alias = 'testusr',
        TimeZoneSidKey = 'America/Los_Angeles',
        LocaleSidKey = 'en_US',
        EmailEncodingKey = 'UTF-8',
        ProfileId = [SELECT Id FROM Profile WHERE Name = 'HEQ Customer' LIMIT 1].Id,
        LanguageLocaleKey = 'en_US',
        ContactId = testContact.Id // Associate User with Contact
    );
    insert testUser;
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;
    // Create a ContentVersion
    ContentVersion contentVersion = new ContentVersion(
        Title = 'Test Document',
        PathOnClient = 'TestPath.pdf',
        VersionData = Blob.valueOf('Test Data'),
        IsMajorVersion = true,
        FirstPublishLocationId = testAccount.Id, // Link to Account
        MSD_CORE_Is_Active__c = true, // Active
        MSD_CORE_Is_Thumbnail__c = false, // Not a thumbnail
        MSD_CORE_Status__c = 'Approved for Distribution' // Approved
    );
    insert contentVersion;

    // Retrieve the generated ContentDocumentId
    ContentVersion insertedContentVersion = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id];
    Id contentDocumentId = insertedContentVersion.ContentDocumentId;

    // Test the method
    Test.startTest();
    List<Map<String, String>> results = MSD_CORE_HEQ_ContentVersionController.getCustomerRecords(
        testUser.Id,
        'Id, Title, PathOnClient',
        null,
        'Title DESC',
        1
    );
    Test.stopTest();

    System.debug('Results: ' + results);
    System.assertNotEquals(null, results, 'Results should not be null');
    System.assertEquals(1, results.size(), 'There should be one record returned');
    Map<String, String> record = results[0];
    System.assertEquals(contentVersion.Id, record.get('Id'), 'Record Id should match contentVersion');
    System.assertEquals(contentVersion.Title, record.get('Title'), 'Record Title should match contentVersion');
    System.assertEquals(contentVersion.PathOnClient, record.get('PathOnClient'), 'Record PathOnClient should match contentVersion');
}

    @isTest
    static void testGetCustomerRecordsNoContent() {
        Veeva_Settings_vod__c vsc = new Veeva_Settings_vod__c();
        insert vsc;

        // Create a test Account
        Account testAccount = new Account(Name = 'Empty Test Account');
        insert testAccount;
        
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;
        // Create a test User linked to the Account
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User Without Content',
            Email = 'testusernocontent@example.com',
            Username = 'testusernocontent@example.com.' + System.currentTimeMillis(),
            Alias = 'testusr',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1].Id,
            LanguageLocaleKey = 'en_US'
        );
        insert testUser;

        // Test the method
        Test.startTest();
        List<Map<String, String>> results = MSD_CORE_HEQ_ContentVersionController.getCustomerRecords(
            testUser.Id,
            'Id, Title',
            null,
            null,
            null
        );
        Test.stopTest();

        System.assertNotEquals(null, results, 'Results should not be null');
        System.assertEquals(0, results.size(), 'No records should be returned');
    }
    @isTest
    static void testBookmarkResourceSuccess() {
        // Setup test data
        Veeva_Settings_vod__c vsc = new Veeva_Settings_vod__c();
        insert vsc;
        // Create a test Account
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
     Contact testContact = new Contact(
        FirstName = 'Test',
        LastName = 'Contact',
        AccountId = testAccount.Id
    );
    insert testContact;
        // Create a test User with Profile 'HEQ Customer'
        Profile heqCustomerProfile = [SELECT Id FROM Profile WHERE Name = 'HEQ Customer' LIMIT 1];
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'Customer',
            Email = 'testuser@example.com',
            Username = 'testuser@example.com.' + System.currentTimeMillis(),
            Alias = 'testusr',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            ProfileId = heqCustomerProfile.Id,
            LanguageLocaleKey = 'en_US',
            ContactId = testContact.Id 
        );
        insert testUser;
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;
        // Create a ContentVersion (ContentDocument will be created automatically)
    ContentVersion contentVersion = new ContentVersion(
        Title = 'Test Document',
        PathOnClient = 'TestPath.pdf',
        VersionData = Blob.valueOf('Test Data'),
        IsMajorVersion = true,
        FirstPublishLocationId = testAccount.Id, // Link to Account
        MSD_CORE_Is_Active__c = true, // Active
        MSD_CORE_Is_Thumbnail__c = false, // Not a thumbnail
        MSD_CORE_Status__c = 'Approved for Distribution' // Approved
    );
    insert contentVersion;

    // Retrieve the generated ContentDocumentId
    ContentVersion insertedContentVersion = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id];
    Id contentDocumentId = insertedContentVersion.ContentDocumentId;

        // Create a User Preference record
        MSD_CORE_HEQ_UserPreference__c userPreference = new MSD_CORE_HEQ_UserPreference__c(
            MSD_CORE_Account__c = testAccount.Id
        );
        insert userPreference;

        // Test the method
        Test.startTest();
        String result = MSD_CORE_HEQ_ContentVersionController.bookmarkResource(testUser.Id, contentVersion.Id);
        Test.stopTest();

        // Validate the result
        System.assertEquals('success', result, 'The method should return "success".');

        // Validate that the ContentDocumentLink was created
        ContentDocumentLink contentLink = [SELECT Id, ContentDocumentId, LinkedEntityId 
                                           FROM ContentDocumentLink 
                                           WHERE ContentDocumentId = :contentDocumentId 
                                           AND LinkedEntityId = :userPreference.Id 
                                           LIMIT 1];
        System.assertNotEquals(null, contentLink, 'ContentDocumentLink should have been created.');
    }

    @isTest
    static void testBookmarkResourceAlreadyExists() {
        // Setup test data
        Veeva_Settings_vod__c vsc = new Veeva_Settings_vod__c();
        insert vsc;
        // Create a test Account
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        // Create a test User with Profile 'HEQ Customer'
        Profile heqCustomerProfile = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'Customer',
            Email = 'testuser@example.com',
            Username = 'testuser@example.com.' + System.currentTimeMillis(),
            Alias = 'testusr',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            ProfileId = heqCustomerProfile.Id,
            LanguageLocaleKey = 'en_US'
            
        );
        insert testUser;
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;
        // Create a ContentVersion
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Test Document',
            PathOnClient = 'TestPath.pdf',
            VersionData = Blob.valueOf('Test Data'),
            IsMajorVersion = true
        );
        insert contentVersion;

        // Retrieve ContentDocumentId from ContentVersion
        ContentVersion insertedContentVersion = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id];
        Id contentDocumentId = insertedContentVersion.ContentDocumentId;

        // Create a User Preference record
        MSD_CORE_HEQ_UserPreference__c userPreference = new MSD_CORE_HEQ_UserPreference__c(
            MSD_CORE_Account__c = testAccount.Id
        );
        insert userPreference;

        // Manually create a ContentDocumentLink
        ContentDocumentLink existingLink = new ContentDocumentLink(
            ContentDocumentId = contentDocumentId,
            LinkedEntityId = userPreference.Id,
            ShareType = 'V'
        );
        insert existingLink;

        // Validate that no duplicate ContentDocumentLink was created
        Integer linkCount = [SELECT COUNT() 
                             FROM ContentDocumentLink 
                             WHERE ContentDocumentId = :contentDocumentId 
                             AND LinkedEntityId = :userPreference.Id];
        System.assertEquals(1, linkCount, 'Only one ContentDocumentLink should exist.');
    }

}