/*
* Class		    : 	MSD_CORE_HEQ_AuthenticationHelper
* Author		:	Ambadas Joshi (joshi.ambadas@merck.com)
* Purpose		: 	This class handles the authentication to the API integration with Hibbert (print vendor)
* Date Created	:	03-Oct-2024
*/ 
public class MSD_CORE_HEQ_AuthenticationHelper {	
    /*To obtain the access token to be used in subsequent requests*/
	public Static String generateAccessToken(Map<String, String> authInfoMap) {
        HttpResponse response;        
        try 
        {
            Map<String, String> requestMap = new Map<String, String>();
            
            requestMap.put('appId', authInfoMap.get('appId'));
            requestMap.put('username', authInfoMap.get('username'));
            requestMap.put('password', authInfoMap.get('password'));
            requestMap.put('companyNumber', authInfoMap.get('companyNumber'));
            requestMap.put('sessionTimeoutInMin', authInfoMap.get('sessionTimeoutInMin'));
            requestMap.put('divisionNumber', authInfoMap.get('divisionNumber'));
           
            String endpointURL = authInfoMap.get('EndpointURL');
            String loginServiceSuffix = authInfoMap.get('loginServiceSuffix');
            system.debug('Final URL-------->>>'+endpointURL + loginServiceSuffix);
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint(endpointURL + loginServiceSuffix);
            request.setMethod('POST');
			request.setBody(JSON.Serialize(requestMap));
            request.setHeader('Content-Type', 'application/json');
			request.setTimeOut(120000);
            request.setHeader('Accept', 'application/json');            
            system.debug('Request JSON: ' + JSON.Serialize(requestMap));
			response = http.send(request);

            if (response.getStatusCode() != 200) {
            	return 'The status code returned was not expected: ' + response.getStatusCode() + ' - ' + response.getStatus() + ' - ' + response.getBody();
			}
            else {
                System.debug('Success: ' + response.getBody());
                Map <String, Object> results = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                return (string)results.get('responseBody');
            }
        } catch(Exception e) {
            System.debug('Error' + e);
            MSD_CORE_HEQ_SystemLoggerService.logEvent(
                    'Print',
                    'Error',
                    'Failed',
                    'Error in generateAccessToken::>'+ e.getMessage() + '---' + e.getLineNumber(),
                    'MSD_CORE_HEQ_AuthenticationHelper.generateAccessToken'
                );
            return 'ERROR: ' + e.getMessage();
        }
        
    }    
}