/**
* @File Name : MSD_CORE_MIRSearchController.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : October 7, 2024
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | October 7, 2024 |   | Initial Version
**/

public without sharing class MSD_CORE_MIRSearchController {

    @AuraEnabled
    public static String searchMedcomms(String keyword, String productName) {
        Boolean isSandbox = MSD_CORE_MIRSearchController.isSandbox();

        String endpoint = Label.MSD_CORE_MS_Endpoint_UAT;
        String apiKey = Label.MSD_CORE_MS_APIKEY_UAT;

        if(isSandbox == false) {        
            endpoint = Label.MSD_CORE_MS_Endpoint_PROD;
            apiKey = Label.MSD_CORE_MS_APIKEY_PROD;
        }

        try {
            // Create an HTTP request
            HttpRequest req = new HttpRequest();
            //req.setEndpoint('https://api-test.merck.com/medical-information-retrieval/v1/search-os');
            //req.setHeader('X-Merck-APIKey', 'jAAyAOYLeCQSvAYZIsDVw2898jIqwVMX');
            req.setEndpoint(endpoint);
            req.setHeader('X-Merck-APIKey', apiKey);
            req.setMethod('POST');

            // Create the JSON body for the POST request
            String requestBody = JSON.serialize(new Map<String, Object>{
                'query' => new Map<String, Object>{
                    'bool' => new Map<String, Object>{
                        'must' => new List<Object>{
                            new Map<String, Object>{
                                'query_string' => new Map<String, Object>{
                                    'query' => keyword
                                }
                            },
                            new Map<String, Object>{
                                'match' => new Map<String, Object>{
                                    'product_code' => productName
                                }
                            }
                        }
                    }
                }
            });

            system.debug('requestBody :::::' + requestBody);

            // Set the request body
            req.setHeader('Content-Type', 'application/json');
            req.setBody(requestBody);

            // Send the HTTP request
            Http http = new Http();
            HttpResponse res = http.send(req);
            System.debug('50'+ res);
            System.debug('50'+ res.getBody());
            // Return the response
            return res.getBody();
        } catch (Exception e) {
            // Handle any exceptions
            System.debug('Error: ' + e.getMessage());
            return null;
        }
    }

    @AuraEnabled
    public static String submitUncodedCase(String productCode, String requestQuestion) {
        Boolean isSandbox = isSandbox();

        String API_ENDPOINT = Label.MSD_CORE_MIIGS_Endpoint_UAT;
        String API_KEY = Label.MSD_CORE_MIIGS_APIKEY_UAT;

        if(isSandbox == false) {        
            API_ENDPOINT = Label.MSD_CORE_MIIGS_Endpoint_PROD;
            API_KEY = Label.MSD_CORE_MIIGS_APIKEY_PROD;
        }

        System.debug('66'+ productCode + requestQuestion);
        String currentUserEmail = UserInfo.getUserEmail();
        Contact details = [SELECT Id, FirstName, LastName, Phone, Email, MailingStreet, MailingPostalCode, MailingState, MailingCity, MailingCountry from Contact where Email =:currentUserEmail LIMIT 1];
        system.debug('70'+ details);
        // Construct the HTTP request
        HttpRequest req = new HttpRequest();
        Http http = new Http();
        
        req.setEndpoint(API_ENDPOINT);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('x-api-key', API_KEY);

        String guid = UUID.randomUUID().toString();
        
        // Define the body of the request  UNIQUECASENUMBER-0003
        String requestBody = '{"division": "US", "source_department": "Medical Information",'
            + '"requestid": "'+guid+'", "source_system": "PAYORPORTAL",'
            + '"source_language": "English", "source_type": "MI",'
            + '"data": [{"pir_status_code": "TRANSFERRED",'
            + '"external_req_id": "'+guid+'",'
            + '"contact_party_id": "'+details.Email+'",'
            + '"origin_system": "PAYORPORTAL", "case_language": "English",'
            + '"req_date_utc": "'+DateTime.now()+'",'
            + '"case_source": "PAYORPORTAL",'
            + '"contact_firstname": "'+details.FirstName+'",' 
            + '"contact_lastname": "'+details.LastName+'",'
            + '"contact_degree": "ANP",' 
            + '"question_product_code":"'+productCode+'-US",'
            + '"contact_address_line_1": "'+details.MailingStreet+'",' 
            + '"contact_address_line_2": "",'
            + '"contact_postal": "'+details.MailingPostalCode+'",'
            + '"contact_state": "'+details.MailingState+'",'
            + '"contact_city": "'+details.MailingCity+'",'
            + '"contact_email": "'+details.Email+'",'
            + '"contact_country": "'+details.MailingCountry+'",'
            + '"contact_phone1": "'+details.Phone+'",'
            + '"contact_company": "MSD",'
            + '"contact_is_payor": "Y",'
            + '"case_handling": "E-Mail",'
            + '"coded_pir_ind": "N", "outcome": "", "category": "",'
            + '"area_of_interest": "", "reason_for_contact": "",'
            + '"miportalsystemid": "BA0009667",'
            + '"document": [{"docid": "",'
            + '"version": "", "cover_letter": "",'
            + '"cover_letter_pagecount": "", "outcome_letter": "", "length_of_excursion1": "",'
            + '"temperature_of_excursion1": "", "expiration_date": ""}],'
            + '"question":"'+ requestQuestion +'"}]}';

        req.setBody(requestBody);
        System.debug('101'+ requestBody);
        try {
            // Send the HTTP request and capture the response
            HttpResponse res = http.send(req);
            if (res.getStatusCode() == 200 || res.getStatusCode() == 201) {
                return 'Request successful. guid: ' + guid + ' Response: ' + res.getBody();
            } else {
                return 'Error: HTTP  guid: ' + guid + ' ' + res.getStatusCode() + ' - ' + res.getBody();
            }
        } catch (Exception e) {
            return 'Error: ' + e.getMessage();
        }
    }

    @AuraEnabled
    public static String generateCoverLetter(String productCode, String requestQuestion, String uri, String docnum, String docid){
        
        try {
            List<MSD_CORE_Product__c> productList = [SELECT Id, Product_Name__c, Generic_Name__c, Mapping_Product_Codes__c, Emergency_Use_Authorization__c FROM MSD_CORE_Product__c WHERE Product_Code__c =: productCode];
            String type = 'Approved';
            String productName = '';

            if(productList.size() > 0) {
                productName = (productList[0].Product_Name__c != null ? productList[0].Product_Name__c : '') + ' ' + (productList[0].Generic_Name__c != null ? productList[0].Generic_Name__c : '');
                if(productList[0].Emergency_Use_Authorization__c == true) {
                    type = 'Emergency';
                }
                else if(productList[0].Mapping_Product_Codes__c != null) {
                    type = 'Pipeline';
                }
            }

            Map<String, String> pdfMap = MSD_CORE_CoverLetterGenerator.generateAndSavePDF(formatDateToMMDDYYYY(Date.today()), productName, requestQuestion, type);
            
            String contentDocumentId = new List<String> (pdfMap.keyset()).get(0);
            String pdfDownloadUrl = pdfMap.get(contentDocumentId);

            return contentDocumentId + '~~~~~' + pdfDownloadUrl;
        } catch (Exception e) {
            return 'Error: ' + e.getMessage();
        }
    }

    @AuraEnabled
    public static DocumentWrapper openDocument(String productCode, String requestQuestion, String uri, String docnum, String docid, String majorver, String minorver, String contentDocumentId){
        Boolean isSandbox = isSandbox();
        try {
            // Send the HTTP request and capture the response
            HttpResponse res = MSD_CORE_MergeDocumentService.sendMergeRequest(uri, docid, UserInfo.getName(), majorver, minorver);
            if (res.getStatusCode() == 200 || res.getStatusCode() == 201) {
                
                Map<String, Object> resultMap = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                String documentURL = (String) resultMap.get('documentURL');

                if(isSandbox) {
                    documentURL = Label.MSD_CORE_MIR_Cloudfront_UAT + docid + '_' + UserInfo.getName() + '.pdf';
                }
                else {
                    documentURL = Label.MSD_CORE_MIR_Cloudfront_PROD + docid + '_' + UserInfo.getName() + '.pdf';
                }

                String codedCaseResponse = submitCodedCase(productCode, requestQuestion, documentURL, docnum, docid);

                deleteCoverLetter(contentDocumentId);

                return new DocumentWrapper(documentURL, codedCaseResponse);
            } else {
                return new DocumentWrapper('Error: HTTP ' + res.getStatusCode() + ' - ' + res.getBody(), '');
            }
        } catch (Exception e) {
            return new DocumentWrapper('Error: ' + e.getMessage(), '');
        }
    }

    public class DocumentWrapper {
        @AuraEnabled public String documentURL;
        @AuraEnabled public String codedCaseResponse;

        public DocumentWrapper(String documentURL, String codedCaseResponse) {
            this.documentURL = documentURL;
            this.codedCaseResponse = codedCaseResponse;
        }
    }
    

    @AuraEnabled
    public static String submitCodedCase(String productCode, String requestQuestion, String uri, String docnum, String docid){
        Boolean isSandbox = isSandbox();

        String API_ENDPOINT = Label.MSD_CORE_MIIGS_Endpoint_UAT;
        String API_KEY = Label.MSD_CORE_MIIGS_APIKEY_UAT;

        if(isSandbox == false) {        
            API_ENDPOINT = Label.MSD_CORE_MIIGS_Endpoint_PROD;
            API_KEY = Label.MSD_CORE_MIIGS_APIKEY_PROD;
        }
        
        System.debug('129'+ productCode + requestQuestion);
        String currentUserEmail = UserInfo.getUserEmail();
        Contact details = [SELECT Id, FirstName, LastName, Phone, Email, MailingStreet, MailingPostalCode, MailingState, MailingCity, MailingCountry from Contact where Email =:currentUserEmail LIMIT 1];
        system.debug('132'+ details);
        // Construct the HTTP request
        HttpRequest req = new HttpRequest();
        Http http = new Http();
        
        req.setEndpoint(API_ENDPOINT);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('x-api-key', API_KEY);

        String guid = UUID.randomUUID().toString();

        String requestBody= '{"division": "US", "source_department": "Medical Information",'
            + '"requestid": "'+guid+'", "source_system": "PAYORPORTAL",'
            + '"source_language": "English", "source_type": "MI",'
            + '"data": [{"pir_status_code": "TRANSFERRED",'
            + '"external_req_id": "'+guid+'",'
            + '"contact_party_id": "'+details.Email+'",'
            + '"origin_system": "PAYORPORTAL", "case_language": "English",'
            + '"req_date_utc": "'+DateTime.now()+'",'
            + '"case_source": "PAYORPORTAL",'
            + '"contact_firstname": "'+details.FirstName+'",' 
            + '"contact_lastname": "'+details.LastName+'",'
            + '"contact_degree": "ANP",' 
            + '"question_product_code":"'+productCode+'-US",'
            + '"contact_address_line_1": "'+details.MailingStreet+'",' 
            + '"contact_address_line_2": "",'
            + '"contact_postal": "'+details.MailingPostalCode+'",'
            + '"contact_state": "'+details.MailingState+'",'
            + '"contact_city": "'+details.MailingCity+'",'
            + '"contact_email": "'+details.Email+'",'
            + '"contact_country": "'+details.MailingCountry+'",' 
            + '"contact_phone1": "'+details.Phone+'",'
            + '"contact_company": "MSD",'
            + '"contact_is_payor": "Y",'
            + '"case_handling": "Web",'
            + '"coded_pir_ind": "Y", "outcome": "", "category": "",'
            + '"area_of_interest": "", "reason_for_contact": "",'
            + '"miportalsystemid": "BA0009667",'
            + '"document": [{"docid": "'+docnum+'",'
            + '"version": "", "cover_letter": "'+uri+'",'
            + '"cover_letter_pagecount": "1.0", "outcome_letter": "", "length_of_excursion1": "",'
            + '"temperature_of_excursion1": "", "expiration_date": ""}],'
            + '"question":"'+ requestQuestion +'"}]}';
            
        req.setBody(requestBody);
        System.debug('175 coded'+ requestBody);
        try {
            // Send the HTTP request and capture the response
            HttpResponse res = http.send(req);
            if (res.getStatusCode() == 200 || res.getStatusCode() == 201) {
                return 'Request successful. guid: ' + guid + ' Response: ' + res.getBody();
            } else {
                return 'Error: HTTP  guid: ' + guid + ' ' + res.getStatusCode() + ' - ' + res.getBody();
            }
        } catch (Exception e) {
            return 'Error: ' + e.getMessage();
        }
    }

    @future 
    private static void deleteCoverLetter(String contentDocumentId) {
        delete [SELECT Id FROM ContentDocument WHERE Id =: contentDocumentId];
    }

    private static String formatDateToMMDDYYYY(Date inputDate) {
        if (inputDate == null) {
            return null;
        }

        String month = inputDate.month() < 10 ? '0' + inputDate.month() : String.valueOf(inputDate.month());
        String day = inputDate.day() < 10 ? '0' + inputDate.day() : String.valueOf(inputDate.day());
        String year = String.valueOf(inputDate.year());

        return month + '-' + day + '-' + year;
    }

    public static Boolean isSandbox() {
        List<Organization> orgList = [SELECT IsSandbox FROM Organization LIMIT 1];
        if(orgList.size() > 0) {
            return orgList[0].IsSandbox;
        }
        
        return false;
    }
}