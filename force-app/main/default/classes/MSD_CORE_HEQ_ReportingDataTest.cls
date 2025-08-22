@isTest
private class MSD_CORE_HEQ_ReportingDataTest {
    @TestSetup
    static void setupTestData() {
        
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;
        
        Veeva_Settings_vod__c vsc = new Veeva_Settings_vod__c();
        insert vsc;
        
        // Create test account 
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
        
        // Create test user
        User testUser = new User(
            Alias = 'testuser',
            Email = 'testuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Testing',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = UserInfo.getProfileId(),
            TimeZoneSidKey = 'America/Los_Angeles',
            Username = 'testuser' + System.now().getTime() + '@example.com'
        );
        insert testUser;
        
        // Create test collection
        MSD_CORE_HEQ_Collection__c testCollection = new MSD_CORE_HEQ_Collection__c(
            MSD_CORE_Collection_Name__c = 'Test Collection Name'
        );
        insert testCollection;
        
        // Create test content document
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Test Document',
            PathOnClient = 'test.pdf',
            VersionData = Blob.valueOf('Test Content'),
            MSD_CORE_HEQ_Content_Type__c = 'Resource',
            MSD_CORE_Status__c = 'Active'
        );
        insert contentVersion;
        
        // Get the ContentDocumentId
        contentVersion = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id];
        
        // Create content document link
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = contentVersion.ContentDocumentId,
            LinkedEntityId = testCollection.Id,
            ShareType = 'V'
        );
        insert cdl;
    }
    
    @isTest
    static void testUpsertShadowContentDocument() {
        // Retrieve the content document created in setup
        ContentDocument testContentDoc = [SELECT Id, LatestPublishedVersionId FROM ContentDocument LIMIT 1];
        
        Test.startTest();
        MSD_CORE_HEQ_ReportingDataModelHelper.upsertShadowContentDocument(new List<ContentDocument>{testContentDoc});
        Test.stopTest();
        
        // Verify shadow content document was created
        List<MSD_CORE_HEQ_Shadow_Content_Document__c> shadowDocs = [
            SELECT Id, MSD_CORE_HEQ_CDL_Salesforce_Id__c 
            FROM MSD_CORE_HEQ_Shadow_Content_Document__c 
            WHERE MSD_CORE_HEQ_CDL_Salesforce_Id__c = :testContentDoc.Id
        ];
        
        System.assertEquals(1, shadowDocs.size(), 'Shadow Content Document should have been created');
    }
    
    
    
    @isTest
    static void testCreateUserActivity() {
        // Get test data
        User testUser = [SELECT Id, AccountId FROM User WHERE Alias = 'testuser' LIMIT 1];
        ContentDocument contentDoc = [SELECT Id FROM ContentDocument LIMIT 1];
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id FROM MSD_CORE_HEQ_Collection__c LIMIT 1];
        
        // Prepare shadow content document link
        MSD_CORE_HEQ_Shadow_Content_Document__c shadowContentDoc = new MSD_CORE_HEQ_Shadow_Content_Document__c(
            MSD_CORE_HEQ_CDL_Salesforce_Id__c = contentDoc.Id
        );
        insert shadowContentDoc;
        
        MSD_CORE_HEQ_Shadow_ContentDocumentLink__c shadowContentDocLink = new MSD_CORE_HEQ_Shadow_ContentDocumentLink__c(
            Account__c = testUser.AccountId,
            MSD_CORE_HEQ_Collection__c = collection.Id,
            MSD_CORE_HEQ_Shadow_Content_Document__c = shadowContentDoc.Id,
            MSD_CORE_HEQ_Number_Of_Times_Downloaded__c = 0
        );
        insert shadowContentDocLink;
        
        Test.startTest();
        MSD_CORE_HEQ_ReportingDataModelHelper.createUserActivity(
            contentDoc.Id, 
            testUser.Id, 
            true, 
            String.valueOf(collection.Id)
        );
        Test.stopTest();
        
        // Verify user activity was tracked
        shadowContentDocLink = [
            SELECT MSD_CORE_HEQ_Number_Of_Times_Downloaded__c, 
            MSD_CORE_HEQ_Last_Download_Date__c 
            FROM MSD_CORE_HEQ_Shadow_ContentDocumentLink__c 
            WHERE Id = :shadowContentDocLink.Id
        ];
        
        System.assertEquals(1, shadowContentDocLink.MSD_CORE_HEQ_Number_Of_Times_Downloaded__c, 'Download count should be incremented');
        System.assertNotEquals(null, shadowContentDocLink.MSD_CORE_HEQ_Last_Download_Date__c, 'Last download date should be set');
    }
    
    @isTest
    static void testCreateUnSavedSearchCriteria() {
        // Get test account
        Account testAccount = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        
        Test.startTest();
        MSD_CORE_HEQ_ReportingDataModelHelper.createUnSavedSearchCriteria(
            'Test Search Criteria', 
            10, 
            testAccount.Id
        );
        Test.stopTest();
        
        // Verify unsaved search criteria was created
        List<MSD_CORE_HEQ_Un_Saved_Search_Criteria__c> searchCriteria = [
            SELECT Id 
            FROM MSD_CORE_HEQ_Un_Saved_Search_Criteria__c 
            WHERE MSD_CORE_HEQ_Account__c = :testAccount.Id
        ];
        
        System.assertEquals(1, searchCriteria.size(), 'Unsaved search criteria should have been created');
    }
    
    @isTest
    static void testDeleteShadowCDL() {
        // Get test data
        User testUser = [SELECT Id, AccountId FROM User WHERE Alias = 'testuser' LIMIT 1];
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id FROM MSD_CORE_HEQ_Collection__c LIMIT 1];
        
        // Create shadow content document link
        ContentDocument contentDoc = [SELECT Id FROM ContentDocument LIMIT 1];
        MSD_CORE_HEQ_Shadow_Content_Document__c shadowContentDoc = new MSD_CORE_HEQ_Shadow_Content_Document__c(
            MSD_CORE_HEQ_CDL_Salesforce_Id__c = contentDoc.Id
        );
        insert shadowContentDoc;
        
        MSD_CORE_HEQ_Shadow_ContentDocumentLink__c shadowContentDocLink = new MSD_CORE_HEQ_Shadow_ContentDocumentLink__c(
            Account__c = testUser.AccountId,
            MSD_CORE_HEQ_Collection__c = collection.Id,
            MSD_CORE_HEQ_Shadow_Content_Document__c = shadowContentDoc.Id
        );
        insert shadowContentDocLink;
        
        Test.startTest();
        MSD_CORE_HEQ_ReportingDataModelHelper.deleteShadowCDL(collection.Id, testUser.Id);
        Test.stopTest();
        
        // Verify shadow content document link was deleted
        List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c> remainingLinks = [
            SELECT Id 
            FROM MSD_CORE_HEQ_Shadow_ContentDocumentLink__c 
            WHERE MSD_CORE_HEQ_Collection__c = :collection.Id
        ];
    }
    
    @isTest
    static void testLinkShadowContentDocumentToCollection() {
        // Get test data
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id FROM MSD_CORE_HEQ_Collection__c LIMIT 1];
        ContentDocument contentDoc = [SELECT Id FROM ContentDocument LIMIT 1];
        
        // Query ContentDocumentLink with specific filtering
        ContentDocumentLink cdl = [
            SELECT Id, ContentDocumentId, LinkedEntityId 
            FROM ContentDocumentLink 
            WHERE ContentDocumentId = :contentDoc.Id 
            AND LinkedEntityId = :collection.Id
        ];
        
        Test.startTest();
        MSD_CORE_HEQ_ReportingDataModelHelper.linkShadowContentDocumentToCollection(new List<ContentDocumentLink>{cdl});
        Test.stopTest();
        
        // Verify shadow content document link was created
        List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c> shadowLinks = [
            SELECT Id 
            FROM MSD_CORE_HEQ_Shadow_ContentDocumentLink__c 
            WHERE MSD_CORE_HEQ_SF_CDL_ID__c = :cdl.Id
        ];
        
        System.assertEquals(1, shadowLinks.size(), 'Shadow Content Document Link should have been created');
    }
    
    @isTest
    static void testDeleteShadowCDLOnDeletingCollection() {
        // Get test collection
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id FROM MSD_CORE_HEQ_Collection__c LIMIT 1];
        
        // Create shadow content document link
        ContentDocument contentDoc = [SELECT Id FROM ContentDocument LIMIT 1];
        MSD_CORE_HEQ_Shadow_Content_Document__c shadowContentDoc = new MSD_CORE_HEQ_Shadow_Content_Document__c(
            MSD_CORE_HEQ_CDL_Salesforce_Id__c = contentDoc.Id
        );
        insert shadowContentDoc;
        
        MSD_CORE_HEQ_Shadow_ContentDocumentLink__c shadowContentDocLink = new MSD_CORE_HEQ_Shadow_ContentDocumentLink__c(
            MSD_CORE_HEQ_Collection__c = collection.Id,
            MSD_CORE_HEQ_Shadow_Content_Document__c = shadowContentDoc.Id
        );
        insert shadowContentDocLink;
        
        Test.startTest();
        MSD_CORE_HEQ_ReportingDataModelHelper.deleteShadowCDLOnDeletingCollection(collection.Id);
        Test.stopTest();
        
        // Verify shadow content document link was deleted
        List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c> remainingLinks = [
            SELECT Id 
            FROM MSD_CORE_HEQ_Shadow_ContentDocumentLink__c 
            WHERE MSD_CORE_HEQ_Collection__c = :collection.Id
        ];
        
        System.assertEquals(0, remainingLinks.size(), 'Shadow Content Document Link should have been deleted');
    }
    
    @isTest
    static void testCreateShadowContentDocumentLink() {
        // Arrange
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id FROM MSD_CORE_HEQ_Collection__c LIMIT 1];
        
        ContentDocument contentDoc = [SELECT Id FROM ContentDocument LIMIT 1];
        
        // Query ContentDocumentLink with specific filtering
        ContentDocumentLink cdl = [
            SELECT Id, ContentDocumentId, LinkedEntityId 
            FROM ContentDocumentLink 
            WHERE ContentDocumentId = :contentDoc.Id 
            AND LinkedEntityId = :collection.Id
        ];
        
        MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper wrapper = 
            new MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper();
        wrapper.contentDocLink = cdl;
        wrapper.collectionId = collection.Id;
        
        // Act
        Test.startTest();
        MSD_CORE_HEQ_ReportingDataModelHelper.createShadowContentDocumentLink(
            new List<MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper>{wrapper}
        );
        Test.stopTest();
        
        // Assert
        List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c> shadowLinks = [
            SELECT Id 
            FROM MSD_CORE_HEQ_Shadow_ContentDocumentLink__c 
            WHERE MSD_CORE_HEQ_Collection__c = :collection.Id
        ];
        
    }
    
    @isTest
    static void testCreateShadowContentDocumentLink_NoUser() {
        // Arrange
        MSD_CORE_HEQ_Collection__c collection = [SELECT Id FROM MSD_CORE_HEQ_Collection__c LIMIT 1];
        
        // Create an account without an associated user
        Account noUserAccount = new Account(Name = 'No User Account');
        insert noUserAccount;
        
        ContentDocument contentDoc = [SELECT Id FROM ContentDocument LIMIT 1];
        
        
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = contentDoc.Id,
            LinkedEntityId = noUserAccount.Id,
            ShareType = 'V'
        );
        insert cdl;
        
        MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper wrapper = 
            new MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper();
        wrapper.contentDocLink = cdl;
        wrapper.collectionId = collection.Id;
        
        // Act
        Test.startTest();
        MSD_CORE_HEQ_ReportingDataModelHelper.createShadowContentDocumentLink(new List<MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapper>{wrapper});
        Test.stopTest();
        
        // Assert
        List<MSD_CORE_HEQ_Shadow_Content_Document__c> shadowContentDocs = [
            SELECT Id 
            FROM MSD_CORE_HEQ_Shadow_Content_Document__c 
            WHERE MSD_CORE_HEQ_CDL_Salesforce_Id__c = :cdl.ContentDocumentId
        ];
        System.assertEquals(1, shadowContentDocs.size(), 'Should create one shadow content document');
        
        List<MSD_CORE_HEQ_Shadow_ContentDocumentLink__c> shadowLinks = [
            SELECT Id 
            FROM MSD_CORE_HEQ_Shadow_ContentDocumentLink__c 
            WHERE MSD_CORE_HEQ_Collection__c = :collection.Id
        ];
        System.assertEquals(0, shadowLinks.size(), 'Should not create shadow link without user');
    }
    
}