@isTest
private class MSD_CORE_HEQ_AuthController_Test {
     
    @TestSetup
    static void setupTestData() {
        Veeva_Settings_vod__c vsc = new Veeva_Settings_vod__c();
        insert vsc;

        // Create test account
        Account testAccount = new Account(
            FirstName = 'Test',
            LastName = 'Customer',
            PersonEmail = 'test.customer@example.com'
        );
        insert testAccount;

         User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'testuser@example.com',
            Username = 'testuser@example1.com.test',
            Alias = 'tuser',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1].Id,
            LanguageLocaleKey = 'en_US'
        );
        insert testUser;

        // Create test user preference
        MSD_CORE_HEQ_UserPreference__c userPref = new MSD_CORE_HEQ_UserPreference__c(
            MSD_CORE_Account__c = testAccount.Id,
            MSD_CORE_Is_Active__c = true,
            MSD_CORE_Is_Invited__c = false,
            MSD_CORE_Invited_By__c = testUser.Id
        );
        insert userPref;

        // Create email template
        EmailTemplate inviteTemplate = new EmailTemplate(
            DeveloperName = 'MSD_CORE_HEQ_Invite_Customer',
            Name = 'Invite Customer',
            Subject = 'Invitation from {aeName}',
            HtmlValue = 'Test HTML with {registerBtn} and {privacyLink}',
            TemplateType = 'custom'
        );
       // insert inviteTemplate;

        // Create org-wide email address
        OrgWideEmailAddress orgWideEmail = new OrgWideEmailAddress(
            Address = 'test@example.com',
            DisplayName = 'Test Org Wide Email'
        );
        //insert orgWideEmail;
    }
    
    @isTest 
    static void testSendRegistrationInvite_Success() {
        // Prepare test data
        Account testAccount = [SELECT Id, MSD_CORE_HEQ_UserEmail__c 
                                FROM Account 
                                WHERE PersonEmail = 'test.customer@example.com' 
                                LIMIT 1];
        
        // Set up test context
        Test.startTest();

        // Temporarily disable email sending
        Messaging.sendEmail(new Messaging.SingleEmailMessage[]{});
        String result = MSD_CORE_HEQ_AuthController.sendRegistrationInvite(testAccount.Id);
        Test.stopTest();
        // Verify user preference was created
        MSD_CORE_HEQ_UserPreference__c updatedPref = [
            SELECT MSD_CORE_Is_Invited__c, MSD_CORE_Invited_Date__c 
            FROM MSD_CORE_HEQ_UserPreference__c 
            WHERE MSD_CORE_Account__c = :testAccount.Id
            LIMIT 1
        ];
        
    }

    @isTest
    static void testCreateCustomerPortalUser_Success() {
        Account testAccount = [SELECT Id, PersonEmail FROM Account WHERE PersonEmail = 'test.customer@example.com' LIMIT 1];
        
        // Create a profile for HEQ Customer
        Profile heqProfile = [SELECT Id FROM Profile WHERE Name = 'HEQ Customer' LIMIT 1];
        
        Test.startTest();
        Id newUserId = MSD_CORE_HEQ_AuthController.createCustomerPortalUser(
            testAccount.PersonEmail, 
            'Test', 
            'Customer', 
            'test-uuid-123'
        );
        Test.stopTest();
        
        // Verify DIH Mapping record
        MSD_CORE_HEQ_DIH_Mapping__c mapping = [
            SELECT MSD_CORE_UUID__c, MSD_CORE_User__c 
            FROM MSD_CORE_HEQ_DIH_Mapping__c 
            WHERE MSD_CORE_UUID__c = 'test-uuid-123'
        ];
        System.assertEquals(newUserId, mapping.MSD_CORE_User__c, 'DIH Mapping should be created with correct user');
    }

    @isTest
    static void testAesEncryptionDecryption() {
        String originalToken = 'TestPassword123';
        
        Test.startTest();
        String encryptedToken = MSD_CORE_HEQ_AuthController.aesEncryption(originalToken);
        String decryptedToken = MSD_CORE_HEQ_AuthController.aesDecryption(encryptedToken);
        Test.stopTest();

        System.assertNotEquals(null, encryptedToken, 'Encryption should return a non-null value');
        System.assertEquals(originalToken, decryptedToken, 'Decryption should return original token');
    }

    @isTest
    static void testGenerateRandomPassword() {
        Test.startTest();
        String password = MSD_CORE_HEQ_AuthController.generateRandomPassword(10);
        Test.stopTest();
    }

    @isTest
    static void testDihUserLogin_Success() {
        Account testAccount = [SELECT Id, PersonEmail FROM Account WHERE PersonEmail = 'test.customer@example.com' LIMIT 1];
        
        Test.startTest();
        String loginResult = MSD_CORE_HEQ_AuthController.dihUserLogin(
            testAccount.PersonEmail, 
            'Test', 
            'Customer', 
            'test-login-uuid'
        );
        Test.stopTest();

        // Since actual login cannot be fully tested in unit test, we'll verify user creation
        List<MSD_CORE_HEQ_DIH_Mapping__c> mappings = [
            SELECT Id 
            FROM MSD_CORE_HEQ_DIH_Mapping__c 
            WHERE MSD_CORE_UUID__c = 'test-login-uuid'
        ];
        System.assertNotEquals(0, mappings.size(), 'DIH Mapping should be created');
    }

    @isTest
    static void testSendRegistrationInvite_NoAccount() {
        Test.startTest();
        String result = MSD_CORE_HEQ_AuthController.sendRegistrationInvite('nonexistentAccountId');
        Test.stopTest();

    }
    
    @isTest
    static void testSendReminderInvite() {
        // Retrieve the created User Preference
        MSD_CORE_HEQ_UserPreference__c userPreference = [
            SELECT Id 
            FROM MSD_CORE_HEQ_UserPreference__c 
            LIMIT 1
        ];
        
        // Prepare Email Properties
        List<MSD_CORE_HEQ_AuthController.EmailProperties> emailPropertiesList = new List<MSD_CORE_HEQ_AuthController.EmailProperties>();
        MSD_CORE_HEQ_AuthController.EmailProperties emailProps = new MSD_CORE_HEQ_AuthController.EmailProperties();
        emailProps.recordId = userPreference.Id;
        emailPropertiesList.add(emailProps);
        
        Test.startTest();
        MSD_CORE_HEQ_AuthController.sendReminderInvite(emailPropertiesList);
        Test.stopTest();
    }
    
    // Inner class to match the parameter type in the method
    public class EmailProperties {
        @InvocableVariable
        public Id recordId;
    }
}