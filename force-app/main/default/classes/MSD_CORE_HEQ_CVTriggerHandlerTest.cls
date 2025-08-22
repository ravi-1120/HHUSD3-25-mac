@isTest
public class MSD_CORE_HEQ_CVTriggerHandlerTest {
 
    @isTest
    static void testAfterUpdate() {
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;

        MSD_CORE_Setting__c setting = new MSD_CORE_Setting__c();
        setting.Name = 'LIST_MANAGER';
        setting.MSD_CORE_Active__c = true; 
        setting.MSD_CORE_Description__c = 'Description';
        setting.MSD_CORE_Country_Code__c = 'US1';
        setting.MSD_CORE_External_ID__c = '12345';
        setting.MSD_CORE_Value__c = '{"notifyEmailList": "testuser1@merck.com;testuser2@merck.com", "notifySenderDisplayName": "Test Sender"}'; // Mock JSON value for settings
        insert setting;

        ContentVersion contentVersion = new ContentVersion(
            Title = 'Test Content',
            PathOnClient = 'TestContent.txt',
            VersionData = Blob.valueOf('Test data')
        );
        insert contentVersion; 

        ContentVersion oldCV = [SELECT Id, Title FROM ContentVersion WHERE Id = :contentVersion.Id LIMIT 1];
        oldCV.Title = 'Old Test Content'; 
        update oldCV;

        Test.startTest();
        
        MSD_CORE_HEQ_CVTriggerHandler triggerHandler = new MSD_CORE_HEQ_CVTriggerHandler();
        
        triggerHandler.afterUpdate(oldCV, contentVersion);
        
        Integer emailInvocations = Limits.getEmailInvocations();
        
        System.assertEquals(1, emailInvocations, 'Expected one email to be sent during the test.');

        Test.stopTest();
    }

    // @isTest
    // static void testBulkMethods() {
    //     List<PW_Robot_User__c> robots = new List<PW_Robot_User__c>();
    //     for (Integer i = 0; i < 5; i++) {
    //         robots.add(new PW_Robot_User__c(
    //             Name = 'RobotUser' + i,
    //             External_ID__c = 'MSD-00000' + i,
    //             Robot_User__c = 'testuser' + i + '@merck.com.invalid'
    //         ));
    //     }
    //     insert robots;

    //     MSD_CORE_Setting__c setting = new MSD_CORE_Setting__c();
    //     setting.Name = 'LIST_MANAGER';
    //     setting.MSD_CORE_Active__c = true;
    //     setting.MSD_CORE_Value__c = '{"notifyEmailList": "testuser1@merck.com;testuser2@merck.com", "notifySenderDisplayName": "Test Sender"}';
    //     insert setting;

    //     Test.startTest();
    //     MSD_CORE_HEQ_CVTriggerHandler triggerHandler = new MSD_CORE_HEQ_CVTriggerHandler();
    //     triggerHandler.bulkBefore(); 
    //     triggerHandler.bulkAfter(); 
    //     Test.stopTest();
    // }

    @isTest
    static void testBeforeInsert() {
        ContentVersion contentVersion = new ContentVersion(
            Title = 'New Content',
            PathOnClient = 'NewContent.txt',
            VersionData = Blob.valueOf('New content data')
        );

        Test.startTest();
        MSD_CORE_HEQ_CVTriggerHandler triggerHandler = new MSD_CORE_HEQ_CVTriggerHandler();
        triggerHandler.beforeInsert(contentVersion); 
        Test.stopTest();
    }

    // @isTest
    // static void testBeforeUpdate() {
    //     ContentVersion contentVersion = new ContentVersion(
    //         Title = 'Original Content',
    //         PathOnClient = 'OriginalContent.txt',
    //         VersionData = Blob.valueOf('Original content data')
    //     );
    //     insert contentVersion;

    //     ContentVersion updatedCV = [SELECT Id, Title FROM ContentVersion WHERE Id = :contentVersion.Id];
    //     updatedCV.Title = 'Updated Content'; 

    //     Test.startTest();
    //     MSD_CORE_HEQ_CVTriggerHandler triggerHandler = new MSD_CORE_HEQ_CVTriggerHandler();
    //     triggerHandler.beforeUpdate(contentVersion, updatedCV); 
    //     Test.stopTest();
    // }

    // @isTest
    // static void testBeforeDelete() {
    //     ContentVersion contentVersion = new ContentVersion(
    //         Title = 'Content to Delete',
    //         PathOnClient = 'ContentToDelete.txt',
    //         VersionData = Blob.valueOf('Content to be deleted')
    //     );
    //     insert contentVersion;

    //     Test.startTest();
    //     MSD_CORE_HEQ_CVTriggerHandler triggerHandler = new MSD_CORE_HEQ_CVTriggerHandler();
    //     triggerHandler.beforeDelete(contentVersion); 
    //     Test.stopTest();
    // }

    @isTest
    static void testAfterInsert() {
        ContentVersion contentVersion = new ContentVersion(
            Title = 'New Content',
            PathOnClient = 'NewContent.txt',
            VersionData = Blob.valueOf('New content data')
        );

        Test.startTest();
        MSD_CORE_HEQ_CVTriggerHandler triggerHandler = new MSD_CORE_HEQ_CVTriggerHandler();
        triggerHandler.afterInsert(contentVersion); 
        Test.stopTest();
    }
}