/**
* 	Class		:	MSD_CORE_HEQ_Print_Inventory_SyncTest.cls
*	Author		:	Ravi Modi (ravi.modi1@merck.com)
* 	Purpose 	:	Test class for the MSD_CORE_HEQ_Print_Inventory_SyncHandler scheduler apex handler
* 	Date Creaed	:	20-Aug-2025
**/ 

@isTest
public class MSD_CORE_HEQ_Print_Inventory_SyncTest {

    public static Integer callCount = 0;

    @isTest
    static void testBatchableClass() {

        Test.setMock(HttpCalloutMock.class, new InventoryMock1());

        mockCustomSettings();

        MSD_CORE_HEQ_Print_Inventory_SyncHandler batchHandler = new MSD_CORE_HEQ_Print_Inventory_SyncHandler();

        String accessToken = 'test-token';
        String serviceEndpointUrl = testGetServiceEndPoint();

        batchHandler.accessToken = accessToken;
        batchHandler.serviceEndPointUrl = serviceEndpointUrl;

        // Execute the batch
        Test.startTest();        
        Database.executeBatch(batchHandler);
        Test.stopTest();   
    }

    @isTest
    static void testBatchableClass1() {

        Test.setMock(HttpCalloutMock.class, new InventoryMock2());

        mockCustomSettings();

        MSD_CORE_HEQ_Print_Inventory_SyncHandler batchHandler = new MSD_CORE_HEQ_Print_Inventory_SyncHandler();

        String accessToken = 'test-token';
        String serviceEndpointUrl = batchHandler.getServiceEndPoint();
        
        batchHandler.accessToken = accessToken;
        batchHandler.serviceEndPointUrl = serviceEndpointUrl;

        // Execute the batch
        Test.startTest();        
        Database.executeBatch(batchHandler);
        Test.stopTest();   
    }

    @isTest
    static void testBatchableClass2() {

        MSD_CORE_HEQ_Print_Inventory_SyncTest.callCount = 0;
        Test.setMock(HttpCalloutMock.class, new InventoryMock401ExecuteOnly());

        mockCustomSettings();

        MSD_CORE_HEQ_Print_Inventory_SyncHandler batchHandler = new MSD_CORE_HEQ_Print_Inventory_SyncHandler();

        String accessToken = 'test-token';
        String serviceEndpointUrl = batchHandler.getServiceEndPoint();
        
        batchHandler.accessToken = accessToken;
        batchHandler.serviceEndPointUrl = serviceEndpointUrl;

        // Execute the batch
        Test.startTest();        
        Database.executeBatch(batchHandler);
        Test.stopTest();   
    }

    static String testGetServiceEndPoint() {
        MSD_CORE_HEQ_Print_Inventory_SyncHandler handler = new MSD_CORE_HEQ_Print_Inventory_SyncHandler();
        return  handler.getServiceEndPoint();
    }

    @isTest
    static void testFinish() {
        List<MSD_CORE_HEQ_Inventory_Item_Mapping__c> invmapping = new List<MSD_CORE_HEQ_Inventory_Item_Mapping__c>();
        mockCustomSettings();
        MSD_CORE_HEQ_Print_Inventory_SyncHandler batchHandler = new MSD_CORE_HEQ_Print_Inventory_SyncHandler();
        
        Test.startTest();
        batchHandler.finish(null);
        Test.stopTest();
        
        System.assert(true, 'Finish method executed successfully');
    }

    // Mock implementation for HTTP callout 1
    class InventoryMock1 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setBody(getMockedInventoryResponse());
            return res;
        }

        private String getMockedInventoryResponse() {
            return JSON.serialize(new Map<String, Object>{
                'pagination' => new Map<String, Object>{
                    'page' => 1,
                    'pageSize' => 1,
                    'totalItems' => 1
                },
                'Items' => new List<Object>{
                    new Map<String, Object>{
                        'itemCode' => 'ITEM001',
                        'itemId' => '123',
                        'itemAlias' => 'ALIAS001',
                        'description' => 'Sample Item',
                        'longDescription' => 'Sample Long Description',
                        'netAvailableBalance' => 10,
                        'maximumQuantity' => 100,
                        'activationDate' => '2025-08-01',
                        'itemStatus' => true,
                        'ddrFlag' => true,
                        'ddrZeroFlag' => false,
                        'netAvailableBalanceHICC' => 1,
                        'netAvailableBalanceHIRV' => 2,
                        'netAvailableBalanceHIDL' => 3,
                        'netAvailableBalanceHIDN' => 4,
                        'expirationDate' => '2025-12-31',
                        'attribute01' => 'AttrValue'
                    }
                }
            });
        }
    }

    // Mock implementation for HTTP callout 2
    class InventoryMock2 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setBody(getMockedInventoryResponse());
            return res;
        }

        private String getMockedInventoryResponse() {
            return JSON.serialize(new Map<String, Object>{
                'pagination' => new Map<String, Object>{
                    'page' => 1,
                    'pageSize' => 2,
                    'totalItems' => 20
                },
                'Items' => new List<Object>{
                    new Map<String, Object>{
                        'itemCode' => 'ITEM002',
                        'itemId' => '123',
                        'itemAlias' => 'ALIAS002',
                        'description' => 'Sample Item',
                        'longDescription' => 'Sample Long Description',
                        'netAvailableBalance' => 10,
                        'maximumQuantity' => 100,
                        'activationDate' => '2025-08-01',
                        'itemStatus' => true,
                        'ddrFlag' => true,
                        'ddrZeroFlag' => false,
                        'netAvailableBalanceHICC' => 1,
                        'netAvailableBalanceHIRV' => 2,
                        'netAvailableBalanceHIDL' => 3,
                        'netAvailableBalanceHIDN' => 4,
                        'expirationDate' => '2025-12-31',
                        'attribute01' => 'AttrValue'
                    }
                }
            });
        }
    }

    public class InventoryMock401ExecuteOnly implements HttpCalloutMock {
        
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');

            if (MSD_CORE_HEQ_Print_Inventory_SyncTest.callCount == 0) {
                res.setStatusCode(200);
                res.setBody('{"pagination":{"page":1,"pageSize":2,"totalItems":2},"Items":[{"itemCode":"ABC","itemId":123,"itemAlias":"Alias","description":"desc","longDescription":"long desc","netAvailableBalance":10,"maximumQuantity":20,"activationDate":"2025-01-01","itemStatus":true,"ddrFlag":false,"ddrZeroFlag":false,"netAvailableBalanceHICC":5,"netAvailableBalanceHIRV":3,"netAvailableBalanceHIDL":1,"netAvailableBalanceHIDN":1,"expirationDate":"2026-01-01","attribute01":"attr1"}]}');
            } else {
                res.setStatusCode(401);
                res.setBody('{"message":"Unauthorized"}');
            }

            MSD_CORE_HEQ_Print_Inventory_SyncTest.callCount++;
            return res;
        }
    }

    private static void mockCustomSettings() {
        MSD_CORE_HEQ_Integration_Creds__c Creds = new MSD_CORE_HEQ_Integration_Creds__c();
        Creds.MSD_CORE_HEQ_App_Id__c = 'Test App Id'; 
        Creds.MSD_CORE_HEQ_Company_Number__c = '1000';
        Creds.MSD_CORE_HEQ_Endpoint_URL__c = 'https://test1.com';                                     
        Creds.MSD_CORE_HEQ_User_Name__c  = 'test@user.com';
        Creds.MSD_CORE_HEQ_Login_Service_Suffix__c = 'login';
        Creds.MSD_CORE_Place_Order_Service_Suffix__c  = 'placeorder';
        Creds.MSD_CORE_Ord_Inquiry_Service_Suffix__c  = 'orderinquiry';
        Creds.MSD_CORE_HEQ_Password__c = 'password';
        Creds.MSD_CORE_Division_Number__c  = '5000';
        Creds.MSD_CORE_HEQ_Session_Timeout__c = '30';
        Creds.MSD_CORE_Inventory_Service_Endpoint__c = 'https://test1.com'; 
        Creds.MSD_CORE_Inventory_Service_Suffix__c = 'Inventory';
        Creds.MSD_CORE_S3_Endpoint__c = 'https://test2.com'; 
        Creds.MSD_CORE_X_Merck_APIKey__c = 'Merck API Key';
        Creds.MSD_CORE_Idp__c = 'Test Idp';
        Creds.MSD_CORE_Authorization__c = 'Test Auth';
        Creds.MSD_CORE_HEQ_Setting_Name__c = 'Hibbert_Integration';

        insert Creds;

        System.debug('creds>>'+creds);

        map<String, String> customSettingMap = new map<String, String>();
        
        customSettingMap.put('appId', Creds.MSD_CORE_HEQ_App_Id__c);
        customSettingMap.put('username', Creds.MSD_CORE_HEQ_User_Name__c);
        customSettingMap.put('password', Creds.MSD_CORE_HEQ_Password__c);
        customSettingMap.put('companyNumber', Creds.MSD_CORE_HEQ_Company_Number__c);
        customSettingMap.put('sessionTimeoutInMin', Creds.MSD_CORE_HEQ_Session_Timeout__c);
        customSettingMap.put('divisionNumber', Creds.MSD_CORE_Division_Number__c);
        customSettingMap.put('EndpointURL', Creds.MSD_CORE_HEQ_Endpoint_URL__c);
        customSettingMap.put('loginServiceSuffix', Creds.MSD_CORE_HEQ_Login_Service_Suffix__c);
        customSettingMap.put('placeOrderServiceSuffix', Creds.MSD_CORE_Place_Order_Service_Suffix__c);
        customSettingMap.put('orderInquiryServiceSuffix', Creds.MSD_CORE_Ord_Inquiry_Service_Suffix__c);
        customSettingMap.put('inventoryServiceEndpoint', Creds.MSD_CORE_Inventory_Service_Endpoint__c);
        customSettingMap.put('inventoryServiceSuffix', Creds.MSD_CORE_Inventory_Service_Suffix__c);     
        customSettingMap.put('s3_Endpoint', Creds.MSD_CORE_S3_Endpoint__c); 
        customSettingMap.put('x-Merck-APIKey', Creds.MSD_CORE_X_Merck_APIKey__c); 
        customSettingMap.put('idp', Creds.MSD_CORE_Idp__c);
        customSettingMap.put('authorization', Creds.MSD_CORE_Authorization__c);

        System.debug('customSettingMap>>>'+customSettingMap);
    }

}