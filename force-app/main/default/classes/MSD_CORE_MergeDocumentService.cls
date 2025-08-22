public with sharing class MSD_CORE_MergeDocumentService {
    
    public class MergeRequest {
        public String cover_letter_url;
        public String veeva_document_id;
        public String major_version;
        public String minor_version;
        public String user_id;
    }

    public class MergeResponse {
        // Define expected fields from the response if needed
        // public String result;
    }

    public static HttpResponse sendMergeRequest(String coverLetterUrl, String veevaDocumentId, String userId, String majorver, String minorver) {
        //String endpoint = 'https://api-test.merck.com/medical-information-retrieval/v1/merge-document';

        Boolean isSandbox = MSD_CORE_MIRSearchController.isSandbox();

        String endpoint = Label.MSD_CORE_MS_Merge_Endpoint_UAT;
        String apiKey = Label.MSD_CORE_MS_APIKEY_UAT;

        if(isSandbox == false) {        
            endpoint = Label.MSD_CORE_MS_Merge_Endpoint_PROD;
            apiKey = Label.MSD_CORE_MS_APIKEY_PROD;
        }

        MergeRequest requestBody = new MergeRequest();
        requestBody.cover_letter_url = coverLetterUrl;
        requestBody.veeva_document_id = veevaDocumentId;
        requestBody.major_version = majorver;
        requestBody.minor_version = minorver;
        requestBody.user_id = userId;

        System.debug(' ::::: ' + JSON.serialize(requestBody));

        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('X-Merck-APIKey', apiKey);
        req.setBody(JSON.serialize(requestBody));

        Http http = new Http();
        HttpResponse res;
        try {
            res = http.send(req);
            System.debug('res : ' + res.getBody());
        } catch (Exception e) {
            System.debug('HTTP request failed: ' + e.getMessage());
            throw e;
        }
        return res;
    }
}