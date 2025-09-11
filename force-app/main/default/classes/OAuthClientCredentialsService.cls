public with sharing class OAuthClientCredentialsService {
  
    public static final String TOKEN_URL      = 'https://api-test.merck.com/product-quality-complaints/v1/integration/oauth2/token';
    public static final String CLIENT_ID      = '54rjgqnedttcle95g7e7lkrcr5';
    public static final String CLIENT_SECRET  = '114oc7bp228dpkd6d2hmdlingicld3m6ckgnktgtv23fh92ted2s';
    public static final String API_KEY_HEADER = 'X-Merck-Apikey'; 
    public static final String API_KEY_VALUE  = '4km48rAOCeg2m5vlVqoody5s2gKFQXhM';

    public class TokenResponse {
        public String access_token;
        public String token_type;
        public Integer expires_in;
        public String scope;
    }


    @AuraEnabled(cacheable=false)
    public static String fetchAccessToken() {
        HttpRequest req = new HttpRequest();
        req.setEndpoint(TOKEN_URL);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        req.setHeader(API_KEY_HEADER, API_KEY_VALUE);


        List<String> parts = new List<String>{
            'grant_type=' + EncodingUtil.urlEncode('client_credentials','UTF-8'),
            'client_id=' + EncodingUtil.urlEncode(CLIENT_ID,'UTF-8'),
            'client_secret=' + EncodingUtil.urlEncode(CLIENT_SECRET,'UTF-8')
        };

        req.setBody(String.join(parts,'&'));

        Http http = new Http();
        HttpResponse res = http.send(req);

        Integer sc = res.getStatusCode();
        if (sc >= 200 && sc < 300) {
            TokenResponse tr = (TokenResponse) JSON.deserialize(res.getBody(), TokenResponse.class);
            if (tr == null || String.isBlank(tr.access_token)) {
                throw new CalloutException('Token response missing access_token');
            }
            return tr.access_token;
        }
        throw new CalloutException('Token request failed: ' + res.getStatus() + ' - ' + res.getBody());
    }
}