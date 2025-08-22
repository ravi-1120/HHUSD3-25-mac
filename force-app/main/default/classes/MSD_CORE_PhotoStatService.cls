public class MSD_CORE_PhotoStatService {
    @AuraEnabled
    public static String createPhotoStatRecord(Id recordId) {
        Map<String, Object> response = new Map<String, Object>();
        try {
            // Retrieve the Case record
            List<Case> caseList = [SELECT Id, CaseNumber FROM Case WHERE Id = :recordId];
           // Setting_MRK__c mrkSetting = [SELECT Id, Name, Active_MRK__c, Description_MRK__c,External_ID_MRK__c FROM Setting_MRK__c WHERE External_ID_MRK__c = 'Photo' ];
            //System.debug('Token: ' + mrkSetting.Description_MRK__c);
            System.debug('Case Id: ' + recordId);
            System.debug('Case List: ' + caseList);
            
 if (caseList.isEmpty()) {
            response.put('success', false);
            response.put('message', 'Error: Case record not found.');
            return JSON.serialize(response);
        }
            
            Case c = caseList[0];
            
            String casenum = c.CaseNumber;
            Date rtime = System.today();
            
            // Prepare the JSON payload for the REST request
            String jsonBody = '{"dpocCaseId":"' + casenum + '","defectTypeIds":["missing-unit"],"reportedAt":"2025-07-15","countryCode":"' + 'US' + '","defaultLocaleCode":"en-US","multipleUnits":true}';
            System.debug('json payload'+ jsonBody);
            // Set the endpoint URL for PhotoStat
           //String endpointUrl = 'https://api-test.merck.com/product-quality-complaints/v1/api/v1/cases';
            //String endpointUrl = 'callout:PhotoStatNC/product-quality-complaints/v1/api/v1/cases';
            
            // Set the API key
            String apiKey = '4km48rAOCeg2m5vlVqoody5s2gKFQXhM';
            
            // Set the HTTP request headers
            HttpRequest req = new HttpRequest();
            req.setMethod('POST'); 
            req.setEndpoint('callout:PhotoStatNC/product-quality-complaints/v1/api/v1/cases');
            req.setBody(jsonBody);
            req.setHeader('Content-Type', 'application/json');

            // Set custom headers
            req.setHeader('X-Merck-Apikey', apiKey);

            //String bearerToken = 'eyJraWQiOiJiQjhVblA1R3hhZXY5bXh1SDVBWnk0Y1JMYStJUlRLa0lUckVHb1B0djdnPSIsImFsZyI6IlJTMjU2In0.eyJhdF9oYXNoIjoiNEJlYjJFWHc0Qi1vWGJucTVQM3lmUSIsInN1YiI6IjU1ZmZmOWY1LTA1OGYtNGIyNC04ZWQ3LWY2ZDE1ZDY1Y2NiNCIsImVtYWlsX3ZlcmlmaWVkIjpmYWxzZSwiaXNzIjoiaHR0cHM6XC9cL2NvZ25pdG8taWRwLnVzLWVhc3QtMS5hbWF6b25hd3MuY29tXC91cy1lYXN0LTFfWEF0Q3hObzdnIiwiY29nbml0bzp1c2VybmFtZSI6Imh0dHBzOlwvXC9waW5nZmVkLXV0Lm1lcmNrLmNvbV9rYXVzaGlrYyIsImdpdmVuX25hbWUiOiJDaGV0YW4iLCJub25jZSI6IllEUEU0VjRvZXo3YVVFa2t3Q0NUSHJjSWJ0dVl0OXlwZ2tyeHhRSW9SX19waEpzWnRtN1NQU1gxNG92dU1SQ1h2UXhROFNOWFYtdlRObzV6dU9nUjQ0dHNwRlZtdDVtSy1YZTdUcVpxMjRPZmVIdmUtYlN2RWJkM0ZFbmxjVnVlcDdQRkhTSWxhOWdISU5DcGJjSGIzR0hON3pVVzd2ZTRqaVRtd2ZqRlktRSIsIm9yaWdpbl9qdGkiOiJhYTVmMTBiYi00YTU5LTQxOWQtYTViZi1jZjU0YmM4NTQ2YmEiLCJhdWQiOiI2bGxjODFrczM1a3JlczI0aWhsazA1ZmpiaCIsImlkZW50aXRpZXMiOlt7InVzZXJJZCI6ImthdXNoaWtjIiwicHJvdmlkZXJOYW1lIjoiaHR0cHM6XC9cL3BpbmdmZWQtdXQubWVyY2suY29tIiwicHJvdmlkZXJUeXBlIjoiT0lEQyIsImlzc3VlciI6bnVsbCwicHJpbWFyeSI6InRydWUiLCJkYXRlQ3JlYXRlZCI6IjE3NDI0ODk0NDY5NjMifV0sInRva2VuX3VzZSI6ImlkIiwiYXV0aF90aW1lIjoxNzUzMjAxMzc0LCJleHAiOjE3NTMyMzAxNzQsImlhdCI6MTc1MzIwMTM3NCwiZmFtaWx5X25hbWUiOiJLYXVzaGlrIiwianRpIjoiYzQ5ZjI3YjctYWZhZS00MTRhLTg3YWQtYmE1MWRlNDZhNTJjIiwiZW1haWwiOiJjaGV0YW4ua2F1c2hpa0Btc2QuY29tIn0.hQUCIgzgghyzS_DfOeu8iyTYTFKdxiHD98IyoiUlwrlcm7q4nZ5gTy-1KLmGN3UQZjaYDBXyH3gjWnWSp0HPfVel_hCQZvBHURCtC6NB1R6vqmYn05tY7XonjclY80brpwaWAoUZWUXGWnopUQyGYgzko_tvY5bvgopA0m81GqzLAJypmfzo5ZubENZ5_MR19eA6yPEzl4RXjadGnh0gUX5GBTwJF-SfX2SEqP-QzjLbvCz9eTqcypMgoMNCfDnTh0tNZAUmJLrn66lbV7m3TRZPwP_LS_UQ4gaaY9pmyh6iAeGPnUNQN0GKRS01kfDfcs-XfCqavJj4CUdjBowoWQ';
            //System.debug('Token: ' + bearerToken);
            //req.setHeader('Authorization', 'Bearer ' + bearerToken);

            Http http = new Http();
            HttpResponse res = http.send(req);
            
            System.debug('Response Status Code: ' + res.getStatusCode());
            System.debug('Response Body: ' + res.getBody());
            
            // Check if the response was successful
            if ( res.getStatusCode() == 201) {
                // Parse the JSON response to get the returned URL
                try {
                    Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                    String returnedUrl = (String) responseMap.get('publicUrl'); 
                    System.debug('url returened' + returnedUrl);
                    
                    if (returnedUrl == null) {
                        System.debug('No URL found in the response.');
                        return 'Record created successfully, but no URL returned.';
                    }
                    
                    // Store the returned URL in a custom field on the Case record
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