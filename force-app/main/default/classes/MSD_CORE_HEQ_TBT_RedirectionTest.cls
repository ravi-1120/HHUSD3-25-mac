@isTest
public class MSD_CORE_HEQ_TBT_RedirectionTest {
    
    @isTest
    public static void testGetRedirectURL() {
        // Setup: Create sample input data for the method
        String templateId = 'aAQVC0000001MZZ4A2'; // This will be overridden in the method, but we pass it for testing consistency
        String job_code = 'US-JRC-864';  // This will also be overridden in the method
        
        // Call the method under test
        Test.startTest();
        String redirectURL = MSD_CORE_HEQ_TBT_RedirectionHandler.getRedirectURL(templateId, job_code);
        Test.stopTest();
        
        // Assert: Check if the returned URL is as expected
        String expectedUrl = 'https://tbt-dev.healtheq.com/personalized-resource?aAQVC0000001MZZ4A2/US-JRC-864';
        System.assertEquals(expectedUrl, redirectURL, 'The redirect URL is not as expected.');
    }
    
    // Test for the getSessionId method
    @isTest
    public static void testGetSessionId() {
        // Call the method under test
        Test.startTest();
        String sessionId = MSD_CORE_HEQ_TBT_RedirectionHandler.getSessionId();
        Test.stopTest();
        
        // Assert: Ensure that sessionId is not null or empty
        System.assertNotEquals(null, sessionId, 'Session ID should not be null.');
        System.assertNotEquals('', sessionId, 'Session ID should not be empty.');
    }
}