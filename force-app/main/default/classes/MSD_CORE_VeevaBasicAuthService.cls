public with sharing class MSD_CORE_VeevaBasicAuthService {

    private static final String AUTH_ENDPOINT = '/api/v24.2/auth'; // Replace with Veeva's auth URL
    
    // Method to query the API using Basic Authentication
    public static String authenticateWithVeeva() {
        String sessionId = null;
        
        try {
            List<MSD_CORE_Veeva_MedComms_Config__mdt> medcommsConfig = [SELECT Id, MSD_CORE_MedComms_Domain__c, 
                                                                        MSD_CORE_Password__c, MSD_CORE_Username__c
                                                                        FROM MSD_CORE_Veeva_MedComms_Config__mdt 
                                                                        LIMIT 1];
            
            if(medcommsConfig.size() > 0) {
                // Prepare the HTTP request
                HttpRequest req = new HttpRequest();
                req.setEndpoint(medcommsConfig[0].MSD_CORE_MedComms_Domain__c + AUTH_ENDPOINT);
                req.setMethod('POST');
                req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
                req.setHeader('Accept', 'application/json');
    
                // Set the body with username and password in URL-encoded format
                String requestBody = 'username=' + EncodingUtil.urlEncode(medcommsConfig[0].MSD_CORE_Username__c, 'UTF-8') 
                                   + '&password=' + EncodingUtil.urlEncode(medcommsConfig[0].MSD_CORE_Password__c, 'UTF-8');
                req.setBody(requestBody);
                
                // Send the HTTP request
                Http http = new Http();
                HttpResponse res = http.send(req);
    
                // Check the response status and handle the response
                if (res.getStatusCode() == 200) {
                    // Successfully authenticated, now parse the response body
                    Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                    
                    // Check if the responseStatus is "SUCCESS"
                    if (responseMap.get('responseStatus') == 'SUCCESS') {
                        // Extract the sessionId from the response
                        sessionId = (String) responseMap.get('sessionId');
                    } else {
                        throw new AuthException('Authentication failed: ' + res.getBody());
                    }
                } else {
                    // Handle error responses
                    System.debug('Authentication failed. Response: ' + res.getBody());
                    throw new AuthException('Failed to authenticate. Status Code: ' + res.getStatusCode());
                }
            }
            else {
                
            }
        } catch (Exception ex) {
            System.debug('Exception during authentication: ' + ex.getMessage());
            throw new AuthException('Error during authentication: ' + ex.getMessage());
        }
        
        return sessionId; // Return the sessionId
    }
    
    // Custom exception for Basic Authentication errors
    public class AuthException extends Exception {}
}