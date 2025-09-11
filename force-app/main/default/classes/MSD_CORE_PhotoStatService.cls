public with sharing class MSD_CORE_PhotoStatService {
  
 @AuraEnabled
    public static String createPhotoStatRecord(Id recordId) {
        Map<String, Object> response = new Map<String, Object>();
        try {

            List<Case> caseList = [SELECT Id, CaseNumber FROM Case WHERE Id = :recordId];

            System.debug('Case Id: ' + recordId);
            System.debug('Case List: ' + caseList);
            
 if (caseList.isEmpty()) {
            response.put('success', false);
            response.put('message', 'Error: Case record not found.');
            return JSON.serialize(response);
        }
            
            Case c = caseList[0];
            
            String casenum = c.CaseNumber;

            String jsonBody = '{"dpocCaseId":"' + casenum + '","defectTypeIds": ["syringe"],"reportedAt":"2025-07-15","countryCode":"' + 'US' + '","defaultLocaleCode":"en-US","multipleUnits":true}';
            System.debug('json payload'+ jsonBody);

           //String endpointUrl = 'https://api-test.merck.com/product-quality-complaints/v1/integration/api/v1/cases';

            String apiKey = '4km48rAOCeg2m5vlVqoody5s2gKFQXhM';
            

            HttpRequest req = new HttpRequest();
            req.setMethod('POST'); 
            req.setEndpoint('https://api-test.merck.com/product-quality-complaints/v1/integration/api/v1/cases');
            req.setBody(jsonBody);
            req.setHeader('Content-Type', 'application/json');


            req.setHeader('X-Merck-Apikey', apiKey);

            String bearerToken = '';
            System.debug('Token: ' + bearerToken);
            req.setHeader('Authorization', 'Bearer ' + bearerToken);

            Http http = new Http();
            HttpResponse res = http.send(req);
            
            System.debug('Response Status Code: ' + res.getStatusCode());
            System.debug('Response Body: ' + res.getBody());
            
 
            if ( res.getStatusCode() == 201) {
                
                try {
                    Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                    String returnedUrl = (String) responseMap.get('publicUrl'); 
                    System.debug('url returened' + returnedUrl);
                    
                    if (returnedUrl == null) {
                        System.debug('No URL found in the response.');
                        return 'Record created successfully, but no URL returned.';
                    }
                    
                    
                    c.MSD_CORE_PhotoStat_Link_URl__c = returnedUrl;
                    update c;
                response.put('success', true);
                response.put('message', 'Record created successfully. Returned URL stored.');
                return JSON.serialize(response); 
                } catch (TypeException e) {
                response.put('success', false);
                response.put('message', 'Failed to parse JSON response.');
                return JSON.serialize(response);
            }
            } else {
            response.put('success', false);
            response.put('message', 'Failed to create record in PhotoStat. Status code: ' + res.getStatusCode());
            return JSON.serialize(response);
        }
        } catch (CalloutException e) {
        response.put('success', false);
        response.put('message', 'Failed to send request to PhotoStat due to proxy error.');
        return JSON.serialize(response);
    } catch (Exception e) {
        response.put('success', false);
        response.put('message', 'An unexpected error occurred.');
        return JSON.serialize(response);
    }
    
  }
}