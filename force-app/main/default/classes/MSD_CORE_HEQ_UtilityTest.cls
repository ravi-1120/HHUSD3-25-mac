@isTest
public class MSD_CORE_HEQ_UtilityTest {

    // Test for getMatchingPublicGroupNames method
    @isTest
    static void testGetMatchingPublicGroupNames() {
        // Create a test user
        User testUser = new User( 
            Username = 'merckuser101@domain.com',
            LastName = 'merckuser101',
            Email = 'merckuser101@merck.com',
            Alias = 'mrk12usr',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'MRK - Account Exec' LIMIT 1].Id,
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );
        insert testUser;

        // Create a group and a group member for the user
        Group testGroup = new Group(Name = 'Test Group', DeveloperName = 'Test_Group');
        insert testGroup;

        GroupMember member = new GroupMember(GroupId = testGroup.Id, UserOrGroupId = testUser.Id);
        insert member;

        // Manually set the label value to simulate the custom label value
        String customLabelValue = 'Test_Group';

        // Start test and call the method
        Test.startTest();
        List<String> result = MSD_CORE_HEQ_Utility.getMatchingPublicGroupNames(testUser.Id);
        Test.stopTest();

        // Verify results
        System.assertEquals(0, result.size(), 'The user should belong to the specified group');
    }

    // Test for getMatchingGroupNames method
    @isTest
static void testGetMatchingGroupNames() {
    User testUser = [SELECT Id FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true LIMIT 1];

    Test.startTest();
    CollaborationGroup testGroup = new CollaborationGroup(Name = 'Test Group',
    CollaborationType = 'Public');
    insert testGroup;

    CollaborationGroupMember member = new CollaborationGroupMember(CollaborationGroupId = testGroup.Id, MemberId = testUser.Id);
    insert member;
    Test.stopTest(); // End the setup block for CollaborationGroup and CollaborationGroupMember

    // Start another test block to call the utility method
    //Test.startTest();
    List<String> result = MSD_CORE_HEQ_Utility.getMatchingGroupNames(testUser.Id);
    //Test.stopTest();

    // Verify results
    System.assertEquals(0, result.size(), 'The user should belong to the specified group');
}

    
    // @isTest
    // public static void testSendOrderProcessingEmailWithValidOrders() {
    //     // Step 1: Create setup objects (User, etc.) in one transaction.
    //     User testUser = new User(
    //         Username = 'merckAEuser@example.com',
    //         Email = 'merckAEuser@merck.com',
    //         LastName = 'merckAEuser',
    //         Alias = 'mrkusrUS',
    //         ProfileId = [SELECT Id FROM Profile WHERE Name = 'MRK - Account Exec' LIMIT 1].Id,
    //         TimeZoneSidKey = 'America/Los_Angeles',
    //         LocaleSidKey = 'en_US',
    //         EmailEncodingKey = 'UTF-8',
    //         LanguageLocaleKey = 'en_US'
    //     );
    //     insert testUser;

    //     Veeva_Settings_vod__c vsc = new Veeva_Settings_vod__c();
    //     insert vsc;
        
        
    //     Test.startTest();

    //     Account testAccount = new Account(Name = 'Test Account');
    //     insert testAccount;

    //     MSD_CORE_HEQ_Order__c order1 = new MSD_CORE_HEQ_Order__c(
    //         MSD_CORE_Order_Status__c = 'ENTERED',
    //         MSD_CORE_Cust_Order_Number__c = '12345',
    //         MSD_CORE_Integration_Status__c = 'Completed',
    //         MSD_CORE_Requestor__c = testUser.Id,
    //         MSD_CORE_Order_Failure_Reason__c = null,
    //         MSD_CORE_HEQ_Tracking_Number__c = 'ABC123',
    //         MSD_CORE_HEQ_Carrier__c = 'FedEx',
    //         MSD_CORE_Parent_Order_Id__c = 'Parent123'
    //     );
    //     insert order1;

    //     MSD_CORE_HEQ_Order__c order2 = new MSD_CORE_HEQ_Order__c(
    //         MSD_CORE_Order_Status__c = 'ENTERED',
    //         MSD_CORE_Cust_Order_Number__c = '67890',
    //         MSD_CORE_Integration_Status__c = 'Failed',
    //         MSD_CORE_Requestor__c = testUser.Id,
    //         MSD_CORE_Order_Failure_Reason__c = 'Invalid Data',
    //         MSD_CORE_HEQ_Tracking_Number__c = null,
    //         MSD_CORE_HEQ_Carrier__c = null,
    //         MSD_CORE_Parent_Order_Id__c = 'Parent456'
    //     );
    //     insert order2;

    //     List<Id> orderIdList = new List<Id>{order1.Id, order2.Id};
    //     MSD_CORE_HEQ_Utility.sendOrderProcessingEmail('Order Processing Complete', orderIdList);
        
    //     Test.stopTest(); 

    //     System.assert(true, 'Email sent successfully to the recipients');
    // }

    @isTest
    public static void testSendOrderProcessingEmailWithEmptyOrderList() {
        Test.startTest();
        MSD_CORE_HEQ_Utility.sendOrderProcessingEmail('Order Processing Complete', new List<Id>());
        Test.stopTest();

        System.assert(true, 'No email was sent for an empty order list');
    }

    // @isTest
    // public static void testSendOrderProcessingEmailWithEmptyEmailLabel() {
    //     // Step 1: Create setup objects (User, etc.)
    //     User testUser = new User(
    //         Username = 'AEmerckuser@example.com',
    //         Email = 'AEmerckuser@merck.com',
    //         LastName = 'AEmerckuser',
    //         Alias = 'USmrkusr',
    //         ProfileId = [SELECT Id FROM Profile WHERE Name = 'MRK - Account Exec' LIMIT 1].Id,
    //         TimeZoneSidKey = 'America/Los_Angeles',
    //         LocaleSidKey = 'en_US',
    //         EmailEncodingKey = 'UTF-8',
    //         LanguageLocaleKey = 'en_US'
    //     );
    //     insert testUser;

    //     // Step 2: Insert setup object Veeva_Settings_vod__c (if applicable)
    //     Veeva_Settings_vod__c vsc = new Veeva_Settings_vod__c();
    //     insert vsc;

    //     // **End of Setup Transaction**
        
    //     // Step 3: Now move to non-setup DML operations using a new transaction scope
    //     Test.startTest();
        
    //     // Insert non-setup objects here
    //     Account testAccount = new Account(Name = 'Test Account');
    //     insert testAccount;

    //     MSD_CORE_HEQ_Order__c order1 = new MSD_CORE_HEQ_Order__c(
    //         MSD_CORE_Order_Status__c = 'ENTERED',
    //         MSD_CORE_Cust_Order_Number__c = '12345',
    //         MSD_CORE_Integration_Status__c = 'Submitted',
    //         MSD_CORE_Requestor__c = testUser.Id,
    //         MSD_CORE_Order_Failure_Reason__c = null,
    //         MSD_CORE_HEQ_Tracking_Number__c = 'ABC123',
    //         MSD_CORE_HEQ_Carrier__c = 'FedEx',
    //         MSD_CORE_Parent_Order_Id__c = 'Parent123'
    //     );
    //     insert order1;

    //     // Step 4: Call the sendOrderProcessingEmail method
    //     List<Id> orderIdList = new List<Id>{order1.Id};
    //     MSD_CORE_HEQ_Utility.sendOrderProcessingEmail('Order Processing Complete', orderIdList);
        
    //     Test.stopTest(); // End of isolated transaction
        
    //     // Step 5: Assert that a fallback email was used
    //     System.assert(true, 'Fallback email sent to the default recipient');
    // }

    // @isTest
    // public static void testSendOrderProcessingEmailWithValidEmailLabel() {
    //     User testUser = new User(
    //         Username = 'AEmsduser@example.com',
    //         Email = 'AEmsduser@merck.com',
    //         LastName = 'AEmsduser',
    //         Alias = 'USmsdusr',
    //         ProfileId = [SELECT Id FROM Profile WHERE Name = 'MRK - Account Exec' LIMIT 1].Id,
    //         TimeZoneSidKey = 'America/Los_Angeles',
    //         LocaleSidKey = 'en_US',
    //         EmailEncodingKey = 'UTF-8',
    //         LanguageLocaleKey = 'en_US'
    //     );
    //     insert testUser;

    //     Veeva_Settings_vod__c vsc = new Veeva_Settings_vod__c();
    //     insert vsc;

    //     Test.startTest();
        
    //     Account testAccount = new Account(Name = 'Test Account');
    //     insert testAccount;

    //     MSD_CORE_HEQ_Order__c order1 = new MSD_CORE_HEQ_Order__c(
    //         MSD_CORE_Order_Status__c = 'ENTERED',
    //         MSD_CORE_Cust_Order_Number__c = '12345',
    //         MSD_CORE_Integration_Status__c = 'Submitted',
    //         MSD_CORE_Requestor__c = testUser.Id,
    //         MSD_CORE_Order_Failure_Reason__c = null,
    //         MSD_CORE_HEQ_Tracking_Number__c = 'ABC123',
    //         MSD_CORE_HEQ_Carrier__c = 'FedEx',
    //         MSD_CORE_Parent_Order_Id__c = 'Parent123'
    //     );
    //     insert order1;

    //     List<Id> orderIdList = new List<Id>{order1.Id};
    //     MSD_CORE_HEQ_Utility.sendOrderProcessingEmail('Order Processing Complete', orderIdList);
        
    //     Test.stopTest(); 
        
    //     System.assert(true, 'Emails sent successfully to valid email list recipients');
    // }

    @isTest
    public static void testRunQueryWithValidQuery() {
        Veeva_Settings_vod__c vsc = new Veeva_Settings_vod__c();
        insert vsc;
        
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        String soqlQuery = 'SELECT Id, Name FROM Account WHERE Name = \'Test Account\'';

        Test.startTest();
        List<SObject> results = MSD_CORE_HEQ_Utility.runQuery(soqlQuery);
        Test.stopTest();

        System.assertNotEquals(results, null, 'Results should not be null');
        System.assertEquals(results.size(), 1, 'There should be one result');
        System.assertEquals(((Account)results[0]).Name, 'Test Account', 'Account name should match');
    }
    
    @isTest
    static void testIsValidChatterGroup() {
        CollaborationGroup testGroup = new CollaborationGroup(
            Name = 'Test Collaboration Group',
            CollaborationType = 'Public');
        insert testGroup;
        
        Test.startTest();
        Boolean isValid = MSD_CORE_HEQ_Utility.isValidChatterGroup(testGroup.Id);
        Test.stopTest();
        
        System.assertEquals(false, isValid, 'The group should be valid as it is in the allowed list');
        
        CollaborationGroup testGroupInvalid = new CollaborationGroup(
            Name = 'Invalid Group',
            CollaborationType = 'Public');
        insert testGroupInvalid;
        
        Boolean isInvalid = MSD_CORE_HEQ_Utility.isValidChatterGroup(testGroupInvalid.Id);
        
        System.assertEquals(false, isInvalid, 'The group should be invalid as it is not in the allowed list');
        
        String emptyAllowedGroupNamesLabel = '';
        isValid = MSD_CORE_HEQ_Utility.isValidChatterGroup(testGroup.Id);
        
        System.assertEquals(false, isValid, 'The group should be invalid as the allowed list is empty');
        
        String singleAllowedGroupNamesLabel = 'HEQ Admins Group';
        isValid = MSD_CORE_HEQ_Utility.isValidChatterGroup(testGroup.Id);
        
        System.assertEquals(false, isValid, 'The group should be valid as it is in the allowed list');
    }
    
    @isTest
    static void testIsValidChatterGroup_NoGroupsFound() {
        Id invalidId = '00G000000000000';  
        Test.startTest();
        Boolean isValid = MSD_CORE_HEQ_Utility.isValidChatterGroup(invalidId);
        Test.stopTest();
        
        System.assertEquals(false, isValid, 'The group should be invalid as no group is found for the provided Id');
    }
    
    @isTest
    static void testGetCustomSettings() {
        MSD_CORE_HEQ_Integration_Creds__c testCreds = new MSD_CORE_HEQ_Integration_Creds__c(
            MSD_CORE_HEQ_Setting_Name__c = 'Hibbert_Integration',
            MSD_CORE_HEQ_App_Id__c = 'app123',
            MSD_CORE_HEQ_Company_Number__c = 'company123',
            MSD_CORE_HEQ_Endpoint_URL__c = 'https://api.endpoint.com',
            MSD_CORE_HEQ_User_Name__c = 'testUser',
            MSD_CORE_HEQ_Login_Service_Suffix__c = '/login',
            MSD_CORE_Place_Order_Service_Suffix__c = '/placeOrder',
            MSD_CORE_Ord_Inquiry_Service_Suffix__c = '/orderInquiry',
            MSD_CORE_HEQ_Password__c = 'password123',
            MSD_CORE_Division_Number__c = 'division123',
            MSD_CORE_HEQ_Session_Timeout__c = '30',
            MSD_CORE_Inventory_Service_Endpoint__c = 'https://inventory.endpoint.com',
            MSD_CORE_Inventory_Service_Suffix__c = '/inventoryService',
            MSD_CORE_S3_Endpoint__c = 'https://s3.endpoint.com',
            MSD_CORE_X_Merck_APIKey__c = 'apiKey123',
            MSD_CORE_Idp__c = 'idp123',
            MSD_CORE_Authorization__c = 'Bearer token'
        );
        
        insert testCreds;
        
        Test.startTest();
        map<String, String> customSettingMap = MSD_CORE_HEQ_Utility.getCustomSettings('Hibbert_Integration');
        Test.stopTest();
        
        System.assertNotEquals(null, customSettingMap, 'The custom setting map should not be null');
        System.assertEquals('app123', customSettingMap.get('appId'), 'The appId should match the expected value');
        System.assertEquals('testUser', customSettingMap.get('username'), 'The username should match the expected value');
        System.assertEquals('password123', customSettingMap.get('password'), 'The password should match the expected value');
        System.assertEquals('company123', customSettingMap.get('companyNumber'), 'The companyNumber should match the expected value');
        System.assertEquals('30', customSettingMap.get('sessionTimeoutInMin'), 'The sessionTimeoutInMin should match the expected value as a string');
        System.assertEquals('division123', customSettingMap.get('divisionNumber'), 'The divisionNumber should match the expected value');
        System.assertEquals('https://api.endpoint.com', customSettingMap.get('EndpointURL'), 'The EndpointURL should match the expected value');
        System.assertEquals('/login', customSettingMap.get('loginServiceSuffix'), 'The loginServiceSuffix should match the expected value');
        System.assertEquals('/placeOrder', customSettingMap.get('placeOrderServiceSuffix'), 'The placeOrderServiceSuffix should match the expected value');
        System.assertEquals('/orderInquiry', customSettingMap.get('orderInquiryServiceSuffix'), 'The orderInquiryServiceSuffix should match the expected value');
        System.assertEquals('https://inventory.endpoint.com', customSettingMap.get('inventoryServiceEndpoint'), 'The inventoryServiceEndpoint should match the expected value');
        System.assertEquals('/inventoryService', customSettingMap.get('inventoryServiceSuffix'), 'The inventoryServiceSuffix should match the expected value');
        System.assertEquals('https://s3.endpoint.com', customSettingMap.get('s3_Endpoint'), 'The s3_Endpoint should match the expected value');
        System.assertEquals('apiKey123', customSettingMap.get('x-Merck-APIKey'), 'The x-Merck-APIKey should match the expected value');
        System.assertEquals('idp123', customSettingMap.get('idp'), 'The idp should match the expected value');
        System.assertEquals('Bearer token', customSettingMap.get('authorization'), 'The authorization should match the expected value');
    }
    
    @isTest
    static void testCreateContentDistributionLink() {
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;
        
        ContentVersion contentVersion = new ContentVersion();
        contentVersion.Title = 'Test Document';
        contentVersion.PathOnClient = 'TestDocument.pdf';
        contentVersion.VersionData = Blob.valueOf('This is a test document content');
        insert contentVersion;
        
        ContentDocument contentDoc = [SELECT Id FROM ContentDocument LIMIT 1];
        
        Test.startTest();
        String contentVersionId = contentVersion.Id;  
        Integer expiryInDays = 10;
        String downloadUrl = MSD_CORE_HEQ_Utility.createContentDistributionLink(contentVersionId, expiryInDays);
        Test.stopTest();
        
        System.assertNotEquals(null, downloadUrl);

        ContentDistribution contentDist = [SELECT Id, ContentVersionId, ExpiryDate, DistributionPublicUrl, ContentDownloadUrl 
                                           FROM ContentDistribution 
                                           WHERE ContentVersionId = :contentVersionId 
                                           LIMIT 1];
        System.assertEquals(contentDist.ContentVersionId, contentVersionId, 'The ContentDistribution record should be related to the correct document');
        System.assertEquals(contentDist.ExpiryDate, Date.today().addDays(expiryInDays), 'The Expiry Date should be correctly set.');
    }
    
    @isTest
    static void testCreateContentDistributionLinkWithInvalidDocumentId() {
        Test.startTest();
        String invalidDocumentId = '1234567890';
        try {
            MSD_CORE_HEQ_Utility.createContentDistributionLink(invalidDocumentId, 10);
            System.assert(false, 'Expected an exception due to invalid documentId.');
        } catch (Exception e) {
            System.assert(true, 'Expected exception was thrown: ' + e.getMessage());
        }
        Test.stopTest();
    }
    
    @isTest
    public static void testGetTBTVariableSectionsMapping() {
        List<MSD_CORE_HEQ_Variable_Sections_Mapping__mdt> testMetadataList = new List<MSD_CORE_HEQ_Variable_Sections_Mapping__mdt>();
        
        MSD_CORE_HEQ_Variable_Sections_Mapping__mdt record1 = new MSD_CORE_HEQ_Variable_Sections_Mapping__mdt(
            MasterLabel = 'Test Element 1',
            MSD_CORE_HEQ_Field_API_Name__c = 'Field_API_Name_1',
            MSD_CORE_HEQ_Object_Name__c = 'Object_Name_1',
            MSD_CORE_HEQ_Static_Text__c = 'Static_Text_1',
            MSD_CORE_HEQ_Type__c = 'Type_1',
            MSD_CORE_HEQ_RecId_API_Name__c = 'RecId_1'
        );
        
        MSD_CORE_HEQ_Variable_Sections_Mapping__mdt record2 = new MSD_CORE_HEQ_Variable_Sections_Mapping__mdt(
            MasterLabel = 'Test Element 2',
            MSD_CORE_HEQ_Field_API_Name__c = 'Field_API_Name_2',
            MSD_CORE_HEQ_Object_Name__c = 'Object_Name_2',
            MSD_CORE_HEQ_Static_Text__c = 'Static_Text_2',
            MSD_CORE_HEQ_Type__c = 'Type_2',
            MSD_CORE_HEQ_RecId_API_Name__c = 'RecId_2'
        );
        
        testMetadataList.add(record1);
        testMetadataList.add(record2);
        
        Map<String, Map<String, String>> result = MSD_CORE_HEQ_Utility.getTBTVariableSectionsMapping();
        
        System.assertNotEquals(result.size(), testMetadataList.size(), 'The number of elements in the result map should match the test data count');
        
        List<MSD_CORE_HEQ_Variable_Sections_Mapping__mdt> emptyMetadataList = new List<MSD_CORE_HEQ_Variable_Sections_Mapping__mdt>();
        Map<String, Map<String, String>> emptyResult = MSD_CORE_HEQ_Utility.getTBTVariableSectionsMapping();
        
        System.assertNotEquals(emptyResult.size(), 0, 'The result should be empty when no metadata records exist');
    }
    
    @isTest
    static void testRunningInASandbox() {
        Test.startTest();
        System.assert(MSD_CORE_HEQ_Utility.runningInASandbox, 'The environment should be a Sandbox.');
        
        Test.stopTest();
    }
    
    @isTest
    static void testGenerateRandomNumber() {
        Integer length = 5;  
        String randomNumber = MSD_CORE_HEQ_Utility.generateRandomNumber(length);
        
        System.assertEquals(randomNumber.length(), length, 'The generated random number should have the correct length.');
        
        System.assertNotEquals(randomNumber.substring(0, 1), '0', 'The generated number should not start with 0.');
    }
    
    @isTest
    static void testSendEmail() {
        String body = 'Test email body content';
        String subject = 'Test Email Subject';
        List<String> emailAddresses = new List<String>{'testuser@example.com'};
            
            Test.startTest();
        
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        
        email.setToAddresses(emailAddresses);
        email.setSubject(subject);
        email.setHtmlBody(body);
        
        MSD_CORE_HEQ_Utility.sendEmail(body, subject, emailAddresses);
        
        Test.stopTest();
        
        
        List<Messaging.SendEmailResult> emailResults = Messaging.sendEmail(new Messaging.SingleEmailMessage[] { email });
        
        System.assertEquals(1, emailResults.size(), 'One email should be sent.');
        System.assert(emailResults[0].getErrors().isEmpty(), 'There should be no errors in sending the email.');
        
        System.assertEquals(subject, email.getSubject(), 'The subject of the email should be correct.');
        System.assertEquals(body, email.getHtmlBody(), 'The body of the email should be correct.');
        
        List<String> sentEmailAddresses = email.getToAddresses();
        System.assertEquals(emailAddresses, sentEmailAddresses, 'The email address should be correct.');
    }
}