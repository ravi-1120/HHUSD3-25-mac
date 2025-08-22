public with sharing class MSD_CORE_OpenSearchService {

    public static String getBasicAuthHeader(String username, String password) {
        String credentials = username + ':' + password;
        Blob headerValue = Blob.valueOf(credentials);
        String encoded = EncodingUtil.base64Encode(headerValue);
        return 'Basic ' + encoded;
    }

    public static HttpResponse performSearch(String queryId, String productCode) {
        String endpoint = 'https://vpc-mhee-mir-search-slb7srogwtnklk7w3s6pg2qf3u.us-east-1.es.amazonaws.com/veeva-medcomms/_search';

        // Build the request body
        String requestBody = JSON.serializePretty(new Map<String, Object>{
            'query' => new Map<String, Object>{
                'bool' => new Map<String, Object>{
                    'must' => new List<Object>{
                        new Map<String, Object>{
                            'query_string' => new Map<String, Object>{
                                'query' => queryId
                            }
                        },
                        new Map<String, Object>{
                            'match' => new Map<String, Object>{
                                'product_code' => productCode
                            }
                        }
                    }
                }
            }
        });

        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Authorization', getBasicAuthHeader('MheeMirUser', 'Mhee@1020'));
        req.setBody(requestBody);

        Http http = new Http();
        HttpResponse res;
        try {
            res = http.send(req);
        } catch (Exception ex) {
            System.debug('HTTP callout failed: ' + ex.getMessage());
            throw ex;
        }

        return res;
    }
}