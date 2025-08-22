@isTest
private class MSD_CORE_HEQ_ReportingTest {
    @testSetup
    static void setupTestData() {
        Veeva_Settings_vod__c vsc = new Veeva_Settings_vod__c();
        insert vsc;
        
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;

        ContentVersion cv = new ContentVersion();
        cv.Title = 'Test Document';
        cv.PathOnClient = 'TestDocument.pdf';
        cv.VersionData = Blob.valueOf('Test Content');
        cv.IsMajorVersion = true;
        cv.origin = 'H';        
        Insert cv;
        
        List<ContentDocument> documents = [SELECT Id, Title, FileExtension, LatestPublishedVersionId FROM ContentDocument];

       

        // Create test accounts
        List<Account> testAccounts = new List<Account>();
        for (Integer i = 0; i < 5; i++) {
            testAccounts.add(new Account(Name = 'Test Account ' + i));
        }
        insert testAccounts;
        
        // Create test users associated with accounts
        List<User> testUsers = new List<User>();
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        for (Account acc : testAccounts) {
            User u = new User(
                Alias = 'testuser', 
                Email = 'testuser' + acc.Id + '@merck.com',
                EmailEncodingKey = 'UTF-8', 
                LastName = 'Testing', 
                LanguageLocaleKey = 'en_US',
                LocaleSidKey = 'en_US', 
                ProfileId = p.Id,
                TimeZoneSidKey = 'America/Los_Angeles',
                Username = 'testuser' + acc.Id + '@merck.com'
            );
            testUsers.add(u);
        }
        insert testUsers;
        
        // Create test collection
        MSD_CORE_HEQ_Collection__c testCollection = new MSD_CORE_HEQ_Collection__c(
            MSD_CORE_Collection_Name__c = 'Test Collection Name'
        );
        insert testCollection;
    }
    
    // Test method for upsertShadowContentDocument
    @isTest
    static void testUpsertShadowContentDocument() {
        // Create test content document
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Test Document',
            PathOnClient = 'test.pdf',
            VersionData = Blob.valueOf('Test Content'),
            MSD_CORE_HEQ_Content_Type__c = 'Test Type',
            MSD_CORE_Status__c = 'Active',
            MSD_CORE_Topic__c = 'Adherence',
            MSD_CORE_Intended_use__c = 'Patient Education',
            MSD_CORE_Fulfillment_Method__c = 'Print',
            MSD_CORE_Language__c = 'English',
            MSD_CORE_Print_Spec_Code__c = 'TEST001',
            MSD_CORE_Delivery_Platform__c = 'Web',
            MSD_CORE_Approved_Disseminate_ATD_Date__c = Date.today(),
            MSD_CORE_Therapeutic_Area__c = 'Acute care',
            MSD_CORE_Resource_Code__c = 'RES001',
            MSD_CORE_Expiration_Date__c = Date.today().addDays(30),
            MSD_CORE_HEQ_URL__c = 'https://test.com'
        );
        insert contentVersion;
        
        // Get the content document
        ContentDocument contentDoc = [
            SELECT Id, LatestPublishedVersionId 
            FROM ContentDocument 
            WHERE Id = :contentVersion.ContentDocumentId
        ];
        
        Test.startTest();
        MSD_CORE_HEQ_ReportingDataModelHelper.upsertShadowContentDocument(new List<ContentDocument>{contentDoc});
        Test.stopTest();
        
        // Verify shadow content document was created
        List<MSD_CORE_HEQ_Shadow_Content_Document__c> shadowDocs = [
            SELECT Id, MSD_CORE_HEQ_Title__c 
            FROM MSD_CORE_HEQ_Shadow_Content_Document__c 
            WHERE MSD_CORE_HEQ_CDL_Salesforce_Id__c = :contentDoc.Id
        ];
        
        System.assertEquals(1, shadowDocs.size(), 'Shadow Content Document should be created');
        System.assertEquals('Test Document', shadowDocs[0].MSD_CORE_HEQ_Title__c, 'Title should match');
    }
    
    // Test method for createShadowContentDocumentLink
    @isTest
    static void testCreateShadowContentDocumentLink() {
        // Get test collection and user
        MSD_CORE_HEQ_Collection__c testCollection = [
            SELECT Id FROM MSD_CORE_HEQ_Collection__c LIMIT 1
        ];
        User testUser = [
            SELECT Id, AccountId FROM User WHERE AccountId != NULL LIMIT 1
        ];
        
        // Create test content document
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Test Document',
            PathOnClient = 'test.pdf',
            VersionData = Blob.valueOf('Test Content'),
            MSD_CORE_HEQ_Content_Type__c = 'Test Type'
        );
        insert contentVersion;
        
        ContentDocument contentDoc = [
            SELECT Id, LatestPublishedVersionId 
            FROM ContentDocument 
            WHERE Id = :contentVersion.ContentDocumentId
        ];
        
        // Create ContentDocumentLink
        ContentDocumentLink contentDocLink = new ContentDocumentLink(
            ContentDocumentId = contentDoc.Id,
            LinkedEntityId = testCollection.Id,
            ShareType = 'V'
        );
        
        // Prepare wrapper
        MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper wrapper = 
            new MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper();
        wrapper.contentDocLink = contentDocLink;
        wrapper.collectionId = testCollection.Id;
        
        Test.startTest();
        MSD_CORE_HEQ_ReportingDataModelHelper.createShadowContentDocumentLink(new List<MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper>{wrapper});
        Test.stopTest();
        
        // Verify shadow content document link was created
        List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c> shadowLinks = [
            SELECT Id 
            FROM MSD_CORE_HEQ_Shadow_ContentDocumentLink__c 
            WHERE MSD_CORE_HEQ_Collection__c = :testCollection.Id
        ];
        
        System.assertEquals(1, shadowLinks.size(), 'Shadow Content Document Link should be created');
    }
    
    // Test method for createUserActivity
    @isTest
    static void testCreateUserActivity() {
        // Get test user
        User testUser = [
            SELECT Id, AccountId FROM User WHERE AccountId != NULL LIMIT 1
        ];
        
        // Create test content document
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Test Document',
            PathOnClient = 'test.pdf',
            VersionData = Blob.valueOf('Test Content')
        );
        insert contentVersion;
        
        ContentDocument contentDoc = [
            SELECT Id, LatestPublishedVersionId 
            FROM ContentDocument 
            WHERE Id = :contentVersion.ContentDocumentId
        ];
        
        // Create test collection
        MSD_CORE_HEQ_Collection__c testCollection = [
            SELECT Id FROM MSD_CORE_HEQ_Collection__c LIMIT 1
        ];
        
        // Create Shadow Content Document
        MSD_CORE_HEQ_Shadow_Content_Document__c shadowContentDoc = new MSD_CORE_HEQ_Shadow_Content_Document__c(
            MSD_CORE_HEQ_CDL_Salesforce_Id__c = contentDoc.Id,
            MSD_CORE_HEQ_Title__c = 'Test Shadow Document'
        );
        insert shadowContentDoc;
        
        // Create Shadow Content Document Link
        MSD_CORE_HEQ_Shadow_ContentDocumentLink__c shadowContentDocLink = new MSD_CORE_HEQ_Shadow_ContentDocumentLink__c(
            Account__c = testUser.AccountId,
            MSD_CORE_HEQ_Shadow_Content_Document__c = shadowContentDoc.Id,
            MSD_CORE_HEQ_Collection__c = testCollection.Id,
            MSD_CORE_HEQ_Number_Of_Times_Downloaded__c = 0
        );
        insert shadowContentDocLink;
        
        Test.startTest();
        MSD_CORE_HEQ_ReportingDataModelHelper.createUserActivity(
            contentDoc.Id, 
            testUser.Id, 
            true, 
            String.valueOf(testCollection.Id)
        );
        Test.stopTest();
        
        // Verify Shadow Content Document Link updated
        MSD_CORE_HEQ_Shadow_ContentDocumentLink__c updatedLink = [
            SELECT MSD_CORE_HEQ_Number_Of_Times_Downloaded__c, 
                   MSD_CORE_HEQ_Last_Download_Date__c, 
                   MSD_CORE_HEQ_Last_Accessed_Date__c
            FROM MSD_CORE_HEQ_Shadow_ContentDocumentLink__c 
            WHERE Id = :shadowContentDocLink.Id
        ];
        
        System.assertEquals(1, updatedLink.MSD_CORE_HEQ_Number_Of_Times_Downloaded__c, 'Download count should be incremented');
        System.assertNotEquals(null, updatedLink.MSD_CORE_HEQ_Last_Download_Date__c, 'Last download date should be set');
        System.assertNotEquals(null, updatedLink.MSD_CORE_HEQ_Last_Accessed_Date__c, 'Last accessed date should be set');
    }
    
    // Test method for createUnSavedSearchCriteria
    @isTest
    static void testCreateUnSavedSearchCriteria() {
        // Get test user
        User testUser = [
            SELECT Id, AccountId FROM User WHERE AccountId != NULL LIMIT 1
        ];
        
        Test.startTest();
        MSD_CORE_HEQ_ReportingDataModelHelper.createUnSavedSearchCriteria(
            'Test Search Criteria', 
            10, 
            testUser.AccountId
        );
        Test.stopTest();
        
        // Verify Unsaved Search Criteria created
        List<MSD_CORE_HEQ_Un_Saved_Search_Criteria__c> searchCriteria = [
            SELECT Id, MSD_CORE_HEQ_Account__c, MSD_CORE_HEQ_User__c, 
                   MSD_CORE_HEQ_Records_Returned__c, MSD_CORE_HEQ_Search_Criteria__c
            FROM MSD_CORE_HEQ_Un_Saved_Search_Criteria__c
            WHERE MSD_CORE_HEQ_Account__c = :testUser.AccountId
        ];
        
        System.assertEquals(1, searchCriteria.size(), 'Unsaved Search Criteria should be created');
        System.assertEquals('Test Search Criteria', searchCriteria[0].MSD_CORE_HEQ_Search_Criteria__c, 'Search criteria should match');
        System.assertEquals(10, searchCriteria[0].MSD_CORE_HEQ_Records_Returned__c, 'Records returned should match');
    }
    

}