/**
 * Component Name:      MSD_CORE_HEQ_PreviewController
 * Created By:          Ravi Modi (Focal CXM)
 * Created Date:        31th July 2024
 * @description:        Server side controller for hEQ_Preview LWC component
 * Test Class:          MSD_CORE_HEQ_PreviewControllerTest
 */
 
public without sharing class MSD_CORE_HEQ_PreviewController {
    
    private final String versionData;

    public class ResourceDataWrapper {
        @AuraEnabled
        public String message { get; set; }
        
        @AuraEnabled
        public ContentVersion contentVersion { get; set; }

        public ResourceDataWrapper(String message, ContentVersion contentVersion) {
            this.message = message;
            this.contentVersion = contentVersion;
        }
    }

    
    /**
     * Method Name  :   getVersionData
     * @description :   Use to get Resource VersionData 
     * @return      :   VersionData
     * Created By   :   Ravi Modi (Focal CXM)
     * Created Date :   5th August 2024
     */
    public String getVersionData() {
        return versionData;
    }
    
    /**
     * Method Name  :   getBusinessRule
     * @description :   Use to get BusinessRule
     * @return      :   BusinessRule
     * Created By   :   Ravi Modi (Focal CXM)
     * Created Date :   07th Aug 2024
     */
    // @AuraEnabled(cacheable=true)
    // public static MSD_CORE_Business_Rules__c getBusinessRule() {
    //     Group usergroup = [SELECT Id,Name, DeveloperName FROM Group WHERE Id IN (SELECT GroupId FROM GroupMember WHERE UserOrGroupId =: UserInfo.getUserId()) LIMIT 1];
    //     return [SELECT Id, Name, MSD_CORE_Can_Download__c, MSD_CORE_User_Group__c	 FROM MSD_CORE_Business_Rules__c WHERE MSD_CORE_User_Group__c =: usergroup.DeveloperName  LIMIT 1];
    // }

    /**
     * Method Name  :   getResourceData
     * @description :   Use to get Resource data
     * param        :   recordId 
     * @return      :   ContentVersion
     * Created By   :   Ravi Modi (Focal CXM)
     * Created Date :   30th July 2024
     */
    @AuraEnabled
    public static ResourceDataWrapper getResourceData(String recordId) {
        String userId = UserInfo.getUserId();
        try {
            ContentVersion cv = [
                SELECT Id, Title, FileType, ContentSize, MSD_CORE_Status__c, ContentDocumentId, MSD_CORE_Fulfillment_Method__c, MSD_CORE_Resource_Type__c, MSD_CORE_Resource_Code__c, MSD_CORE_S3_Source_Path__c, MSD_CORE_HEQ_Content_Type__c, MSD_CORE_Doc_Id__c, VersionData, MSD_CORE_Video_Resource__c 
                FROM ContentVersion 
                WHERE Id = :recordId AND MSD_CORE_Is_Active__c = true AND MSD_CORE_Is_Thumbnail__c = false  AND IsMajorVersion = TRUE AND IsLatest  = TRUE
                AND (MSD_CORE_Status__c = 'Approved for Distribution' 
                        OR MSD_CORE_Status__c = 'Draft' 
                        OR MSD_CORE_Status__c = 'Completed')
                LIMIT 1
            ];

            user a = [SELECT AccountId, Profile.Name FROM User WHERE Id = :userId LIMIT 1];
            Id accountId = a.AccountId;

            if(a.Profile.Name == LABEL.MSD_CORE_HEQ_CustomerProfile){
                userId =  accountId;
            }

            if (cv != null) {
                // Integer linkCount = [
                //     SELECT COUNT() 
                //     FROM ContentDocumentLink 
                //     WHERE LinkedEntityId = :userId 
                //     AND ContentDocumentId = :cv.ContentDocumentId
                // ];

                // if (linkCount > 0) {
                //     return new ResourceDataWrapper(null, cv);
                // } else {
                //     return new ResourceDataWrapper('Access denied', null);
                // }
                return new ResourceDataWrapper(null, cv);
            } else {
                return new ResourceDataWrapper('Content not found', null);
            }
        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage() + ' at line: ' + e.getLineNumber());
            return new ResourceDataWrapper(e.getMessage(), null);
        }
    }

    @AuraEnabled
    public static List<ContentVersion> getContentVersionsByJobCode(String jobCode) {
        try {
            Set<Id> contentDocumentIdList = new Set<Id>();
            List<ContentDocumentLink> contentDocumentLinkList = new List<ContentDocumentLink>();
        
            String profileName = [SELECT Id,Name FROM Profile WHERE Id =: UserInfo.getProfileId()].Name;
            if(profileName == LABEL.MSD_CORE_HEQ_CustomerProfile){
                
                String AccountId = [SELECT Id,AccountId FROM User WHERE Id=: UserInfo.getUserId()].AccountId;
                
                contentDocumentLinkList = [SELECT Id, ContentDocumentId, LinkedEntityId, ShareType, Visibility FROM ContentDocumentLink WHERE LinkedEntityId =: AccountId];
                for(ContentDocumentLink cdl: contentDocumentLinkList){
                    contentDocumentIdList.add(cdl.ContentDocumentId);
                }
            }else{
                for(ContentDocumentLink cd: [SELECT Id, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId =: UserInfo.getUserId()]){
                    contentDocumentIdList.add(cd.ContentDocumentId);
                }
            }

            // Query to fetch ContentVersion records based on job code
            List<ContentVersion> contentVersions = [
                
                SELECT Id, Title, FileType, ContentSize, MSD_CORE_Status__c, ContentDocumentId, MSD_CORE_Resource_Type__c, MSD_CORE_Resource_Code__c, MSD_CORE_S3_Source_Path__c, MSD_CORE_HEQ_Content_Type__c, MSD_CORE_Doc_Id__c, VersionData, MSD_CORE_Video_Resource__c 
                FROM ContentVersion
                WHERE MSD_CORE_Resource_Code__c = :jobCode  AND IsMajorVersion = TRUE AND IsLatest  = TRUE
                AND ContentDocumentId =: contentDocumentIdList
                
            ];

            system.debug('contentVersions----->'+contentVersions);
            
            return contentVersions;
        } catch (Exception e) {
            System.debug('Error fetching ContentVersion records: ' + e.getMessage());
            return new List<ContentVersion>();
        }
    }

    public static String generateAuthToken(String userName, String password, String endPointURL) {
        HttpResponse httpResponse;
        String result;

        try {
            /* Building the request */
            String authEndpoint = endPointURL + '/auth?username=' + userName + '&password=' + password;
            System.debug('Auth URL: ' + authEndpoint);

            Integer readTimeoutValue = Integer.valueOf(System.Label.MSD_CORE_HEQ_Hibbert_API_Call_Time);

            HttpRequest authRequest = new HttpRequest();
            authRequest.setEndpoint(authEndpoint);
            authRequest.setMethod('POST');
            authRequest.setHeader('Content-Type', 'application/x-www-form-urlencoded');
            authRequest.setHeader('Accept', 'application/json');
            authRequest.setTimeout(readTimeoutValue);

            /* Sending the request */
            Http http = new Http();
            httpResponse = http.send(authRequest);

            System.debug('Response Status Code: ' + httpResponse.getStatusCode());
            System.debug('Response Body: ' + httpResponse.getBody());

            /* Handling the response */
            if (httpResponse.getStatusCode() == 200) {
                Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(httpResponse.getBody());
                String status = (String) responseMap.get('responseStatus');
                String message = (String) responseMap.get('responseMessage');

                if (status != 'FAILURE') {
                    result = String.valueOf(responseMap.get('sessionId'));
                } else {
                    result = 'Error: ' + message;
                }
            } else {
                System.debug('Error Response: ' + httpResponse.getBody());
                result = 'Error: ' + httpResponse.getBody();
            }
        } catch (Exception ex) {
            System.debug('generateAuthToken Error: ' + ex);
            result = 'Error: ' + ex.getMessage();
        }

        return result;
    }

    @AuraEnabled
    public static String getDocumentToken(String documentId) {
        HttpResponse httpResponse;
        String documentToken;

        try {
             /* Fetching credentials from configuration */
            String customSettingName = 'VVPM';
            MSD_CORE_HEQ_Integration_Creds__c settingRecord = [SELECT MSD_CORE_HEQ_User_Name__c, MSD_CORE_HEQ_Password__c, MSD_CORE_HEQ_Endpoint_URL__c FROM MSD_CORE_HEQ_Integration_Creds__c WHERE MSD_CORE_HEQ_Setting_Name__c = :customSettingName LIMIT 1];

            if (settingRecord == null) {
                throw new AuraHandledException('Custom setting record not found: ' + customSettingName);
            }

            String userName = settingRecord.MSD_CORE_HEQ_User_Name__c;
            String password = settingRecord.MSD_CORE_HEQ_Password__c;
            String endPointURL = settingRecord.MSD_CORE_HEQ_Endpoint_URL__c;

            /* Call to generateAuthToken to get the session ID */
            String sessionId = generateAuthToken(userName, password, endPointURL);
            
            /* Check if sessionId retrieval was successful */
            if (sessionId.startsWith('Error')) {
                throw new AuraHandledException('Failed to generate session ID: ' + sessionId);
            }

            /* Construct the endpoint for fetching the document token */
            String docTokenEndpoint = endPointURL + '/objects/documents/tokens?docIds=' + documentId;
            System.debug('Document Token URL: ' + docTokenEndpoint);

            Integer readTimeoutValue = Integer.valueOf(System.Label.MSD_CORE_HEQ_Hibbert_API_Call_Time);

            /* Create HTTP request for fetching the document token */
            HttpRequest docTokenRequest = new HttpRequest();
            docTokenRequest.setEndpoint(docTokenEndpoint);
            docTokenRequest.setMethod('POST');
            docTokenRequest.setHeader('Content-Type', 'application/json');
            docTokenRequest.setHeader('Accept', 'application/json');
            docTokenRequest.setHeader('Authorization', +sessionId);
            docTokenRequest.setTimeout(readTimeoutValue);

            /* Sending the request */
            Http http = new Http();
            httpResponse = http.send(docTokenRequest);

            System.debug('Response Status Code: ' + httpResponse.getStatusCode());
            System.debug('Response Body: ' + httpResponse.getBody());

            /* Handle the response for document token */                       
            if (httpResponse.getStatusCode() == 200) {
                Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(httpResponse.getBody());
                String status = (String) responseMap.get('responseStatus');
                if (status == 'SUCCESS') {
                    /* Extracting the token from the response */
                    List<Object> tokens = (List<Object>) responseMap.get('tokens');
                    if (tokens != null && !tokens.isEmpty()) {
                        Map<String, Object> tokenData = (Map<String, Object>) tokens[0];
                        documentToken = String.valueOf(tokenData.get('token__v'));
                    }
                } else {
                    String message = (String) responseMap.get('responseMessage');
                    throw new AuraHandledException('Failed to fetch document token: ' + message);
                }
            } else {
                System.debug('Error Response: ' + httpResponse.getBody());
                throw new AuraHandledException('Error fetching document token: ' + httpResponse.getBody());
            }
        } catch (Exception ex) {
            System.debug('getDocumentToken Error: ' + ex);
            throw new AuraHandledException('Error fetching document token: ' + ex.getMessage());
        }

        return documentToken;
    }

    @AuraEnabled
    public static String getSessionId() {
        String response;
        try {

            /* Fetching credentials from configuration */
            String customSettingName = 'AWS Presigned';
            MSD_CORE_HEQ_Integration_Creds__c settingRecord = [SELECT MSD_CORE_HEQ_User_Name__c, MSD_CORE_HEQ_Password__c, MSD_CORE_HEQ_Endpoint_URL__c FROM MSD_CORE_HEQ_Integration_Creds__c WHERE MSD_CORE_HEQ_Setting_Name__c = :customSettingName LIMIT 1];

            if (settingRecord == null) {
                throw new AuraHandledException('Custom setting record not found: ' + customSettingName);
            }

            String userName = settingRecord.MSD_CORE_HEQ_User_Name__c;
            String password = settingRecord.MSD_CORE_HEQ_Password__c;
            String endPointURL = settingRecord.MSD_CORE_HEQ_Endpoint_URL__c;
            
            /* Construct SOAP request body */
            String soapBody = '<?xml version="1.0" encoding="utf-8"?>' +
                '<env:Envelope xmlns:xsd="http://www.w3.org/2001/XMLSchema" ' +
                'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" ' +
                'xmlns:env="http://schemas.xmlsoap.org/soap/envelope/">' +
                '<env:Body>' +
                '<n1:login xmlns:n1="urn:partner.soap.sforce.com">' +
                '<n1:username>' + userName + '</n1:username>' +
                '<n1:password>' + password + '</n1:password>' +
                '</n1:login>' +
                '</env:Body>' +
                '</env:Envelope>';

            /* HTTP request */
            HttpRequest req = new HttpRequest();
            req.setEndpoint(endPointURL);
            req.setMethod('POST');
            req.setHeader('Content-Type', 'text/xml');
            req.setHeader('SOAPAction', '""');
            req.setBody(soapBody);

            Http http = new Http();
            HttpResponse res = http.send(req);

            /* Parse response for session ID */
            if (res.getStatusCode() == 200) {
                Dom.Document doc = new Dom.Document();
                doc.load(res.getBody());

                Dom.XmlNode sessionIdNode = doc.getRootElement()
                    .getChildElement('Body', 'http://schemas.xmlsoap.org/soap/envelope/')
                    .getChildElement('loginResponse', 'urn:partner.soap.sforce.com')
                    .getChildElement('result', 'urn:partner.soap.sforce.com')
                    .getChildElement('sessionId', 'urn:partner.soap.sforce.com');

                response = sessionIdNode.getText();
            }
        } catch (Exception ex) {
            throw new AuraHandledException('Error obtaining session ID: ' + ex.getMessage());
        }

        return response;
    }
}