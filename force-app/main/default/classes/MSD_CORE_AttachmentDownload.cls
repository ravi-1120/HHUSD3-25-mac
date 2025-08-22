/**
* @File Name : MSD_CORE_AttachmentDownload.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : January 17, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification: CK added token expiry logic to handle expiry issues
*==============================================================================
* 1.0 | January 17, 2025 |   | Initial Version
**/
public class MSD_CORE_AttachmentDownload {
    private static final String API_USERNAME = System.Label.NICE_API_USERNAME;
    private static final String API_PASSWORD = System.Label.NICE_API_PASSWORD;
    private static final String CLIENT_ID = System.Label.NICE_CLIENT_ID;
    private static final String CLIENT_SECRET = System.Label.NICE_CLIENT_SECRET ;
    private static final String TOKEN_URL = System.Label.NICE_TOKEN_URL;

    public static String getAccessToken() {
        HttpRequest req = new HttpRequest();
        req.setEndpoint(TOKEN_URL);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        String credentials = API_USERNAME + ':' + API_PASSWORD;
        String encodedCreds = EncodingUtil.base64Encode(Blob.valueOf(credentials));
        req.setHeader('Authorization', 'Basic ' + encodedCreds);
        String body = 'grant_type=password'
                    + '&username=' + EncodingUtil.urlEncode(CLIENT_ID, 'UTF-8')
                    + '&password=' + EncodingUtil.urlEncode(CLIENT_SECRET, 'UTF-8');
        req.setBody(body);

        Http http = new Http();
        try {
            HttpResponse res = http.send(req);
            if (res.getStatusCode() == 200) {
                Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                return (String) result.get('access_token');
            } else {
                System.debug('Failed to get token: ' + res.getBody());
                return null;
            }
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
            return null;
        }
    }

    @future(callout=true)
    public static void makeCallout(Id attachmentId) {
        Attachment att = [SELECT Id, Description FROM Attachment WHERE Id = :attachmentId];
        String attachmentUrl = att.Description;

        HttpRequest request = new HttpRequest();
        request.setEndpoint(attachmentUrl);
        request.setMethod('GET');

        String accessToken = getAccessToken();
        if (accessToken == null) {
            System.debug('Failed to retrieve access token.');
            return;
        }
        request.setHeader('Authorization', 'Bearer ' + accessToken);
        System.debug('Access token'+ accessToken);

        Http http = new Http();
        HttpResponse response = http.send(request);
        if (response.getStatusCode() == 200) {
            att.Body = response.getBodyAsBlob();
            try {
                update att;
                System.debug('Attachment updated successfully with Id: ' + att.Id);
            } catch (DmlException e) {
                System.debug('Error updating attachment: ' + e.getMessage());
            }
        } else {
            System.debug('Failed to download attachment. Status code: ' + response.getStatusCode() + ', Response: ' + response.getBody());
        }
    }
}