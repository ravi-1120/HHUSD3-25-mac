@isTest
public class MSD_CORE_HEQ_CartControllerTest {
    
    @testSetup
    static void setup() {
        User adminuser = new User(LastName = 'Userton',
                                  FirstName='User',
                                  Alias = 'usus',
                                  Email = 'user.test@merck.com',
                                  Username = Math.random() + '@' + Math.random(),
                                  ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1].Id,
                                  UserRoleId = [SELECT Id FROM UserRole WHERE Name = 'System Administrator' LIMIT 1].Id,
                                  TimeZoneSidKey = 'GMT',
                                  LanguageLocaleKey = 'en_US',
                                  EmailEncodingKey = 'UTF-8',
                                  LocaleSidKey = 'en_US',
                                  ISActive = true
                                 );
        insert adminuser;
        
        User user1 = new User(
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
        insert user1;
        
        String conId = '';
        String accId = '';
        System.runAs(adminuser) {
            Veeva_Settings_vod__c vsc = new Veeva_Settings_vod__c();
            insert vsc;
            Account acc1 = new Account(Name = 'Testing Account Name');
            insert acc1;
            Account acc = new Account(Name = 'Test Account');
            insert acc;
            accId = acc1.Id;
            Contact con = new Contact(FirstName = 'Test', LastName = 'LastName', AccountId = acc.Id, Email = 'Test1234@merck.com');
            insert con;
            conId = con.Id;
            
            
            Territory2Model territoryModel = [SELECT Id FROM Territory2Model LIMIT 1];
            Territory2Type territoryType = [SELECT Id FROM Territory2Type LIMIT 1];
            
            Territory2 territory = new Territory2();
            territory.Name = 'Test Territory';
            territory.Territory2ModelId = territoryModel.Id;
            territory.DeveloperName = 'Test_Territory';
            territory.Territory2TypeId = territoryType.Id; 
            insert territory;
            
            ObjectTerritory2Association obj = new ObjectTerritory2Association();
            obj.ObjectId = accId;
            obj.Territory2Id = territory.Id;
            obj.AssociationCause = 'Territory2Manual';
            insert obj;
            
            
            UserTerritory2Association us = new UserTerritory2Association();
            us.UserId = user1.Id;
            us.Territory2Id = territory.Id;
            insert us;
        }
        User userr = new User(
            FirstName='Test',
            LastName = 'User1234',
            Alias = 'ndebe',
            Email = 'test1234@merck.com',
            Username = 'test'+String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','')+'@merck.com',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'HEQ Customer'].Id,
            TimeZoneSidKey = 'GMT',
            LanguageLocaleKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LocaleSidKey = 'en_US',
            ContactId = conId
        );
        insert userr;
        
        
        PermissionSet permSet = [SELECT Id, Name FROM PermissionSet WHERE Name = 'MSD_CORE_HEQ_AE_Permissions_Set' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment(
            AssigneeId = user1.Id,
            PermissionSetId = permSet.Id
        );
        insert psa;
    }
    
    @isTest
    static void testGetCustomSettings() {
        // Step 1: Create Test Data
        // Create a custom setting record for Hibbert_Integration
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
        
        // Step 2: Call the method
        Test.startTest();
        map<String, String> customSettingMap = MSD_CORE_HEQ_Utility.getCustomSettings('Hibbert_Integration');
        Test.stopTest();
        
        // Step 3: Validate results
        // Assert that the map contains the expected keys and values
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
    static void testdata(){
        // Create mock ContentVersion records (as resourceIds)
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;
        
        ContentVersion contentVersion1 = new ContentVersion(
            Title = 'Resource 1',
            PathOnClient = 'testDoc1.pdf',
            VersionData = Blob.valueOf('Sample Content Data 1'),
            IsMajorVersion = true
        );
        ContentVersion contentVersion2 = new ContentVersion(
            Title = 'Resource 2',
            PathOnClient = 'testDoc2.pdf',
            VersionData = Blob.valueOf('Sample Content Data 2'),
            IsMajorVersion = true
        );
        insert new List<ContentVersion>{ contentVersion1, contentVersion2 };
    }
    
    @isTest
    static void testAddOrUpdateCartRecords() {
        // Query the setup data
        testdata();
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        User usrC = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'HEQ Customer' AND IsActive = true AND Alias = 'ndebe' LIMIT 1];
        List<ContentVersion> contentVersions = [SELECT Id FROM ContentVersion LIMIT 2];

        // Prepare test data for the method
        List<Id> customerIds = new List<Id>{ usrC.Id };
        List<Id> resourceIds = new List<Id>{ contentVersions[0].Id, contentVersions[1].Id };
        Boolean selfPrint = true;
        Boolean addmore = false;
        Integer quantity = 10;

        // Call the method under test
        Test.startTest();
        System.runAs(usrAE) {
        	String result = MSD_CORE_HEQ_CartController.addOrUpdateCartRecords(customerIds, resourceIds, selfPrint, addmore, quantity);
            System.assertEquals(result, 'Success');
            
            List<MSD_CORE_HEQ_Cart__c> carts = [SELECT Id, MSD_CORE_Cart_Owner__c, MSD_CORE_Customer__c, MSD_CORE_Quantity__c FROM MSD_CORE_HEQ_Cart__c where MSD_CORE_Cart_Owner__c =: UserInfo.getUserId()];
            System.assert(carts.size() > 0, 'Cart records found');
            System.assertEquals(quantity, carts[0].MSD_CORE_Quantity__c, 'Cart quantity should match the input quantity');
        }
        Test.stopTest();
    }
    
    @isTest
    static void testAddOrUpdateSelfPrintRecords() {
        // Query the setup data
        testdata();
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        User usrC = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'HEQ Customer' AND IsActive = true AND Alias = 'ndebe' LIMIT 1];
        List<ContentVersion> contentVersions = [SELECT Id FROM ContentVersion LIMIT 2];

        // Prepare test data for the method
        List<Id> customerIds = new List<Id>{ usrC.Id };
        List<Id> resourceIds = new List<Id>{ contentVersions[0].Id, contentVersions[1].Id };
        Boolean selfPrint = false;
        Boolean addmore = false;
        Integer quantity = 10;

        // Call the method under test
        Test.startTest();
        System.runAs(usrAE) {
        	String result = MSD_CORE_HEQ_CartController.addOrUpdateCartRecords(customerIds, resourceIds, selfPrint, addmore, quantity);
            System.assertEquals(result, 'Success');
            
            List<MSD_CORE_HEQ_Cart__c> carts = [SELECT Id, MSD_CORE_Cart_Owner__c, MSD_CORE_Customer__c, MSD_CORE_Quantity__c FROM MSD_CORE_HEQ_Cart__c where MSD_CORE_Cart_Owner__c =: UserInfo.getUserId()];
            System.assert(carts.size() > 0, 'Cart records found');
            System.assertEquals(quantity, carts[0].MSD_CORE_Quantity__c, 'Cart quantity should match the input quantity');
        }
        Test.stopTest();
    }
    
     @isTest
    static void testAddOrUpdateAddmore() {
        // Query the setup data
        testdata();
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        User usrC = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'HEQ Customer' AND IsActive = true AND Alias = 'ndebe' LIMIT 1];
        List<ContentVersion> contentVersions = [SELECT Id FROM ContentVersion LIMIT 2];

        // Prepare test data for the method
        List<Id> customerIds = new List<Id>{};
        List<Id> resourceIds = new List<Id>{ contentVersions[0].Id, contentVersions[1].Id };
        Boolean selfPrint = true;
        Boolean addmore = false;
        Integer quantity = 10;

        // Call the method under test
        Test.startTest();
        System.runAs(usrAE) {
        	String result = MSD_CORE_HEQ_CartController.addOrUpdateCartRecords(customerIds, resourceIds, selfPrint, addmore, quantity);
            System.assertEquals(result, 'Success');
            
            List<MSD_CORE_HEQ_Cart__c> carts = [SELECT Id, MSD_CORE_Cart_Owner__c, MSD_CORE_Customer__c, MSD_CORE_Quantity__c FROM MSD_CORE_HEQ_Cart__c where MSD_CORE_Cart_Owner__c =: UserInfo.getUserId()];
            System.assert(carts.size() > 0, 'Cart records found');
            System.assertEquals(quantity, carts[0].MSD_CORE_Quantity__c, 'Cart quantity should match the input quantity');
        }
        Test.stopTest();
    }
    
    
    @isTest
    static void testGetCartRecords() {
        
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        User usrC = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'HEQ Customer' AND IsActive = true AND Alias = 'ndebe' LIMIT 1];
        
        MSD_CORE_HEQ_Cart__c cartItem = new MSD_CORE_HEQ_Cart__c(
                MSD_CORE_Cart_Owner__c = usrAE.Id
            );
        insert cartItem;
        
        System.runAs(usrAE) {
            try {
                Test.startTest();
                List<MSD_CORE_HEQ_CartController.CartWrapper> cartRecords = MSD_CORE_HEQ_CartController.getCartRecords();
                Test.stopTest();
                System.assert(cartRecords.size() == 0, 'Delete function');
            } catch (AuraHandledException e) {
                System.assertEquals('Script-thrown exception', e.getMessage());
            }
        }
    }
    
    @isTest
    static void testUpdateCartQuantity() {
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        User usrC = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'HEQ Customer' AND IsActive = true AND Alias = 'ndebe' LIMIT 1];
        
        System.runAs(usrAE) {
            MSD_CORE_HEQ_Cart__c cartRecord = new MSD_CORE_HEQ_Cart__c(
                MSD_CORE_Cart_Owner__c = usrAE.Id,
                MSD_CORE_Quantity__c = 5
            );
            insert cartRecord;
            
            Test.startTest();
            MSD_CORE_HEQ_CartController.updateCartQuantity(cartRecord.Id, 10);
            Test.stopTest();
            
            MSD_CORE_HEQ_Cart__c updatedCart = [SELECT MSD_CORE_Quantity__c FROM MSD_CORE_HEQ_Cart__c WHERE Id = :cartRecord.Id];
            System.assertEquals(10, updatedCart.MSD_CORE_Quantity__c, 'Quantity should be updated to 10.');
        }
    } 
    
    @isTest
    static void testUpdateCartQuantity2() {
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        User usrC = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'HEQ Customer' AND IsActive = true AND Alias = 'ndebe' LIMIT 1];
        
        System.runAs(usrAE) {
            try {
                Test.startTest();
                MSD_CORE_HEQ_CartController.updateCartQuantity(null, 10);
                Test.stopTest();
                System.assert(false, 'Expected AuraHandledException for null record ID.');
            } catch (AuraHandledException e) {
                System.assertEquals('Script-thrown exception', e.getMessage());
            }
        }
    }
    
    @isTest
    static void testDeleteCartItem() {
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        User usrC = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'HEQ Customer' AND IsActive = true AND Alias = 'ndebe' LIMIT 1];
        
        System.runAs(usrAE) {
            MSD_CORE_HEQ_Cart__c cartItem = new MSD_CORE_HEQ_Cart__c(
                MSD_CORE_Cart_Owner__c = usrAE.Id
            );
            insert cartItem;
            
            Test.startTest();
            String result = MSD_CORE_HEQ_CartController.deleteCartItem(cartItem.Id);
            Test.stopTest();
            Boolean isDeleted = [SELECT COUNT() FROM MSD_CORE_HEQ_Cart__c WHERE Id = :cartItem.Id] == 0;
            System.assertEquals('Success', result, 'Method should return Success for a valid scenario.');
            System.assert(isDeleted, 'Cart item should be deleted.');
        }
    }
    
    @isTest
    static void testClearCartItems_Success() {
        User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
        User usrC = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'HEQ Customer' AND IsActive = true AND Alias = 'ndebe' LIMIT 1];
        
        System.runAs(usrAE) {
            List<MSD_CORE_HEQ_Cart__c> cartItems = new List<MSD_CORE_HEQ_Cart__c>{
                new MSD_CORE_HEQ_Cart__c(MSD_CORE_Cart_Owner__c = usrAE.Id),
                    new MSD_CORE_HEQ_Cart__c(MSD_CORE_Cart_Owner__c = usrAE.Id)
                    };
                        insert cartItems;
            
            Test.startTest();
            MSD_CORE_HEQ_CartController.clearCartItems();
            Test.stopTest();
            
            Integer remainingItems = [SELECT COUNT() FROM MSD_CORE_HEQ_Cart__c WHERE MSD_CORE_Cart_Owner__c = :usrAE.Id];
            System.assertEquals(0, remainingItems, 'All cart items should be cleared.');
        }
    }
    
    // @isTest
    // static void testSubmitPrintOrder() {
    //     User usrAE = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'MRK - Account Exec' AND IsActive = true AND Alias = 'ndeb2e' LIMIT 1];
    //     User usrC = [SELECT Id, Name, AccountId FROM User WHERE Profile.Name = 'HEQ Customer' AND IsActive = true AND Alias = 'ndebe' LIMIT 1];
    //     testGetCustomSettings();
        
    //     System.runAs(usrAE) {
    //         Test.startTest();
    //         MSD_CORE_HEQ_CartController.submitPrintOrder();
    //         Test.stopTest();
    //     }
    // }
}