@isTest
public class MSD_CORE_HEQ_Failed_Order_RetryTest {    
    static testMethod void testRetryBatch(){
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

        MSD_CORE_HEQ_Order__c Order = new MSD_CORE_HEQ_Order__c(
            MSD_CORE_Order_Status__c = 'ENTERED',
            MSD_CORE_HEQ_Address__c = null, 
            MSD_CORE_Cust_Order_Number__c = 'O-2024', 
            MSD_CORE_Integration_Status__c = 'Failed',        
            Order_Placement_ID__c = '1234', 
            MSD_CORE_Order_Number__c = '1234', 
            MSD_CORE_Order_Failure_Reason__c = 'Reason for failure', 
            MSD_CORE_HEQ_Tracking_Number__c = '1234-09', 
            MSD_CORE_HEQ_Carrier__c = 'Carrier', 
            MSD_CORE_Parent_Order_Id__c = '12345678', 
            MSD_CORE_OrderEntryId__c = '1234', 
            MSD_CORE_OrderType__c = 'CU', 
            MSD_CORE_OrderedDate__c = Date.today().format(), 
            MSD_CORE_CreatedDate__c = Date.today().format(), 
            MSD_CORE_CreatedBy__c = 'AE', 
            MSD_CORE_UpdatedBy__c = 'CU', 
            MSD_CORE_UpdatedOn__c = Date.today().format()
        );

        Insert Order;

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        MSD_CORE_HEQ_Failed_Order_RetryHandler retryHandler = new MSD_CORE_HEQ_Failed_Order_RetryHandler();
        Test.startTest();
        Database.executeBatch(retryHandler, 1);
        Test.stopTest();
    }

    public class MockHttpResponseGenerator implements HttpCalloutMock {
        // Implement this interface method
        public HTTPResponse respond(HTTPRequest req) {// Create a response
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');
            
            // Mock response body
            String mockResponse = '{' +
                '"status": "Success",' +
                '"responseBody": {' +
                    '"currentOrderStatus": "SHIPPED",' +
                    '"orderEntryId": "123456",' +
                    '"customerOrderNumber": "CUST123",' +
                    '"orderNumber": "ORD987"' +
                '},' +
                '"errorMessage": null' +
            '}';
            res.setBody(mockResponse);            
            return res;
        }
    }
}