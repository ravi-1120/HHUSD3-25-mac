@IsTest
public class MSD_CORE_HEQ_TemplateServiceTest {

    @IsTest
    public static void testTemplateServiceHandler() {
        // Prepare RestRequest and RestResponse
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;

        // Prepare the request payload
        req.requestBody = Blob.valueOf('{"method_code": "1", "param1": "value1", "param2": "value2"}');
        req.httpMethod = 'POST';

        // Mock the handlers' behavior
        Test.startTest();
        MSD_CORE_HEQ_TemplateServiceDispatcher.templateServiceHandler();
        Test.stopTest();

        
    }

    @IsTest
    public static void testNullRequestBody() {
        // Test when the request body is null
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;

        req.requestBody = Blob.valueOf('{}');
        req.httpMethod = 'POST';

        Test.startTest();
        MSD_CORE_HEQ_TemplateServiceDispatcher.templateServiceHandler();
        Test.stopTest();
    }
}