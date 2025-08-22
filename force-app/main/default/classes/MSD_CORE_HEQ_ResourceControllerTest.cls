@isTest
public class MSD_CORE_HEQ_ResourceControllerTest {
    
    @isTest
    static void testNoMetadataRecords() {
        // Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User testUser = new User(
            Username = 'test321user@test.com',
            Lastname = 'test321user',
            Email = 'testuser2@msd.com',
            Alias = '321user',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'ISO-8859-1',
            LanguageLocaleKey = 'en_US',
            UserRoleId = null
        );
        insert testUser;
        
        System.runAs(testUser) {
            Veeva_Settings_vod__c vsc = new Veeva_Settings_vod__c();
            insert vsc;
            
            PW_Robot_User__c rob = new PW_Robot_User__c();
            rob.Name = 'RobotUserSetting';
            rob.External_ID__c = 'MSD-000001';
            rob.Robot_User__c = 'testuser@merck.com.invalid';
            insert rob;
            
            ContentVersion contentVersion = new ContentVersion(
                Title = 'Test Content',
                PathOnClient = 'testFile2.txt',
                VersionData = Blob.valueOf('Test content 2'),
                Origin = 'H',
                IsMajorVersion = true
            );
            insert contentVersion;
            
            Test.startTest();
            try {
                List<Map<String, Object>> result = MSD_CORE_HEQ_ResourceController.FileDetails(contentVersion.Id);
                
                System.assertNotEquals(result, null, 'The result should not be null');
                System.assertEquals(result.size(), 0, 'There should be no records returned since there is no metadata matching the profile');
            } catch (AuraHandledException e) {
                System.debug('Caught AuraHandledException: ' + e.getMessage());
            } catch (Exception e) {
                System.assert(false, 'An unexpected exception was thrown: ' + e.getMessage());
            }
            Test.stopTest();
        }
    }
    
    
    @isTest
    static void testGetS3URL() {
        
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;
        
        ContentVersion cv = new ContentVersion(
            Title = 'Test File',
            PathOnClient = 'testfile.txt',
            VersionData = Blob.valueOf('Test data'),
            MSD_CORE_S3_Source_Path__c = 'https://s3.amazonaws.com/test-bucket/testfile.txt'
        );
        insert cv;
        
        Id contentVersionId = cv.Id;
        
        Test.startTest();
        String result = MSD_CORE_HEQ_ResourceController.getS3URL(contentVersionId);  
        Test.stopTest();
        
        System.assertEquals('https://s3.amazonaws.com/test-bucket/testfile.txt', result, 'The S3 URL should match the expected value');
    }
    
    @isTest
    static void testGetS3URL_withExceptionHandling() {
        
        Id invalidContentVersionId = '068000000000000AAA';  // Invalid Id format for ContentVersion
        
        Test.startTest();
        String result = MSD_CORE_HEQ_ResourceController.getS3URL(invalidContentVersionId);  // Call the method with an invalid Id
        Test.stopTest();
        
        System.assertEquals(null, result, 'The result should be null when no matching ContentVersion is found.');
    }
    
    public class CustomerResourceWrapper {
        public String customerName;
        public String customerEmail;
        public List<ResourceWrapper> resources = new List<ResourceWrapper>();
        
        public CustomerResourceWrapper(String customerName, String customerEmail) {
            this.customerName = customerName;
            this.customerEmail = customerEmail;
        }
    }
    
    public class ResourceWrapper {
        public String resourceName;
        public String resourceId;
        public String lastSharedDate;
        public String resourceCode;
        public String orderId;
        public Boolean showReshareLink;
        public String externalLink;
        
        public ResourceWrapper(String resourceName, String resourceId, String lastSharedDate,
                               String resourceCode, String orderId, Boolean showReshareLink, String externalLink) {
                                   this.resourceName = resourceName;
                                   this.resourceId = resourceId;
                                   this.lastSharedDate = lastSharedDate;
                                   this.resourceCode = resourceCode;
                                   this.orderId = orderId;
                                   this.showReshareLink = showReshareLink;
                                   this.externalLink = externalLink;
                               }
    }
    
    @isTest
    public static void testGetCustomerResources() {
        
        User testUser = new User(
            Username = 'AEHEQUsertest@example.com',
            LastName = 'resourceUser',
            Email = 'resourceUser@msd.com',
            Alias = 'res0user',
            ProfileId = UserInfo.getProfileId(),
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );
        insert testUser;
        
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;
        
        Veeva_Settings_vod__c vsc = new Veeva_Settings_vod__c();
        insert vsc;
        
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
        
        MSD_CORE_HEQ_Order_History__c order1 = new MSD_CORE_HEQ_Order_History__c(
            MSD_CORE_HEQ_Customer_Name__c = 'Customer 1',
            MSD_CORE_HEQ_Email__c = 'customer1@example.com',
            MSD_CORE_HEQ_Resource_Name__c = 'Resource 1',
            MSD_CORE_HEQ_Resource_ID__c = '12345',
            MSD_CORE_HEQ_Last_Shared__c = System.now(),
            MSD_CORE_HEQ_Resource_Code__c = 'Code1',
            MSD_CORE_HEQ_Account__c = testAccount.Id,
            MSD_CORE_HEQ_Order_Type__c = 'e-Delivery',
            CreatedById = testUser.Id
        );
        
        MSD_CORE_HEQ_Order_History__c order2 = new MSD_CORE_HEQ_Order_History__c(
            MSD_CORE_HEQ_Customer_Name__c = 'Customer 2',
            MSD_CORE_HEQ_Email__c = 'customer2@example.com',
            MSD_CORE_HEQ_Resource_Name__c = 'Resource 2',
            MSD_CORE_HEQ_Resource_ID__c = '67890',
            MSD_CORE_HEQ_Last_Shared__c = System.now(),
            MSD_CORE_HEQ_Resource_Code__c = 'Code2',
            MSD_CORE_HEQ_Account__c = testAccount.Id,
            MSD_CORE_HEQ_Order_Type__c = 'e-Delivery',
            CreatedById = testUser.Id
        );
        
        insert new List<MSD_CORE_HEQ_Order_History__c> { order1, order2 };
            
            ContentVersion contentVersion1 = new ContentVersion(
                Title = 'Resource 1 Title',
                MSD_CORE_Is_Active__c = true,
                MSD_CORE_Status__c = 'Approved for Distribution',
                PathOnClient = 'path/to/resource1',
                VersionData = Blob.valueOf('Resource 1 Content'),
                IsMajorVersion = true,
                origin = 'H'
            );
        
        ContentVersion contentVersion2 = new ContentVersion(
            Title = 'Resource 2 Title',
            MSD_CORE_Is_Active__c = false,
            MSD_CORE_Status__c = 'Approved for Distribution',
            PathOnClient = 'path/to/resource2',
            VersionData = Blob.valueOf('Resource 2 Content'),
            IsMajorVersion = true,
            origin = 'H'
        );
        
        insert new List<ContentVersion> { contentVersion1, contentVersion2 };
            
            
            List<ContentDocument> docs = [SELECT Id FROM ContentDocument];
        
        ContentDocumentLink docLink1 = new ContentDocumentLink(
            ContentDocumentId = docs[0].Id,
            LinkedEntityId = testUser.Id,
            ShareType = 'V'
        );
        
        ContentDocumentLink docLink2 = new ContentDocumentLink(
            ContentDocumentId = docs[1].Id,
            LinkedEntityId = testUser.Id,
            ShareType = 'V'
        );
        
        insert new List<ContentDocumentLink> { docLink1, docLink2 };
            
            
            Test.startTest();
        String result = MSD_CORE_HEQ_ResourceController.getCustomerResources(); // Call the actual method
        Test.stopTest();
        
        List<CustomerResourceWrapper> resources = (List<CustomerResourceWrapper>) JSON.deserialize(result, List<CustomerResourceWrapper>.class);
        
        System.assertEquals(0, resources.size(), 'There should be 0 customers in the result.');
        
    }
    
    @isTest
    static void testGetResourceDetails() {
        String metadataType = 'Business_Rule__mdt';
        String recordApiName = 'TestRecordApiName';
        List<String> fieldNames = new List<String>{
            'MSD_CORE_Is_Active__c',
                'MSD_CORE_HEQ_Open__c',
                'MSD_CORE_HEQ_Print_To_Customer__c'
                };
                    
                    Test.startTest();
        Map<String, String> result;
        try {
            result = MSD_CORE_HEQ_ResourceController.getResourceDetails(metadataType, recordApiName, fieldNames);
        } catch (Exception e) {
            System.assert(false, 'Unexpected exception: ' + e.getMessage());
        }
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals(0, result.size(), 'The result map should be empty because there is no metadata to query in a test context');
    }
    
    
    @isTest
    static void testSendEmailNotification() {
        
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;
        
        Veeva_Settings_vod__c vsc = new Veeva_Settings_vod__c();
        insert vsc;
        
        Account mockAccount = new Account(Name = 'Test Account');
        insert mockAccount;
        
        List<Map<String, String>> userInfoMapList = new List<Map<String, String>>{
            new Map<String, String>{
                'name' => 'Test User',
                    'email' => 'testuser@example.com',
                    'accountId' => mockAccount.Id
                    }
        };
            
            String orderNum = 'ORD12345';
        String resourceName = 'Test Resource';
        String resourceID = 'RES56789';
        String username = 'Test AE Name';
        String recordID = '00Pxx0000001aBc';
        String userId = UserInfo.getUserId();
        String externallink = 'https://example.com/resource/download';
        String accountName = 'Test Account';
        String videoLink = 'Video';
        
        EmailTemplate emailTemplate = [SELECT Id FROM EmailTemplate LIMIT 1];
        
        OrgWideEmailAddress orgWideEmail = [SELECT Id FROM OrgWideEmailAddress LIMIT 1];
        
        Test.startTest();
        
        String result = MSD_CORE_HEQ_ResourceController.sendEmailNotification(
            userInfoMapList,
            orderNum,
            resourceName,
            resourceID,
            username,
            recordID,
            userId,
            externallink,
            accountName,
            videoLink
        );
        
        Test.stopTest();
        
        System.assertEquals('Emails sent successfully.', result, 'The method should return a success message.');
        
        List<MSD_CORE_HEQ_Order_History__c> orderHistoryRecords = [
            SELECT MSD_CORE_HEQ_Customer_Name__c, MSD_CORE_HEQ_Email__c, MSD_CORE_HEQ_Resource_Name__c, MSD_CORE_HEQ_Resource_ID__c 
            FROM MSD_CORE_HEQ_Order_History__c
        ];
        System.assertEquals(1, orderHistoryRecords.size(), 'One order history record should be created.');
        System.assertEquals('Test User', orderHistoryRecords[0].MSD_CORE_HEQ_Customer_Name__c, 'Order history record should have the correct customer name.');
        System.assertEquals('Test Resource', orderHistoryRecords[0].MSD_CORE_HEQ_Resource_Name__c, 'Order history record should have the correct resource name.');
    }
    
    @isTest
    static void testResendEmailNotification() {
        
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;
        
        Veeva_Settings_vod__c vsc = new Veeva_Settings_vod__c();
        insert vsc;
        // Step 1: Create mock Account record
        Account mockAccount = new Account(Name = 'Test Account');
        insert mockAccount;
        
        // Step 2: Create mock ContentVersion record
        ContentVersion mockContentVersion = new ContentVersion(
            Title = 'Test Content',
            PathOnClient = 'TestFile.pdf',
            VersionData = Blob.valueOf('Test Content'),
            MSD_CORE_HEQ_Content_Type__c = 'Video'
        );
        insert mockContentVersion;
        
        // Step 3: Create required input parameters
        String username = 'Test AE Name';
        String email = 'testuser@example.com';
        String resourceId = 'RES56789';
        String resourceName = 'Test Resource';
        String orderNum = 'ORD12345';
        String userId = UserInfo.getUserId();
        String recordID = mockContentVersion.Id;
        String customername = 'Test User';
        String externalLink = 'https://example.com/resource/download';
        String accountName = mockAccount.Name;
        String videoLink = null;
        
        Test.startTest();
        
        // Step 4: Call the method under test
        String result = MSD_CORE_HEQ_ResourceController.resendEmailNotification(
            username,
            email,
            resourceId,
            resourceName,
            orderNum,
            userId,
            recordID,
            customername,
            externalLink,
            accountName,
            videoLink
        );
        
        Test.stopTest();
        
        // Step 5: Validate the results
        System.assertEquals('success', result, 'The method should return "success".');
        
        // Verify email records and order history records were created
        List<MSD_CORE_HEQ_Order_History__c> orderHistoryRecords = [
            SELECT MSD_CORE_HEQ_Customer_Name__c, MSD_CORE_HEQ_Email__c, MSD_CORE_HEQ_Resource_Name__c, MSD_CORE_HEQ_Resource_ID__c 
            FROM MSD_CORE_HEQ_Order_History__c
        ];
        System.assertEquals(1, orderHistoryRecords.size(), 'One order history record should be created.');
        System.assertEquals('Test User', orderHistoryRecords[0].MSD_CORE_HEQ_Customer_Name__c, 'Order history record should have the correct customer name.');
        System.assertEquals('Test Resource', orderHistoryRecords[0].MSD_CORE_HEQ_Resource_Name__c, 'Order history record should have the correct resource name.');
    }
    
    @isTest
    static void testGetCustomerPrintOrders() {
        // Step 1: Create Robot User Record
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;
        
        // Step 2: Create ContentVersion Record
        ContentVersion cv = new ContentVersion();
        cv.Title = 'Test Document';
        cv.PathOnClient = 'TestDocument.pdf';
        cv.VersionData = Blob.valueOf('Test Content');
        cv.IsMajorVersion = true;
        cv.MSD_CORE_Status__c = 'Approved for Distribution';
        cv.MSD_CORE_Is_Active__c = true;
        cv.Origin = 'H'; // Assuming 'H' is valid for your organization
        insert cv;
        
        // Retrieve the associated ContentDocumentId
        ContentVersion insertedContentVersion = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id];
        String contentDocumentId = insertedContentVersion.ContentDocumentId;
        
        // Step 3: Create ContentDocumentLink Record
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = rob.Id; // Use the Robot User's Id as the linked entity
        cdl.ContentDocumentId = contentDocumentId;
        cdl.Visibility = 'AllUsers';
        insert cdl;
        
        // Step 4: Additional Setup for testGetCustomerPrintOrders
        // Create a User record
        User testUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        
        // Create a secondary user to act as the customer
        User customerUser = new User(
            FirstName = 'tesHEQ',
            LastName = 'cuscustomer',
            Email = 'cuscustomerheq@msd.com',
            Username = 'cuscustomerheq@msd.com.invalid' + System.currentTimeMillis(),
            Alias = 'eqcust',
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1].Id,
            LanguageLocaleKey = 'en_US'
        );
        insert customerUser;
        
        // Create Address record
        MSD_CORE_HEQ_Address__c address = new MSD_CORE_HEQ_Address__c(
            MSD_CORE_HEQ_Address_1__c = '123 Test St',
            MSD_CORE_HEQ_Address_2__c = 'Suite 101',
            MSD_CORE_HEQ_City__c = 'Test City',
            MSD_CORE_HEQ_State__c = 'Test State',
            MSD_CORE_HEQ_Zip_Code__c = '12345'
        );
        insert address;
        
        // Create Order
        MSD_CORE_HEQ_Order__c testOrder = new MSD_CORE_HEQ_Order__c(
            MSD_CORE_Requestor__c = testUser.Id,
            MSD_CORE_Customer__c = customerUser.Id, // Assign the User ID
            MSD_CORE_HEQ_Address__c = address.Id,
            MSD_CORE_Order_Status__c = 'ENTERED',
            MSD_CORE_HEQ_Tracking_Number__c = 'TRK12345',
            MSD_CORE_HEQ_Carrier__c = 'Test Carrier'
        );
        insert testOrder;
        
        // Create Order Items
        MSD_CORE_HEQ_Order_Items__c testOrderItem = new MSD_CORE_HEQ_Order_Items__c(
            MSD_CORE_Resource_Id__c = insertedContentVersion.Id, // Use the ContentVersion Id
            MSD_CORE_Item_Quantity__c = 10,
            MSD_CORE_Print_File_Name__c = 'TestFile.pdf',
            MSD_CORE_HEQ_ItemCode__c = 'ITEM123',
            MSD_CORE_HEQ_Order__c = testOrder.Id
        );
        insert testOrderItem;
        
        // Step 5: Run the Method to Test
        Test.startTest();
        List<Object> result = MSD_CORE_HEQ_ResourceController.getCustomerPrintOrders(false, null);
        Test.stopTest();
        
        // Step 6: Assertions
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals(1, result.size(), 'There should be one order wrapper in the result');
    }
    
}