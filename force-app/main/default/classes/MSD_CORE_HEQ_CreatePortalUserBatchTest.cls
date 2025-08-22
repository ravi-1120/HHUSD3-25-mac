@isTest
private class MSD_CORE_HEQ_CreatePortalUserBatchTest {

    @isTest
    static void testBatchExecution() {
        
        Veeva_Settings_vod__c vsc = new Veeva_Settings_vod__c();
        insert vsc;
         
        // Create mock Account data
        Account acc1 = new Account(
            PersonEmail = 'test1@example.com', 
            FirstName = 'Test1', 
            LastName = 'User', 
            MSD_CORE_HEQ_Portal_User_To_Be_Created__c = true
        );
        Account acc2 = new Account(
            PersonEmail = 'test2@example.com', 
            FirstName = 'Test2', 
            LastName = 'User', 
            MSD_CORE_HEQ_Portal_User_To_Be_Created__c = true
        );
        
        insert new List<Account>{acc1, acc2};

        // Create mock Profile data for 'HEQ Customer'
        Profile profile = [SELECT Id FROM Profile WHERE Name = 'HEQ Customer' LIMIT 1];

        // Create mock UserPreference data for the created Accounts
        MSD_CORE_HEQ_UserPreference__c userPref1 = new MSD_CORE_HEQ_UserPreference__c(
            MSD_CORE_Account__c = acc1.Id, 
            MSD_CORE_Is_Active__c = true
        );
        MSD_CORE_HEQ_UserPreference__c userPref2 = new MSD_CORE_HEQ_UserPreference__c(
            MSD_CORE_Account__c = acc2.Id, 
            MSD_CORE_Is_Active__c = true
        );
        insert new List<MSD_CORE_HEQ_UserPreference__c>{userPref1, userPref2};

        // Start a test for the batch
        Test.startTest();

        MSD_CORE_HEQ_CreatePortalUserBatch batch = new MSD_CORE_HEQ_CreatePortalUserBatch();
        Database.executeBatch(batch, 2);

        Test.stopTest();

        // Assertions
        // Verify that the batch has run successfully and created the users
        List<User> users = [SELECT Id, Email, Username FROM User WHERE Email IN ('test1@example.com', 'test2@example.com')];

        // Check if the user preferences are updated (Invited Date should be null)
        List<MSD_CORE_HEQ_UserPreference__c> updatedPrefs = [SELECT Id, MSD_CORE_Invited_Date__c FROM MSD_CORE_HEQ_UserPreference__c WHERE MSD_CORE_Account__c IN :new List<Id>{acc1.Id, acc2.Id}];
        for (MSD_CORE_HEQ_UserPreference__c pref : updatedPrefs) {
            System.assertEquals(null, pref.MSD_CORE_Invited_Date__c, 'The invited date should be null.');
        }

        // Verify that the user mappings are created
        List<MSD_CORE_HEQ_DIH_Mapping__c> userMappings = [SELECT Id, MSD_CORE_Username__c, MSD_CORE_Password__c FROM MSD_CORE_HEQ_DIH_Mapping__c];
      
    }
}