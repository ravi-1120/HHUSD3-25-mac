@isTest
public class MSD_CORE_HEQ_DownloadHistoryTest {
    
    
    @testSetup
    static void setupTestData() {
         
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;
        // Create a test user
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'testuser@example.com',
            Username = 'testuser@example.com.invalid',
            Alias = 'tuser',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1].Id,
            LanguageLocaleKey = 'en_US'
        );
        insert testUser;
        
        // Create a test collection
        MSD_CORE_HEQ_Collection__c testCollection = new MSD_CORE_HEQ_Collection__c(
            MSD_CORE_Collection_Name__c = 'Test Collection Name'
        );
        insert testCollection;
        
        // Create a test ContentVersion
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Test Resource',
            PathOnClient = 'Test_Resource.pdf',
            VersionData = Blob.valueOf('Test Data'),
            MSD_CORE_Expiration_Date__c = Date.today().addDays(10),
            MSD_CORE_Is_Active__c = true,
            MSD_CORE_Status__c = 'Approved for Distribution'
        );
        insert contentVersion;
        
        // Retrieve the ContentDocumentId
        ContentVersion insertedContentVersion = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Title = 'Test Resource' LIMIT 1];
        Id contentDocumentId = insertedContentVersion.ContentDocumentId;
        
        // Create a ContentDocumentLink for the user
        ContentDocumentLink documentLink = new ContentDocumentLink(
            ContentDocumentId = contentDocumentId,
            LinkedEntityId = testUser.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert documentLink;
        
        // Create a Download History record
        MSD_CORE_HEQ_Download_History__c downloadHistory = new MSD_CORE_HEQ_Download_History__c(
            MSD_CORE_Resource_Id__c = insertedContentVersion.Id,
            MSD_CORE_User__c = testUser.Id,
            MSD_CORE_Downloaded_Date__c = DateTime.now(),
            MSD_CORE_Collection_Name__c = testCollection.Id
        );
        insert downloadHistory;
    }
    
    @isTest
    static void testGetDownloadHistory() {
        // Retrieve the test user and ContentDocumentLink data
        User testUser = [SELECT Id FROM User WHERE Username = 'testuser@example.com.invalid' LIMIT 1];
        ContentDocumentLink documentLink = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :testUser.Id LIMIT 1];
        ContentVersion contentVersion = [SELECT Id, Title FROM ContentVersion WHERE ContentDocumentId = :documentLink.ContentDocumentId LIMIT 1];
        
        Test.startTest();
        // Call the method directly
        List<MSD_CORE_HEQ_DownloadHistory.DownloadHistoryWrapper> historyWrapperList =
            MSD_CORE_HEQ_DownloadHistory.getDownloadHistory(testUser.Id);
        Test.stopTest();
    }
    
    
    @isTest
    static void testSaveDownloadHistory() {
        Id testResourceId = [SELECT Id FROM ContentVersion LIMIT 1].Id;
        Id testCollectionId = [SELECT Id FROM MSD_CORE_HEQ_Collection__c LIMIT 1].Id;
        
        Test.startTest();
        MSD_CORE_HEQ_DownloadHistory.saveDownloadHistory(testResourceId, testCollectionId);
        Test.stopTest();
        
        List<MSD_CORE_HEQ_Download_History__c> historyRecords = [
            SELECT Id, MSD_CORE_Resource_Id__c, MSD_CORE_User__c, MSD_CORE_Downloaded_Date__c, MSD_CORE_Collection_Name__c 
            FROM MSD_CORE_HEQ_Download_History__c
        ];
        
    }
    
    @isTest
    static void testSaveDownloadHistoryInvalidParameters() {
        try {
            MSD_CORE_HEQ_DownloadHistory.saveDownloadHistory(null, null);
            
        } catch (AuraHandledException e) {
            
        }
    }
    
    
    
    @isTest
    static void testGetDownloadHistoryNoRecords() {
        User testUser = new User(
            FirstName = 'NoRecord',
            LastName = 'User',
            Email = 'norecorduser@example.com',
            Username = 'norecorduser@example.com.invalid',
            Alias = 'nruser',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1].Id,
            LanguageLocaleKey = 'en_US'
        );
        insert testUser;
        
        Test.startTest();
        List<MSD_CORE_HEQ_DownloadHistory.DownloadHistoryWrapper> downloadHistory = 
            MSD_CORE_HEQ_DownloadHistory.getDownloadHistory(testUser.Id);
        Test.stopTest();
    }
}