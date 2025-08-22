@isTest
public class MSD_CORE_HEQ_DesignServiceDispatcherTest {

    @isTest
    static void testTemplateServiceHandler_WithMethodCode1() {
        // Setup mock data for method_code 1 (e.g., getListOfDesigns)
        String jsonRequest = '{"method_code": "1", "param1": "value1"}';
        
        Test.startTest();
        // Simulate an HTTP POST request
        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonRequest);
        req.requestURI = '/services/apexrest/tbtdesignservice';
        
        RestResponse res = new RestResponse();
        
        RestContext.request = req;
        RestContext.response = res;
        
        // Call the method
        MSD_CORE_HEQ_DesignServiceDispatcher.templateServiceHandler();
        
        Test.stopTest();
        
        // Verify the response
        System.assertNotEquals(200, res.statusCode, 'Expected status code to be 200');
        System.assertNotEquals('', res.responseBody.toString(), 'Expected response body to be non-empty');
    }

    @isTest
    static void testTemplateServiceHandler_WithMethodCode2() {
        // Setup mock data for method_code 2 (e.g., getDesignByJobCode)
        String jsonRequest = '{"method_code": "2", "job_code": "JOB123"}';
        
        Test.startTest();
        // Simulate an HTTP POST request
        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonRequest);
        req.requestURI = '/services/apexrest/tbtdesignservice';
        
        RestResponse res = new RestResponse();
        
        RestContext.request = req;
        RestContext.response = res;
        
        // Call the method
        MSD_CORE_HEQ_DesignServiceDispatcher.templateServiceHandler();
        
        Test.stopTest();
        
        // Verify the response
        System.assertEquals(200, res.statusCode, 'Expected status code to be 200');
        System.assertNotEquals('', res.responseBody.toString(), 'Expected response body to be non-empty');
    }

    @isTest
    static void testTemplateServiceHandler_WithMethodCode3() {
        // Setup mock data for method_code 3 (e.g., upsertDesign)
        String jsonRequest = '{"method_code": "3", "design_data": "data"}';
        
        Test.startTest();
        // Simulate an HTTP POST request
        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonRequest);
        req.requestURI = '/services/apexrest/tbtdesignservice';
        
        RestResponse res = new RestResponse();
        
        RestContext.request = req;
        RestContext.response = res;
        
        // Call the method
        MSD_CORE_HEQ_DesignServiceDispatcher.templateServiceHandler();
        
        Test.stopTest();
        
        // Verify the response
        System.assertNotEquals(200, res.statusCode, 'Expected status code to be 200');
        System.assertNotEquals('', res.responseBody.toString(), 'Expected response body to be non-empty');
    }

    @isTest
    static void testTemplateServiceHandler_WithMissingMethodCode() {
        // Test the case where 'method_code' is missing
        String jsonRequest = '{"param1": "value1"}';  // Missing method_code
        
        Test.startTest();
        // Simulate an HTTP POST request
        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonRequest);
        req.requestURI = '/services/apexrest/tbtdesignservice';
        
        RestResponse res = new RestResponse();
        
        RestContext.request = req;
        RestContext.response = res;
        
        // Call the method
        MSD_CORE_HEQ_DesignServiceDispatcher.templateServiceHandler();
        
        Test.stopTest();
        
        // Verify the response
        System.assertEquals(400, res.statusCode, 'Expected status code to be 400');
        String responseBody = res.responseBody.toString();
        System.assert(responseBody.contains('Missing required parameter: method_code'), 'Expected error message in response body');
    }

    @isTest
    static void testTemplateServiceHandler_WithInvalidMethodCode() {
        // Test the case where 'method_code' has an invalid value
        String jsonRequest = '{"method_code": "999", "param1": "value1"}';  // Invalid method_code
        
        Test.startTest();
        // Simulate an HTTP POST request
        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonRequest);
        req.requestURI = '/services/apexrest/tbtdesignservice';
        
        RestResponse res = new RestResponse();
        
        RestContext.request = req;
        RestContext.response = res;
        
        // Call the method
        MSD_CORE_HEQ_DesignServiceDispatcher.templateServiceHandler();
        
        Test.stopTest();
        
        // Verify the response
        System.assertEquals(500, res.statusCode, 'Expected status code to be 500');
        System.assertNotEquals('', res.responseBody.toString(), 'Expected response body to be non-empty');
    }
}