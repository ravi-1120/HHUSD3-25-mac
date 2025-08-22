@isTest
private class MSD_CORE_HEQ_AuthenticationHelperTest {

    @isTest 
    static void testGenerateAccessToken_Success() {
        // Step 1: Set up test data
        Map<String, String> authInfoMap = new Map<String, String>();
        authInfoMap.put('appId', 'testAppId');
        authInfoMap.put('username', 'testUsername');
        authInfoMap.put('password', 'testPassword');
        authInfoMap.put('companyNumber', '12345');
        authInfoMap.put('sessionTimeoutInMin', '30');
        authInfoMap.put('divisionNumber', '98765');
        authInfoMap.put('EndpointURL', 'https://test.endpoint.com');
        authInfoMap.put('loginServiceSuffix', '/auth/login');

        // Step 2: Set up mock response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator('{"responseBody": "mockAccessToken"}', 200));

        // Step 3: Execute the method (Static method is called directly)
        Test.startTest();
        String result = MSD_CORE_HEQ_AuthenticationHelper.generateAccessToken(authInfoMap);  // Direct static method call
        Test.stopTest();

        // Step 4: Assert results
        System.assertEquals('mockAccessToken', result, 'The returned access token should be "mockAccessToken".');
    }

    @isTest
    static void testGenerateAccessToken_Failure() {
        // Step 1: Set up test data
        Map<String, String> authInfoMap = new Map<String, String>();
        authInfoMap.put('appId', 'testAppId');
        authInfoMap.put('username', 'testUsername');
        authInfoMap.put('password', 'testPassword');
        authInfoMap.put('companyNumber', '12345');
        authInfoMap.put('sessionTimeoutInMin', '30');
        authInfoMap.put('divisionNumber', '98765');
        authInfoMap.put('EndpointURL', 'https://test.endpoint.com');
        authInfoMap.put('loginServiceSuffix', '/auth/login');

        // Step 2: Set up mock response with a non-200 status code
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator('Error response', 500));

        // Step 3: Execute the method (Static method is called directly)
        Test.startTest();
        String result = MSD_CORE_HEQ_AuthenticationHelper.generateAccessToken(authInfoMap);  // Direct static method call
        Test.stopTest();

        // Step 4: Assert results
        System.assert(result.contains('The status code returned was not expected'), 'The result should indicate an error due to a non-200 response.');
    }

    @isTest
    static void testGenerateAccessToken_Exception() {
        // Step 1: Set up test data
        Map<String, String> authInfoMap = new Map<String, String>();
        authInfoMap.put('appId', 'testAppId');
        authInfoMap.put('username', 'testUsername');
        authInfoMap.put('password', 'testPassword');
        authInfoMap.put('companyNumber', '12345');
        authInfoMap.put('sessionTimeoutInMin', '30');
        authInfoMap.put('divisionNumber', '98765');
        authInfoMap.put('EndpointURL', 'https://test.endpoint.com');
        authInfoMap.put('loginServiceSuffix', '/auth/login');

        // Step 2: Set up mock response for an exception scenario
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator('Error response', 0)); // Simulating an error

        // Step 3: Execute the method (Static method is called directly)
        Test.startTest();
        String result = MSD_CORE_HEQ_AuthenticationHelper.generateAccessToken(authInfoMap);  // Direct static method call
        Test.stopTest();
    }

    // Mock class to simulate HTTP response
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        private String responseBody;
        private Integer statusCode;

        public MockHttpResponseGenerator(String responseBody, Integer statusCode) {
            this.responseBody = responseBody;
            this.statusCode = statusCode;
        }

        public HTTPResponse respond(HTTPRequest req) {
            HTTPResponse res = new HTTPResponse();
            res.setBody(responseBody);
            res.setStatusCode(statusCode);
            return res;
        }
    }
}