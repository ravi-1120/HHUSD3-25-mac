@isTest
private class MSD_CORE_HEQ_PrintOrderDataHandlerTest {
    
    @testSetup
    static void setupTestData() {
        
        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;
        Veeva_Settings_vod__c vsc = new Veeva_Settings_vod__c();
        insert vsc; 
        
        // Create test customer
        Account testCustomer = new Account(
            FirstName = 'Test',
            LastName = 'Customer'
        );
        insert testCustomer;
        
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
        
        // Create test address
        MSD_CORE_HEQ_Address__c testAddress = new MSD_CORE_HEQ_Address__c(
            MSD_CORE_HEQ_Address_1__c = '123 Test St',
            MSD_CORE_HEQ_Address_2__c = 'Apt 4',
            MSD_CORE_HEQ_Address_3__c = '',
            MSD_CORE_HEQ_City__c = 'Test City',
            MSD_CORE_HEQ_State__c = 'TS',
            MSD_CORE_HEQ_Zip_Code__c = '12345',
            MSD_CORE_HEQ_Country__c = 'US'
        );
        insert testAddress;
        
        // Create test order
        MSD_CORE_HEQ_Order__c testOrder = new MSD_CORE_HEQ_Order__c(
            MSD_CORE_Cust_Order_Number__c = 'CO-12345',
            MSD_CORE_Customer__c = testUser.Id,
            MSD_CORE_HEQ_Address__c = testAddress.Id
        );
        insert testOrder;
        
        // Create test inventory mapping
        MSD_CORE_HEQ_Inventory_Item_Mapping__c itemMapping = new MSD_CORE_HEQ_Inventory_Item_Mapping__c(
            MSD_CORE_Item_Code__c = 'TESTITEM',
            MSD_CORE_Item_Id__c = '123',
            MSD_CORE_Unique_Id__c = 'US-09867'
        );
        insert itemMapping;
        
        // Create test order item
        MSD_CORE_HEQ_Order_Items__c orderItem = new MSD_CORE_HEQ_Order_Items__c(
            MSD_CORE_HEQ_Order__c = testOrder.Id,
            MSD_CORE_HEQ_ItemCode__c = 'TESTITEM',
            MSD_CORE_Item_Quantity__c = 2,
            MSD_CORE_Print_File_Name__c = 'TestFile',
            MSD_CORE_Resource_Id__c = createTestContentVersion()
        );
        insert orderItem;
    }
    
    // Helper method to create a test content version
    static Id createTestContentVersion() {
        ContentVersion cv = new ContentVersion(
            Title = 'Test File',
            PathOnClient = 'TestFile.pdf',
            VersionData = Blob.valueOf('Test Content'),
            IsMajorVersion = true
        );
        insert cv;
        
        // Create content distribution
        ContentDistribution cd = new ContentDistribution(
            Name = 'Test Distribution',
            ContentVersionId = cv.Id,
            PreferencesAllowViewInBrowser = true
        );
        insert cd;
        
        return cv.Id;
    }
    
    @isTest
    static void testCreatePlaceOrderRequest() {
        MSD_CORE_HEQ_Order__c testOrder = [
            SELECT Id, 
            Name, 
            MSD_CORE_Customer__r.FirstName, 
            MSD_CORE_Customer__r.LastName, 
            MSD_CORE_Customer__r.Email,
            MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_1__c, 
            MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_2__c,
            MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_3__c,
            MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_City__c,
            MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_State__c,
            MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Zip_Code__c,
            (SELECT Id, MSD_CORE_HEQ_ItemCode__c, MSD_CORE_Print_File_Name__c, MSD_CORE_Item_Quantity__c, MSD_CORE_Resource_Id__c FROM HEQ_Order_Items__r)
            FROM MSD_CORE_HEQ_Order__c 
            LIMIT 1
        ];
        
        Test.startTest();
        MSD_CORE_HEQ_PrintOrderDataHandler.PrintOrderRequest printRequest = 
            new MSD_CORE_HEQ_PrintOrderDataHandler().createPlaceOrderRequest(testOrder);
        Test.stopTest();
        
        //System.assertEquals('00451', printRequest.customerOrderNumber, 'Customer order number should match');
        //System.assertNotEquals(null, printRequest.orderItems, 'Order items should not be null');
        //System.assertEquals(1, printRequest.orderItems.size(), 'Should have one order item');
    }
    
    @isTest
    static void testCreateRetrieveOrderRequest() {
        MSD_CORE_HEQ_Order__c testOrder = [SELECT Id, MSD_CORE_Cust_Order_Number__c FROM MSD_CORE_HEQ_Order__c LIMIT 1];
        
        Test.startTest();
        MSD_CORE_HEQ_PrintOrderDataHandler.RetrieveOrderRequest retrieveRequest = 
            new MSD_CORE_HEQ_PrintOrderDataHandler().createRetrieveOrderRequest(testOrder);
        Test.stopTest();
        
        System.assertEquals('CO-12345', retrieveRequest.customerOrderNumber, 'Customer order number should match');
    }
    
    @isTest
    static void testGetOrderItems() {
        MSD_CORE_HEQ_Order__c testOrder = [SELECT Id, (SELECT Id, MSD_CORE_HEQ_ItemCode__c, MSD_CORE_Print_File_Name__c, MSD_CORE_Item_Quantity__c, MSD_CORE_Resource_Id__c FROM HEQ_Order_Items__r) FROM MSD_CORE_HEQ_Order__c LIMIT 1];
        
        Test.startTest();
        List<MSD_CORE_HEQ_PrintOrderDataHandler.PrintOrderItemRequest> orderItems = 
            new MSD_CORE_HEQ_PrintOrderDataHandler().getOrderItems(testOrder);
        Test.stopTest();
        
        System.assertEquals(1, orderItems.size(), 'Should return one order item');
        System.assertEquals('TESTITEM', orderItems[0].itemCode, 'Item code should match');
    }
    
    @isTest
    static void testGetItemIdFromCode() {
        Test.startTest();
        String itemId = MSD_CORE_HEQ_PrintOrderDataHandler.getItemIdFromCode('TESTITEM');
        Test.stopTest();
        
        System.assertEquals('123', itemId, 'Item ID should match mapping');
    }
    
   
    
    @isTest
    static void testCreateInventoryListRequest() {
        MSD_CORE_HEQ_PrintOrderDataHandler.Attribute testAttribute = new MSD_CORE_HEQ_PrintOrderDataHandler.Attribute();
        testAttribute.attribute1 = 'Test1';
        testAttribute.attribute2 = 'Test2';
        
        Test.startTest();
        MSD_CORE_HEQ_PrintOrderDataHandler.InventoryListRequest invRequest = 
            new MSD_CORE_HEQ_PrintOrderDataHandler().createInventoryListRequest('TestToken', 'TestAlias', testAttribute, '1');
        Test.stopTest();
        
        System.assertEquals('TestToken', invRequest.token, 'Token should match');
        System.assertEquals('Test1', invRequest.attribute1, 'Attribute 1 should match');
        System.assertEquals('Test2', invRequest.attribute2, 'Attribute 2 should match');
    }
    
   
    
    @isTest
    static void testGetFileAsBlobForPrint() {
        Id resourceId = createTestContentVersion();
        
        Test.startTest();
        Blob fileBlob = MSD_CORE_HEQ_PrintOrderDataHandler.getFileAsBlobForPrint(resourceId);
        Test.stopTest();
        
        System.assertNotEquals(null, fileBlob, 'File blob should be retrieved');
    }
}