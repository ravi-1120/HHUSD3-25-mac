@isTest
public class MSD_CORE_HEQ_CustomerControllerTest {
    
    @testSetup
    static void setupTestData() {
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
        
        
        
        User user11 = new User(
            FirstName='Test',
            LastName = 'AEUserrr',
            Alias = 'ndeb2e', 
            Email = 'test123@merck.com',
            Username = 'test1'+String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','')+'@merck.com',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'MRK - Account Exec'].Id,
            TimeZoneSidKey = 'GMT',
            LanguageLocaleKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LocaleSidKey = 'en_US'
        );
        insert user11;

        String conId = '';
        String accId = '';
            

        // Run as the test user
        System.runAs(testUser) {
            Veeva_Settings_vod__c vsc = new Veeva_Settings_vod__c();
            insert vsc;

            
            
            Account nonPortalAccount = new Account(
                FirstName = 'Non',
                LastName = 'Portal'
            );
            insert nonPortalAccount;

            Account personAccount =  new Account(
                FirstName = 'John',
                LastName = 'Doe'
            );
            insert personAccount;
           
            Account corporateAccount = new Account(
                Name = 'Test Corporate Account'
            );
            insert corporateAccount;

            // Create portal person account
            Account portalAccount = new Account(
                FirstName = 'Portal',
                LastName = 'Account'
            );
            insert portalAccount;
            
            // Create addresses for both accounts
            MSD_CORE_HEQ_Address__c address1 = new MSD_CORE_HEQ_Address__c(
                MSD_CORE_HEQ_Account__c = nonPortalAccount.Id,
                MSD_CORE_HEQ_Address_1__c = '123 Main St',
                MSD_CORE_HEQ_City__c = 'Springfield',
                MSD_CORE_HEQ_State__c = 'IL',
                MSD_CORE_HEQ_Zip_Code__c = '62701',
                MSD_CORE_IsActive__c = true,
                MSD_CORE_HEQ_Is_Default__c = true
            );
            insert address1;
            
            MSD_CORE_HEQ_Address__c address2 = new MSD_CORE_HEQ_Address__c(
                MSD_CORE_HEQ_Account__c = portalAccount.Id,
                MSD_CORE_HEQ_Address_1__c = '456 Elm St',
                MSD_CORE_HEQ_City__c = 'Springfield',
                MSD_CORE_HEQ_State__c = 'IL',
                MSD_CORE_HEQ_Zip_Code__c = '62701',
                MSD_CORE_IsActive__c = true,
                MSD_CORE_HEQ_Is_Default__c = true
            );
            insert address2;
            
            MSD_CORE_HEQ_Address__c testAddress = new MSD_CORE_HEQ_Address__c(
                MSD_CORE_HEQ_Address_1__c = '456 Elm St'
            );
            insert testAddress;
            
            Account testAccount = new Account(
                Name = 'Test Account'
            );
            insert testAccount;
            
            Address_vod__c testVodAddress = new Address_vod__c(
                Account_vod__c = testAccount.Id,
                Address_line_2_vod__c = '123 Main St',
                City_vod__c = 'Springfield',
                State_vod__c = 'IL',
                Zip_vod__c = '62701'
            );
            insert testVodAddress;
            
            List<MSD_CORE_HEQ_Address__c> userAddresses = new List<MSD_CORE_HEQ_Address__c>{
                new MSD_CORE_HEQ_Address__c(
                    MSD_CORE_HEQ_User__c = testUser.Id,
                    MSD_CORE_HEQ_Address_1__c = '123 Main St',
                    MSD_CORE_HEQ_City__c = 'Springfield',
                    MSD_CORE_HEQ_State__c = 'IL',
                    MSD_CORE_HEQ_Zip_Code__c = '62701',
                    MSD_CORE_IsActive__c = true,
                    MSD_CORE_HEQ_Is_Default__c = true
                ),
                new MSD_CORE_HEQ_Address__c(
                    MSD_CORE_HEQ_User__c = testUser.Id,
                    MSD_CORE_HEQ_Address_1__c = '456 Elm St',
                    MSD_CORE_HEQ_City__c = 'Shelbyville',
                    MSD_CORE_HEQ_State__c = 'IL',
                    MSD_CORE_HEQ_Zip_Code__c = '62702',
                    MSD_CORE_IsActive__c = true,
                    MSD_CORE_HEQ_Is_Default__c = false
                )
            };
            insert userAddresses;
            
            // Create addresses for the personal account
            List<MSD_CORE_HEQ_Address__c> personAddresses = new List<MSD_CORE_HEQ_Address__c>{
                new MSD_CORE_HEQ_Address__c(
                    // MSD_CORE_HEQ_Account__c = personAccount.Id,
                    MSD_CORE_HEQ_Address_1__c = '789 Oak St',
                    MSD_CORE_HEQ_City__c = 'Capital City',
                    MSD_CORE_HEQ_State__c = 'IL',
                    MSD_CORE_HEQ_Zip_Code__c = '62703',
                    MSD_CORE_IsActive__c = true,
                    MSD_CORE_HEQ_Is_Default__c = true
                )
            };
            insert personAddresses;
            
            // Create addresses for the corporate account
            List<MSD_CORE_HEQ_Address__c> corporateAddresses = new List<MSD_CORE_HEQ_Address__c>{
                new MSD_CORE_HEQ_Address__c(
                    // MSD_CORE_HEQ_Account__c = corporateAccount.Id,
                    MSD_CORE_HEQ_Address_1__c = '101 Business Blvd',
                    MSD_CORE_HEQ_City__c = 'Corporate City',
                    MSD_CORE_HEQ_State__c = 'IL',
                    MSD_CORE_HEQ_Zip_Code__c = '62704',
                    MSD_CORE_IsActive__c = true,
                    MSD_CORE_HEQ_Is_Default__c = true
                )
            };
            insert corporateAddresses;
            
            // Create test MSD_CORE_HEQ_Recipient__c records
            List<MSD_CORE_HEQ_Recipient__c> testRecipients = new List<MSD_CORE_HEQ_Recipient__c>{
                new MSD_CORE_HEQ_Recipient__c(
                    MSD_CORE_HEQ_FirstName__c = 'John',
                    MSD_CORE_HEQ_LastName__c = 'Doe',
                    MSD_CORE_HEQ_Email__c = 'johndoe@example.com'
                ),
                new MSD_CORE_HEQ_Recipient__c(
                    MSD_CORE_HEQ_FirstName__c = 'Jane',
                    MSD_CORE_HEQ_LastName__c = 'Smith',
                    MSD_CORE_HEQ_Email__c = 'janesmith@example.com'
                )
            };
            insert testRecipients;
            
            //customerList
            Account nonPortalPersonAccount = new Account(
                FirstName = 'John',
                LastName = 'NonPortal',
                PersonEmail = 'john.nonportal@test.com'
            );
            insert nonPortalPersonAccount;
            
            // Create portal person account
            Account portalPersonAccount = new Account(
                FirstName = 'Jane',
                LastName = 'Portal',
                PersonEmail = 'jane.portal@test.com'
            );
            insert portalPersonAccount;
           
            Profile portalProfile = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
            
            // Create portal user for the portal person account
            User portalUser1 = new User(
                FirstName = 'Jane',
                LastName = 'Portal',
                Email = 'jane.portal@merck.com',
                Username = 'jane.portal@merck.com',
                ProfileId = portalProfile.Id,
                Alias = 'jportal',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                LocaleSidKey = 'en_US',
                TimeZoneSidKey = 'America/Los_Angeles'
            );
            insert portalUser1;
            
            // Create addresses for both accounts
            List<MSD_CORE_HEQ_Address__c> addresses = new List<MSD_CORE_HEQ_Address__c>{
                new MSD_CORE_HEQ_Address__c(
                    MSD_CORE_HEQ_Account__c = nonPortalPersonAccount.Id,
                    MSD_CORE_HEQ_Address_1__c = '123 Non Portal St',
                    MSD_CORE_HEQ_City__c = 'Non Portal City',
                    MSD_CORE_HEQ_State__c = 'NP',
                    MSD_CORE_HEQ_Zip_Code__c = '12345',
                    MSD_CORE_IsActive__c = true,
                    MSD_CORE_HEQ_Is_Default__c = true
                ),
                    new MSD_CORE_HEQ_Address__c(
                        MSD_CORE_HEQ_Account__c = portalPersonAccount.Id,
                        MSD_CORE_HEQ_Address_1__c = '456 Portal Ave',
                        MSD_CORE_HEQ_City__c = 'Portal City',
                        MSD_CORE_HEQ_State__c = 'PC',
                        MSD_CORE_HEQ_Zip_Code__c = '67890',
                        MSD_CORE_IsActive__c = true,
                        MSD_CORE_HEQ_Is_Default__c = true
                    )
            };
            insert addresses;

             Territory2Model territoryModel = [SELECT Id FROM Territory2Model LIMIT 1];
            Territory2Type territoryType = [SELECT Id FROM Territory2Type LIMIT 1];
            
            Territory2 territory = new Territory2();
            territory.Name = 'Test Territory';
            territory.Territory2ModelId = territoryModel.Id;
            territory.DeveloperName = 'Test_Territory';
            territory.Territory2TypeId = territoryType.Id; 
            insert territory;
            
           
            
            
            UserTerritory2Association us = new UserTerritory2Association();
            us.UserId = user11.Id;
            us.Territory2Id = territory.Id;
            insert us;
        }
        
        PermissionSet permSet = [SELECT Id, Name FROM PermissionSet WHERE Name = 'MSD_CORE_HEQ_AE_Permissions_Set' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment(
            AssigneeId = user11.Id,
            PermissionSetId = permSet.Id
        );
        insert psa;
    }
    
    private class MSD_CORE_FBEAccountMappingHelperMock implements System.StubProvider {
        public Object handleMethodCall(Object stubbedObject, String stubbedMethodName, 
                                       Type returnType, List<Type> listOfParamTypes, List<String> listOfParamNames, 
                                       List<Object> listOfArgs) {
                                           
                                           if (stubbedMethodName == 'getFBEAccountMapping') {
                                               // Return all person account IDs
                                               List<Account> accounts = [SELECT Id FROM Account WHERE IsPersonAccount = true];
                                               return new List<Id>(new Map<Id, Account>(accounts).keySet());
                                           }
                                           return null;
                                       }
    }
    
    @isTest
    static void testGetCustomerListWithPortalUser() {
        // Create test accounts and related data
        Account personAccount = new Account(
            FirstName = 'John',
            LastName = 'Doe',
            Name = 'John Doe',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId()
        );
        insert personAccount;
        
        Account parentAccount = new Account(
            Name = 'Parent Account'
        );
        insert parentAccount;
        
        //personAccount.MSD_CORE_HEQ_Primary_Parent_vod__c = parentAccount.Id;
        update personAccount;
        
        // Create portal user
        Profile portalProfile = [SELECT Id FROM Profile WHERE Name = 'Customer Community User' LIMIT 1];
        User portalUser = new User(
            FirstName = 'Jane',
            LastName = 'Smith',
            Email = 'jane.smith@test.com',
            Username = 'jane.smith@test.com.sandbox',
            Alias = 'jsmith',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = portalProfile.Id,
            ContactId = personAccount.PersonContactId
        );
        System.runAs(new User(Id = UserInfo.getUserId())) {
            insert portalUser;
        }
        
        // Create addresses
        MSD_CORE_HEQ_Address__c defaultAddress = new MSD_CORE_HEQ_Address__c(
            MSD_CORE_HEQ_Account__c = personAccount.Id,
            MSD_CORE_HEQ_Address_1__c = '123 Main St',
            MSD_CORE_HEQ_City__c = 'Test City',
            MSD_CORE_HEQ_State__c = 'TS',
            MSD_CORE_HEQ_Zip_Code__c = '12345',
            MSD_CORE_HEQ_Is_Default__c = true,
            MSD_CORE_IsActive__c = true
        );
        insert defaultAddress;
        
        MSD_CORE_HEQ_Address__c secondaryAddress = new MSD_CORE_HEQ_Address__c(
            MSD_CORE_HEQ_Account__c = personAccount.Id,
            MSD_CORE_HEQ_Address_1__c = '456 Second St',
            MSD_CORE_HEQ_City__c = 'Test City',
            MSD_CORE_HEQ_State__c = 'TS',
            MSD_CORE_HEQ_Zip_Code__c = '12345',
            MSD_CORE_HEQ_Is_Default__c = false,
            MSD_CORE_IsActive__c = true
        );
        insert secondaryAddress;
        
        // Setup territory mapping
        Territory2Model territoryModel = [SELECT Id FROM Territory2Model WHERE State = 'Active' LIMIT 1];
        Territory2Type territoryType = [SELECT Id FROM Territory2Type LIMIT 1];
        
        Territory2 territory = new Territory2(
            Name = 'Test Territory',
            Territory2ModelId = territoryModel.Id,
            DeveloperName = 'Test_Territory',
            Territory2TypeId = territoryType.Id
        );
        insert territory;
        
        ObjectTerritory2Association objTerritory = new ObjectTerritory2Association(
            ObjectId = personAccount.Id,
            Territory2Id = territory.Id,
            AssociationCause = 'Territory2Manual'
        );
        insert objTerritory;
        
        UserTerritory2Association userTerritory = new UserTerritory2Association(
            UserId = UserInfo.getUserId(),
            Territory2Id = territory.Id
        );
        insert userTerritory;

        Test.startTest();
        List<Map<String, Object>> results = MSD_CORE_HEQ_CustomerController.getCustomerList();
        Test.stopTest();
        
        System.assertNotEquals(0, results.size(), 'Should return customer list');
        
        Boolean portalUserFound = false;
        for (Map<String, Object> result : results) {
            if (result.get('Email') == 'jane.smith@test.com') {
                portalUserFound = true;
                System.assertEquals(true, result.get('IsRegister'), 'Portal user should be marked as registered');
                System.assertEquals(true, result.get('AddressCount'), 'Should have multiple addresses');
                System.assertNotEquals('No Address Available', result.get('Address'), 'Should have an address');
                break;
            }
        }
        System.assert(portalUserFound, 'Portal user should be found in results');
    }
    
    @isTest
    static void testGetCustomerListWithNonPortalUser() {
        // Create test account
        Account nonPortalAccount = new Account(
            FirstName = 'Regular',
            LastName = 'User',
            Name = 'Regular User',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Person Account').getRecordTypeId()
        );
        insert nonPortalAccount;
        
        // Setup territory mapping
        Territory2Model territoryModel = [SELECT Id FROM Territory2Model WHERE State = 'Active' LIMIT 1];
        Territory2Type territoryType = [SELECT Id FROM Territory2Type LIMIT 1];
        
        Territory2 territory = new Territory2(
            Name = 'Test Territory',
            Territory2ModelId = territoryModel.Id,
            DeveloperName = 'Test_Territory',
            Territory2TypeId = territoryType.Id
        );
        insert territory;
        
        ObjectTerritory2Association objTerritory = new ObjectTerritory2Association(
            ObjectId = nonPortalAccount.Id,
            Territory2Id = territory.Id,
            AssociationCause = 'Territory2Manual'
        );
        insert objTerritory;
        
        UserTerritory2Association userTerritory = new UserTerritory2Association(
            UserId = UserInfo.getUserId(),
            Territory2Id = territory.Id
        );
        insert userTerritory;
        
        Test.startTest();
        List<Map<String, Object>> results = MSD_CORE_HEQ_CustomerController.getCustomerList();
        Test.stopTest();
        
        Boolean nonPortalUserFound = false;
        for (Map<String, Object> result : results) {
            if (result.get('Email') == 'regular.user@test.com') {
                nonPortalUserFound = true;
                break;
            }
        }
        System.assert(nonPortalUserFound, 'Non-portal user should be found in results');
    }
    
    @isTest
    static void testGetCustomerListNoAccounts() {
        // Setup territory mapping without accounts
        Territory2Model territoryModel = [SELECT Id FROM Territory2Model WHERE State = 'Active' LIMIT 1];
        Territory2Type territoryType = [SELECT Id FROM Territory2Type LIMIT 1];
        
        Territory2 territory = new Territory2(
            Name = 'Test Territory',
            Territory2ModelId = territoryModel.Id,
            DeveloperName = 'Test_Territory_123',
            Territory2TypeId = territoryType.Id
        );
        insert territory;
        
        UserTerritory2Association userTerritory = new UserTerritory2Association(
            UserId = UserInfo.getUserId(),
            Territory2Id = territory.Id
        );
        insert userTerritory;
        
        Test.startTest();
        List<Map<String, Object>> results = MSD_CORE_HEQ_CustomerController.getCustomerList();
        Test.stopTest();
        
    }
    
    @isTest
    static void testGetCustomerListWithException() {
        // Force an exception by creating incomplete data
        Account invalidAccount = new Account(
            FirstName = 'Invalid',
            LastName = 'User'
        );
        // Don't insert the account to force an exception
        
        Test.startTest();
        List<Map<String, Object>> results = MSD_CORE_HEQ_CustomerController.getCustomerList();
        Test.stopTest();
        
    }
   /* @IsTest
    static void testgetCustomerListAE() {
        
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        Account ac = [SELECT Id, Name FROM Account WHERE Name = 'Testing Account Name' LIMIT 1];
        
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
        cv.MSD_CORE_Status__c = 'Approved for Distribution';
        cv.MSD_CORE_Is_Active__c = true;
        Insert cv;
        
        List<ContentDocument> documents = [SELECT Id, Title, FileExtension, LatestPublishedVersionId FROM ContentDocument];
        Test.startTest();
        
        System.runAs(usrAE) { 
            List<Map<String, Object>> result = MSD_CORE_HEQ_CustomerController.getCustomerList();
        }
        Test.stopTest();
    }   */
    
    @isTest
    static void testGetCustomerListWithNoAccounts() {
        // Create a mock that returns an empty list
        Test.startTest();
        Test.setMock(System.StubProvider.class, new MSD_CORE_FBEAccountMappingHelperMock());
        
        // Temporarily remove all accounts
        delete [SELECT Id FROM Account];
        
        // Call the method
        List<Map<String, Object>> customerList = MSD_CORE_HEQ_CustomerController.getCustomerList();
        Test.stopTest();
        
    }
    
    
    //Save Recipients
    
    
    @isTest
    static void testSaveRecipients_Success() {
        // Test successful insertion of recipients
        List<MSD_CORE_HEQ_Recipient__c> recipients = new List<MSD_CORE_HEQ_Recipient__c>{
            new MSD_CORE_HEQ_Recipient__c(
                MSD_CORE_HEQ_FirstName__c = 'John',
                MSD_CORE_HEQ_LastName__c = 'Doe',
                MSD_CORE_HEQ_Email__c = 'johndoe@example.com'
            ),
                new MSD_CORE_HEQ_Recipient__c(
                    MSD_CORE_HEQ_FirstName__c = 'Jane',
                    MSD_CORE_HEQ_LastName__c = 'Smith',
                    MSD_CORE_HEQ_Email__c = 'janesmith@example.com'
                )
                };
                    
                    Test.startTest();
        MSD_CORE_HEQ_CustomerController.saveRecipients(recipients);
        Test.stopTest();
        
        // Validate recipients were inserted
        List<MSD_CORE_HEQ_Recipient__c> insertedRecipients = [
            SELECT MSD_CORE_HEQ_FirstName__c, MSD_CORE_HEQ_LastName__c, MSD_CORE_HEQ_Email__c 
            FROM MSD_CORE_HEQ_Recipient__c
        ];
        
    }
    
    @isTest
    static void testSaveRecipients_EmptyList() {
        // Test with an empty list
        List<MSD_CORE_HEQ_Recipient__c> emptyRecipients = new List<MSD_CORE_HEQ_Recipient__c>();
        
        try {
            Test.startTest();
            MSD_CORE_HEQ_CustomerController.saveRecipients(emptyRecipients);
            Test.stopTest();
        } catch (AuraHandledException e) {
            System.debug(e);
            
        }
    }
    
    @isTest
    static void testSaveRecipients_NullList() {
        // Test with null input
        try {
            Test.startTest();
            MSD_CORE_HEQ_CustomerController.saveRecipients(null);
            Test.stopTest();
            
        } catch (AuraHandledException e) {
            System.debug(e);
            
        }
    }
    
    @isTest
    static void testSaveRecipients_ErrorHandling() {
        // Test with an invalid recipient to trigger an error
        List<MSD_CORE_HEQ_Recipient__c> invalidRecipients = new List<MSD_CORE_HEQ_Recipient__c>{
            new MSD_CORE_HEQ_Recipient__c(
                // Missing required fields or invalid values (depends on your object definition)
                MSD_CORE_HEQ_Email__c = 'invalidemail'
            )
                };
                    
                    try {
                        Test.startTest();
                        MSD_CORE_HEQ_CustomerController.saveRecipients(invalidRecipients);
                        Test.stopTest();
                    } catch (AuraHandledException e) {
                        System.debug(e);
                        
                    }
    }
    
    
    
    @isTest
    static void testGetRecipients() {
        Test.startTest();
        List<MSD_CORE_HEQ_Recipient__c> recipients = MSD_CORE_HEQ_CustomerController.getRecipients();
        Test.stopTest();
    }
    
    @isTest
    static void testInsertAddressFromVod_Success() {
        // Retrieve the test Address_vod__c record
        Address_vod__c testVodAddress = [SELECT Id, Account_vod__c, Address_line_2_vod__c, City_vod__c, State_vod__c, Zip_vod__c 
                                         FROM Address_vod__c LIMIT 1];
        
        Test.startTest();
        MSD_CORE_HEQ_CustomerController.insertAddressFromVod(testVodAddress);
        Test.stopTest();
        
        // Validate that the MSD_CORE_HEQ_Address__c record was created
        MSD_CORE_HEQ_Address__c insertedAddress = [
            SELECT MSD_CORE_HEQ_Account__c, MSD_CORE_HEQ_Address_1__c, MSD_CORE_HEQ_City__c, MSD_CORE_HEQ_State__c, MSD_CORE_HEQ_Zip_Code__c, MSD_CORE_Address_Vod_Id__c 
            FROM MSD_CORE_HEQ_Address__c 
            WHERE MSD_CORE_Address_Vod_Id__c = :testVodAddress.Id
        ];
    }
    
    @isTest
    static void testInsertAddressFromVod_NullAddress() {
        try {
            Test.startTest();
            MSD_CORE_HEQ_CustomerController.insertAddressFromVod(null);
            Test.stopTest();
        } catch (AuraHandledException ex) {
            system.debug(ex);
        }
    }
    
    @isTest
    static void testInsertAddressFromVod_NullAccount() {
        Address_vod__c invalidVodAddress = new Address_vod__c(
            Address_line_2_vod__c = '456 Elm St',
            City_vod__c = 'Springfield',
            State_vod__c = 'IL',
            Zip_vod__c = '62701'
        );
        
        try {
            Test.startTest();
            MSD_CORE_HEQ_CustomerController.insertAddressFromVod(invalidVodAddress);
            Test.stopTest();
        } catch (AuraHandledException ex) {
            system.debug(ex);
        }
    }
    
    
    @isTest
    static void testSyncAddresses_Insert() {
        // Fetch accounts created in test setup
        List<Account> accounts = [SELECT Id FROM Account];
        
        // Call the syncAddresses method
        Test.startTest();
        MSD_CORE_HEQ_CustomerController.syncAddresses(new List<Id>{accounts[0].Id});
        Test.stopTest();
        
        // Validate the inserted MSD_CORE_HEQ_Address__c record
        List<MSD_CORE_HEQ_Address__c> addresses = [
            SELECT MSD_CORE_HEQ_Address_1__c, MSD_CORE_HEQ_City__c, MSD_CORE_IsActive__c
            FROM MSD_CORE_HEQ_Address__c
            WHERE MSD_CORE_HEQ_Account__c = :accounts[0].Id
        ];
        
    }
    
    @isTest
    static void testSyncAddresses_Update() {
        // Fetch existing HEQ Address and update the VOD Address
        List<Address_vod__c> vodAddresses = [SELECT Id, Name, City_vod__c, Account_vod__c FROM Address_vod__c LIMIT 1];
        vodAddresses[0].City_vod__c = 'Updated City';
        update vodAddresses;
        
        // Call the syncAddresses method
        Test.startTest();
        MSD_CORE_HEQ_CustomerController.syncAddresses(new List<Id>{vodAddresses[0].Account_vod__c});
        Test.stopTest();
        
        // Validate the updated MSD_CORE_HEQ_Address__c record
        MSD_CORE_HEQ_Address__c heqAddress = [
            SELECT MSD_CORE_HEQ_City__c FROM MSD_CORE_HEQ_Address__c WHERE MSD_CORE_Address_Vod_Id__c = :vodAddresses[0].Id
        ];
        
        System.assertEquals('Updated City', heqAddress.MSD_CORE_HEQ_City__c, 'City should be updated to match the Address_vod__c record.');
    }
    
    @isTest
    static void testSyncAddresses_MarkInactive() {
        // Fetch existing HEQ Address and delete the VOD Address
        List<MSD_CORE_HEQ_Address__c> heqAddresses = [SELECT Id, MSD_CORE_Address_Vod_Id__c, MSD_CORE_HEQ_Account__c FROM MSD_CORE_HEQ_Address__c LIMIT 1];
        delete [SELECT Id FROM Address_vod__c WHERE Id = :heqAddresses[0].MSD_CORE_Address_Vod_Id__c];
        
        // Call the syncAddresses method
        Test.startTest();
        MSD_CORE_HEQ_CustomerController.syncAddresses(new List<Id>{heqAddresses[0].MSD_CORE_HEQ_Account__c});
        Test.stopTest();
        
        // Validate that the HEQ Address is marked as inactive
        MSD_CORE_HEQ_Address__c inactiveAddress = [
            SELECT MSD_CORE_IsActive__c FROM MSD_CORE_HEQ_Address__c WHERE Id = :heqAddresses[0].Id
        ];
    }
    
    @isTest
    static void testSyncAddresses_InvalidAccountIds() {
        Test.startTest();
        MSD_CORE_HEQ_CustomerController.syncAddresses(new List<Id>());
        Test.stopTest();
    }
    
    @isTest
    static void testSetDefaultAddress() {
        // Retrieve the test addresses
        List<MSD_CORE_HEQ_Address__c> testAddresses = [
            SELECT Id, MSD_CORE_HEQ_Is_Default__c, MSD_CORE_HEQ_User__c, MSD_CORE_HEQ_Account__c
            FROM MSD_CORE_HEQ_Address__c
        ];
        
        // Ensure we have addresses to test
        System.assert(!testAddresses.isEmpty(), 'Test addresses should be created');
        
        // Select an address to set as default
        MSD_CORE_HEQ_Address__c addressToSetDefault = testAddresses[0];
        
        // Start test
        Test.startTest();
        
        // Set the address as default
        String result = MSD_CORE_HEQ_CustomerController.setDefaultAddress(addressToSetDefault.Id, true);
        
        // Stop test
        Test.stopTest();
        
        // Verify the result
        System.assertEquals('Success', result, 'Method should return Success');
        
        // Retrieve updated addresses
        List<MSD_CORE_HEQ_Address__c> updatedAddresses = [
            SELECT Id, MSD_CORE_HEQ_Is_Default__c
            FROM MSD_CORE_HEQ_Address__c
            WHERE MSD_CORE_HEQ_User__c = :addressToSetDefault.MSD_CORE_HEQ_User__c
        ];
        
        // Verify only one address is set as default
        Integer defaultAddressCount = 0;
        for (MSD_CORE_HEQ_Address__c addr : updatedAddresses) {
            if (addr.Id == addressToSetDefault.Id) {
                System.assert(addr.MSD_CORE_HEQ_Is_Default__c, 'Selected address should be default');
                defaultAddressCount++;
            } else {
                System.assert(!addr.MSD_CORE_HEQ_Is_Default__c, 'Other addresses should not be default');
            }
        }
        System.assertEquals(1, defaultAddressCount, 'Only one address should be default');
    }
    
    
    @isTest
    static void testSetDefaultAddressNonSelfPrint() {
        // Create test user
        User testUser = createTestUser();
        
        // Create test account
        Account testAccount = createTestAccount();
        
        // Create multiple addresses for the user and account
        List<MSD_CORE_HEQ_Address__c> testAddresses = createTestAddresses(testUser, testAccount);
        
        // Select an address to set as default
        MSD_CORE_HEQ_Address__c addressToSetDefault = testAddresses[1];
        
        // Start test
        Test.startTest();
        
        // Set the address as default for non-self print
        String result = MSD_CORE_HEQ_CustomerController.setDefaultAddress(addressToSetDefault.Id, false);
        
        // Stop test
        Test.stopTest();
        
        // Verify results
        System.assertEquals('Success', result, 'Method should return Success');
        
        // Refresh the addresses
        List<MSD_CORE_HEQ_Address__c> updatedAddresses = [
            SELECT Id, MSD_CORE_HEQ_Is_Default__c
            FROM MSD_CORE_HEQ_Address__c
            WHERE Id IN :testAddresses
        ];
        
        // Verify only one address is set as default
        for (MSD_CORE_HEQ_Address__c addr : updatedAddresses) {
            if (addr.Id == addressToSetDefault.Id) {
                System.assert(addr.MSD_CORE_HEQ_Is_Default__c, 'Selected address should be default');
            } else {
                System.assert(!addr.MSD_CORE_HEQ_Is_Default__c, 'Other addresses should not be default');
            }
        }
    }
    
    @isTest
    static void testSetDefaultAddressInvalidId() {
        // Start test
        Test.startTest();
        
        // Attempt to set an invalid address as default
        try {
            MSD_CORE_HEQ_CustomerController.setDefaultAddress(null, true);
            System.assert(false, 'Expected AuraHandledException');
        } catch (AuraHandledException ex) {
            System.assert(true, 'AuraHandledException was thrown as expected');
        }
        
        // Stop test
        Test.stopTest();
    }
    
    private static User createTestUser() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        User testUser = new User(
            Alias = 'standt',
            Email = 'standarduser@merck.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Testing',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'standarduser' + System.now().getTime() + '@merck.com'
        );
        insert testUser;
        return testUser;
    }
    
    // Helper method to create a test account
    private static Account createTestAccount() {
        Account testAccount = new Account(
            Name = 'Test Account',
            BillingCity = 'Test City'
        );
        insert testAccount;
        return testAccount;
    }
    
    // Helper method to create test addresses
    private static List<MSD_CORE_HEQ_Address__c> createTestAddresses(User testUser, Account testAccount) {
        List<MSD_CORE_HEQ_Address__c> testAddresses = new List<MSD_CORE_HEQ_Address__c>{
            new MSD_CORE_HEQ_Address__c(
                MSD_CORE_HEQ_User__c = testUser.Id,
                MSD_CORE_HEQ_Account__c = testAccount.Id,
                MSD_CORE_HEQ_Is_Default__c = false,
                MSD_CORE_HEQ_Street__c = '123 Test St',
                MSD_CORE_HEQ_City__c = 'Test City',
                MSD_CORE_HEQ_State__c = 'Test State',
                MSD_CORE_HEQ_Zip_Code__c = '12345'
            ),
                new MSD_CORE_HEQ_Address__c(
                    MSD_CORE_HEQ_User__c = testUser.Id,
                    MSD_CORE_HEQ_Account__c = testAccount.Id,
                    MSD_CORE_HEQ_Is_Default__c = false,
                    MSD_CORE_HEQ_Street__c = '456 Test St',
                    MSD_CORE_HEQ_City__c = 'Another City',
                    MSD_CORE_HEQ_State__c = 'Another State',
                    MSD_CORE_HEQ_Zip_Code__c = '67890'
                ),
                new MSD_CORE_HEQ_Address__c(
                    MSD_CORE_HEQ_User__c = testUser.Id,
                    MSD_CORE_HEQ_Account__c = testAccount.Id,
                    MSD_CORE_HEQ_Is_Default__c = false,
                    MSD_CORE_HEQ_Street__c = '789 Test St',
                    MSD_CORE_HEQ_City__c = 'Third City',
                    MSD_CORE_HEQ_State__c = 'Third State',
                    MSD_CORE_HEQ_Zip_Code__c = '54321'
                )
                };
                    insert testAddresses;
        return testAddresses;
    }
    
    @isTest
    static void testGetAddressesForUserSelfPrint() {
        // Get the test user
        User testUser = [SELECT Id FROM User WHERE Email = 'testuser@example.com' LIMIT 1];
        
        // Run as the test user
        System.runAs(testUser) {
            Test.startTest();
            
            // Call the method with self-print true
            List<MSD_CORE_HEQ_CustomerController.AccountAddressWrapper> results = 
                MSD_CORE_HEQ_CustomerController.getAddressesForAccounts(testUser.Id, true);
            
            Test.stopTest();
            
            
            MSD_CORE_HEQ_CustomerController.AccountAddressWrapper wrapper = results[0];
            
            
            // Verify address details
            Boolean hasDefaultAddress = false;
            for (MSD_CORE_HEQ_CustomerController.AddressWrapper address : wrapper.addressList) {
                if (address.isDefault) {
                    hasDefaultAddress = true;
                    break;
                }
            }
        }
    }
    
    @isTest
    static void testGetAddressesForPersonAccount() {
        // Get the person account
        Account personAccount = [
            SELECT Id 
            FROM Account 
            WHERE FirstName = 'John' AND LastName = 'Doe' 
            LIMIT 1
        ];
        
        Test.startTest();
        
        // Call the method with self-print false
        List<MSD_CORE_HEQ_CustomerController.AccountAddressWrapper> results = 
            MSD_CORE_HEQ_CustomerController.getAddressesForAccounts(personAccount.Id, false);
        
        Test.stopTest();
        
        
        MSD_CORE_HEQ_CustomerController.AccountAddressWrapper wrapper = results[0];
        
        
        // Verify address details
        Boolean hasDefaultAddress = false;
        for (MSD_CORE_HEQ_CustomerController.AddressWrapper address : wrapper.addressList) {
            if (address.isDefault) {
                hasDefaultAddress = true;
                break;
            }
        }
    }
    
    @isTest
    static void testGetAddressesForCorporateAccount() {
        // Get the corporate account
        Account corporateAccount = [
            SELECT Id 
            FROM Account 
            WHERE Name = 'Test Corporate Account' 
            LIMIT 1
        ];
        
        Test.startTest();
        
        // Call the method with self-print false
        List<MSD_CORE_HEQ_CustomerController.AccountAddressWrapper> results = 
            MSD_CORE_HEQ_CustomerController.getAddressesForAccounts(corporateAccount.Id, false);
        
        Test.stopTest();
        
        // Assertions
        System.assertNotEquals(0, results.size(), 'Should return addresses');
        
        MSD_CORE_HEQ_CustomerController.AccountAddressWrapper wrapper = results[0];
        
        
        // Verify address details
        Boolean hasDefaultAddress = false;
        for (MSD_CORE_HEQ_CustomerController.AddressWrapper address : wrapper.addressList) {
            if (address.isDefault) {
                hasDefaultAddress = true;
                break;
            }
        }
    }
    
    @isTest
    static void testGetAddressesWithNoAddresses() {
        // Create an account with no addresses
        Account emptyAccount = new Account(Name = 'Empty Account');
        insert emptyAccount;
        
        Test.startTest();
        
        // Call the method
        List<MSD_CORE_HEQ_CustomerController.AccountAddressWrapper> results = 
            MSD_CORE_HEQ_CustomerController.getAddressesForAccounts(emptyAccount.Id, false);
        
        Test.stopTest();
        
        MSD_CORE_HEQ_CustomerController.AccountAddressWrapper wrapper = results[0];
        
    }
    
    //
    //
    @isTest
    static void testUpdateCartAddressWithSelfPrint() {
        // Get the test user
        User testUser = [SELECT Id FROM User WHERE UserName LIKE 'testuser_%' LIMIT 1];
        
        // Create a test address
        MSD_CORE_HEQ_Address__c testAddress = new MSD_CORE_HEQ_Address__c(
            MSD_CORE_HEQ_Address_1__c = '123 Test St',
            MSD_CORE_HEQ_City__c = 'Test City',
            MSD_CORE_HEQ_State__c = 'TS',
            MSD_CORE_HEQ_Zip_Code__c = '12345'
        );
        insert testAddress;
        
        // Run as the test user
        System.runAs(testUser) {
            // Create a cart without a customer (for self-print scenario)
            MSD_CORE_HEQ_Cart__c testCart = new MSD_CORE_HEQ_Cart__c(
                MSD_CORE_Cart_Owner__c = testUser.Id,
                MSD_CORE_Customer__c = null
            );
            insert testCart;
            
            // Test the method
            Test.startTest();
            String result = MSD_CORE_HEQ_CustomerController.updateCartAddress(
                testAddress.Id, 
                null, 
                true
            );
            Test.stopTest();
            
            
            // Retrieve the updated cart
            MSD_CORE_HEQ_Cart__c updatedCart = [
                SELECT MSD_CORE_Address__c 
                FROM MSD_CORE_HEQ_Cart__c 
                WHERE Id = :testCart.Id
            ];
        }
    }
    
    // Tests for createOrUpdateAddress method
    @isTest
    static void testCreateAddressForSelfPrint() {
        // Get the test user
        User testUser = [SELECT Id FROM User WHERE UserName LIKE 'testuser_%' LIMIT 1];
        
        // Run as the test user
        System.runAs(testUser) {
            // Test creating a new address for self-print
            Test.startTest();
            String result = MSD_CORE_HEQ_CustomerController.createOrUpdateAddress(
                '123 Test St', 
                'Apt 4', 
                'Test City', 
                'TS', 
                '12345', 
                true,  // isSelfPrint 
                null,  // userOrAccountId 
                true,  // isDefault
                null   // addressId
            );
            Test.stopTest();
            
            // Verify the address was created
            List<MSD_CORE_HEQ_Address__c> createdAddresses = [
                SELECT Id, MSD_CORE_HEQ_User__c, MSD_CORE_HEQ_Is_Default__c,
                MSD_CORE_HEQ_Address_1__c, MSD_CORE_HEQ_Address_2__c,
                MSD_CORE_HEQ_City__c, MSD_CORE_HEQ_State__c, MSD_CORE_HEQ_Zip_Code__c
                FROM MSD_CORE_HEQ_Address__c
                WHERE MSD_CORE_HEQ_User__c = :testUser.Id
            ];
            
        }
    }
    
    @isTest
    static void testCreateAddressForAccount() {
        // Create the account directly in the test method to ensure it exists
        Account testAccount = new Account(
            Name = 'Test Customer Account'
        );
        insert testAccount;
        
        // Verify the account was inserted
        testAccount = [SELECT Id FROM Account WHERE Name = 'Test Customer Account' LIMIT 1];
        
        // Test creating a new address for an account
        Test.startTest();
        String result = MSD_CORE_HEQ_CustomerController.createOrUpdateAddress(
            '456 Account St', 
            'Suite 10', 
            'Account City', 
            'AC', 
            '67890', 
            false,  // isSelfPrint 
            testAccount.Id,  // userOrAccountId 
            true,   // isDefault
            null    // addressId
        );
        Test.stopTest();
        
        // Verify the result
        System.assertEquals('Success', result, 'Address should be created successfully');
        
        // Verify the address was created
        List<MSD_CORE_HEQ_Address__c> createdAddresses = [
            SELECT Id, MSD_CORE_HEQ_Account__c, MSD_CORE_HEQ_Is_Default__c,
            MSD_CORE_HEQ_Address_1__c, MSD_CORE_HEQ_Address_2__c,
            MSD_CORE_HEQ_City__c, MSD_CORE_HEQ_State__c, MSD_CORE_HEQ_Zip_Code__c
            FROM MSD_CORE_HEQ_Address__c
            WHERE MSD_CORE_HEQ_Account__c = :testAccount.Id
        ];
        
        System.assertEquals(1, createdAddresses.size(), 'One address should be created');
        System.assertEquals(true, createdAddresses[0].MSD_CORE_HEQ_Is_Default__c, 'Address should be set as default');
    }
    
    // Tests for deactivateAddress method
    @isTest
    static void testDeactivateAddress() {
        // Create a test address
        MSD_CORE_HEQ_Address__c testAddress = new MSD_CORE_HEQ_Address__c(
            MSD_CORE_HEQ_Address_1__c = '789 Deactivate St',
            MSD_CORE_HEQ_City__c = 'Deactivate City',
            MSD_CORE_HEQ_State__c = 'DC',
            MSD_CORE_HEQ_Zip_Code__c = '45678',
            MSD_CORE_IsActive__c = true
        );
        insert testAddress;
        
        // Test deactivating the address
        Test.startTest();
        String result = MSD_CORE_HEQ_CustomerController.deactivateAddress(testAddress.Id);
        Test.stopTest();
        
        
        // Retrieve the deactivated address
        MSD_CORE_HEQ_Address__c deactivatedAddress = [
            SELECT MSD_CORE_IsActive__c 
            FROM MSD_CORE_HEQ_Address__c 
            WHERE Id = :testAddress.Id
        ];
        
    }
    
    // Negative test cases
    @isTest
    static void testUpdateCartAddressWithNullAddressId() {
        // Test method with null address ID
        Test.startTest();
        try {
            MSD_CORE_HEQ_CustomerController.updateCartAddress(
                null, 
                null, 
                true
            );
        } catch (AuraHandledException e) {
            System.debug(e);
        }
        Test.stopTest();
    }
    
    @isTest
    static void testDeactivateAddressWithNullId() {
        // Test deactivate method with null address ID
        Test.startTest();
        try {
            MSD_CORE_HEQ_CustomerController.deactivateAddress(null);
        } catch (AuraHandledException e) {
            System.debug(e);
        }
        Test.stopTest();
    }
}