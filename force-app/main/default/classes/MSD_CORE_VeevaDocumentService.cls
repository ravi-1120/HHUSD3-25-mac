public with sharing class MSD_CORE_VeevaDocumentService {

    private static final String QUERY_ENDPOINT = '/api/v24.2/query'; // Veeva document query API endpoint

    // Method to query Veeva documents using the sessionId
    @future(callout=true)
    public static void getVeevaDocuments() {
        String sessionId = MSD_CORE_VeevaBasicAuthService.authenticateWithVeeva();
        
        List<MSD_CORE_Veeva_MedComms_Config__mdt> medcommsConfig = [SELECT Id, MSD_CORE_MedComms_Domain__c, MSD_CORE_Query__c
                                                                    FROM MSD_CORE_Veeva_MedComms_Config__mdt 
                                                                    LIMIT 1];
        
        try {
            // Prepare the HTTP request
            HttpRequest req = new HttpRequest();
            req.setEndpoint(medcommsConfig[0].MSD_CORE_MedComms_Domain__c + QUERY_ENDPOINT);
            req.setMethod('POST');
            
            // Set headers including the sessionId for Authorization
            req.setHeader('Authorization', 'Bearer ' + sessionId); // Use session ID as bearer token
            req.setHeader('X-VaultAPI-DescribeQuery', 'true');
            req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
            req.setHeader('Accept', 'application/json');

            // Set the body with the SOQL-like query
            String query = 'q=' + EncodingUtil.urlEncode(medcommsConfig[0].MSD_CORE_Query__c, 'UTF-8');
            req.setBody(query);

            // Send the HTTP request
            Http http = new Http();
            HttpResponse res = http.send(req);

            // Check the response status and handle the response
            if (res.getStatusCode() == 200) {
                // Parse and handle the response
                Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                
                // Handle the document data from responseMap
                List<Object> documents = (List<Object>) responseMap.get('data');
                List<DocumentWrapper> documentWrapperList = new List<DocumentWrapper>();
                Set<String> documentIds = new Set<String>();
                
                for (Object doc : documents) {
                    Map<String, Object> dataMap = (Map<String, Object>) doc;
                    
                    DocumentWrapper document = new DocumentWrapper( (String) dataMap.get('document_number__v'),  
                                                                    ((Integer) dataMap.get('id'))+'',
                                                                    (String) dataMap.get('name__v'),
                                                                    (String) dataMap.get('title__v'));
                                                                    
                    documentIds.add((String) dataMap.get('document_number__v'));
                    documentWrapperList.add(document);
                }
                
                if(documentIds.size() > 0) {
                    List<MSD_CORE_Disease_Information__c> diseaseInfoList = [SELECT Id FROM MSD_CORE_Disease_Information__c WHERE MSD_CORE_Document_Id__c NOT IN : documentIds];
                    
                    if(diseaseInfoList.size() > 0) {
                        delete diseaseInfoList;
                    }
                }
                
                System.enqueueJob(new MSD_CORE_VeevaDocumentQueueable(documentWrapperList));
            } else {
                // Handle error responses
                System.debug('Failed to query documents. Response: ' + res.getBody());
                throw new DocumentQueryException('Failed to query documents. Status Code: ' + res.getStatusCode());
            }
        } catch (Exception ex) {
            System.debug('Exception while querying documents: ' + ex.getMessage());
            //throw new DocumentQueryException('Error while querying documents: ' + ex.getMessage());
        }
    }

    // Custom exception for document query errors
    public class DocumentQueryException extends Exception {}

    // Method to get document content via API call
    public static void fetchDocumentContent(DocumentWrapper document) {
        String sessionId = MSD_CORE_VeevaBasicAuthService.authenticateWithVeeva();
        
        List<MSD_CORE_Veeva_MedComms_Config__mdt> medcommsConfig = [SELECT Id, MSD_CORE_MedComms_Domain__c, MSD_CORE_Query__c
                                                                    FROM MSD_CORE_Veeva_MedComms_Config__mdt 
                                                                    LIMIT 1];
                                                                    
        try {
            // Call Veeva API to retrieve document content
            HttpRequest req = new HttpRequest();
            req.setEndpoint(medcommsConfig[0].MSD_CORE_MedComms_Domain__c + '/api/v24.2/objects/documents/' + document.id + '/versions/1/0/renditions/viewable_rendition__v');
            req.setMethod('GET');
            req.setHeader('Authorization', 'Bearer ' + sessionId);
            req.setHeader('Accept', 'application/json');
            
            Http http = new Http();
            HttpResponse res = http.send(req);
            
            if (res.getStatusCode() == 200) {
                MSD_CORE_Disease_Information__c record = new MSD_CORE_Disease_Information__c(Name = document.name,
                                                                                             MSD_CORE_Disease_Information_Title__c = document.title,
                                                                                             MSD_CORE_Document_Id__c = document.documentNumber,
                                                                                             MSD_CORE_Resource_Type__c = 'PDF');
                
                upsert record MSD_CORE_Document_Id__c;
                
                insertFile(document.name + '.pdf', res.getBodyAsBlob(), record.Id);
            } else {
                // Handle error responses
                System.debug('Failed to fetch document content for document ID: ' + document.id);
            }
        } catch (Exception ex) {
            System.debug('Exception while fetching document content: ' + ex.getMessage());
        }
    }
    
    public static void insertFile(String fileName, Blob fileBody, String parentId) {
        // Fetch all ContentDocumentLink records associated with the provided record ID
        List<ContentDocumentLink> links = [
            SELECT Id, ContentDocumentId 
            FROM ContentDocumentLink 
            WHERE LinkedEntityId = :parentId
        ];

        // Collect ContentDocument IDs to delete the documents
        Set<Id> contentDocIds = new Set<Id>();
        for (ContentDocumentLink link : links) {
            contentDocIds.add(link.ContentDocumentId);
        }

        // Delete ContentDocumentLink records to remove the link between record and file
        delete links;

        // Delete the ContentDocument records to delete the actual files
        List<ContentDocument> docs = [SELECT Id FROM ContentDocument WHERE Id IN :contentDocIds];
        delete docs;
        
        ContentVersion contentVersion = new ContentVersion();
        contentVersion.Title = fileName;
        contentVersion.VersionData = fileBody;
        contentVersion.PathOnClient = '/' + fileName;
        contentVersion.FirstPublishLocationId = parentId;

        insert contentVersion;
    }
    
    public class DocumentWrapper {
        public String documentNumber {get; set;}
        public String id {get; set;}
        public String name {get; set;}
        public String title {get; set;}
        
        // Constructor
        public DocumentWrapper(String documentNumber, String documentId, String name, String title) {
            this.documentNumber = documentNumber;
            this.id = documentId;
            this.name = name;
            this.title = title;
        }
    }
}