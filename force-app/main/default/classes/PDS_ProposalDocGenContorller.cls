/**
* @File Name : PDS_ProposalDocGenContorller.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : August 3, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | August 3, 2025 |   | Initial Version
**/
public with sharing class PDS_ProposalDocGenContorller {

    
    @InvocableMethod(label = 'Generate Documents for Proposal Record'
                     description = 'Generate excel document of all the related prodcuts')
    public static void generatePDF(List < DocumentProperties > proposals) {
        try {
            DocumentProperties proposal = proposals[0];
            
            List < ContentVersion > contentVersionsToInsert = new List < ContentVersion > ();
            List < ContentDocumentLink > contentDocumentLinksToInsert = new List < ContentDocumentLink > ();
            List < String > vfPageNames;
            
            PDS_Proposal__c  proposalrec = [SELECT Id, Name FROM PDS_Proposal__c WHERE Id =: proposal.recordId];
            
            if (proposalrec != null) {

                //Names of the docs to be generated            
                if (proposal.docNames.contains(',')) {
                    vfPageNames = proposal.docNames.split(',');
                } else {
                    vfPageNames = new List < String > {
                        proposal.docNames
                    };
                }
                
                // DocTypes are used to define the type and Title of the document
                List < String > docTypes;
                if (proposal.docType.contains(',')) {
                    docTypes = proposal.docType.split(',');
                } else {
                    docTypes = new List < String > {
                        proposal.docType
                    };
                }
                
                // Generate Documents from VF Pages
                for (Integer i = 0; i < vfPageNames.size(); i++) {
					String documentTitle = '';
                    String docType = (i < docTypes.size()) ? docTypes[i].trim() : '';

                    if (docType != null && docType.contains('(Proposal)')) {
                        documentTitle += ' ' + docType + '.xls';
                    } else if (docType != null) {
                        documentTitle += ' ' + docType + '.pdf';
                    } else {
                        documentTitle += ' ';
                    }
                    
                    PageReference pageRef = new PageReference('/apex/' + vfPageNames[i]);
                    pageRef.getParameters().put('id', proposal.recordId);
                    Blob documentBlob = docType.contains('(Proposal)') ? pageRef.getContent() : pageRef.getContentAsPDF();
                    System.debug('documentBlob' +documentBlob);
                    // Create ContentVersion
                    ContentVersion contentVersion = new ContentVersion();
                    contentVersion.VersionData = documentBlob;
                    contentVersion.Title = documentTitle;
                    contentVersion.PathOnClient = documentTitle;
                    contentVersionsToInsert.add(contentVersion);
                }
            }
            
            PDS_ProposalDocGenContorller.deleteExistingDocs(proposal.recordId, proposal.docType);
            if (!contentVersionsToInsert.isEmpty()) {
                insert contentVersionsToInsert;
            }
            List<ContentDocument> contentDocuments = [SELECT Id, LatestPublishedVersionId FROM ContentDocument WHERE LatestPublishedVersionId IN :contentVersionsToInsert];
            for (ContentDocument contentDocument: contentDocuments) {
                ContentDocumentLink contentDocumentLink = new ContentDocumentLink();
                contentDocumentLink.ContentDocumentId = contentDocument.Id;
                contentDocumentLink.LinkedEntityId = proposalrec.Id;
                contentDocumentLink.Visibility = 'AllUsers';
                contentDocumentLinksToInsert.add(contentDocumentLink);
            }
            insert contentDocumentLinksToInsert;
       
        } catch (Exception e) {
            System.debug('Error occurred: ' + e.getMessage());
        }
    }
    
    public static void deleteExistingDocs(String recordId, String docType){
        Set<Id> contentDocumentIdsToDelete = new Set<Id>();
        Set<Id> contentDocumentLinkIdsToDelete = new Set<Id>();
        
        List<String> multiDocs = new List<String>();
        if (docType.contains(',')) {
            for (String title : docType.split(',')) {
                String extractedValue = title.substringBetween('(', ')');
                multiDocs.add('ContentDocument.Title LIKE \'%(' + extractedValue.trim() + ')%\'');
            }
        } else {
            String extractedValue = docType.substringBetween('(', ')');
            multiDocs.add('ContentDocument.Title LIKE \'%(' + extractedValue.trim() + ')%\'');
        }
        
        String query = 'SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = \'' + recordId + '\' AND (' + String.join(multiDocs, ' OR ') + ')';
        
        List<ContentDocumentLink> contentDocumentLinks = Database.query(query);
        for (ContentDocumentLink cdl : contentDocumentLinks) {
            contentDocumentIdsToDelete.add(cdl.ContentDocumentId);
            contentDocumentLinkIdsToDelete.add(cdl.Id);
        }
        
        System.debug('Content Docs ' + contentDocumentIdsToDelete.size());
        System.debug('ContentLink Docs ' + contentDocumentLinkIdsToDelete.size());
        
        // Delete associated ContentDocumentLinks
        if (!contentDocumentLinkIdsToDelete.isEmpty()) {
            delete [SELECT Id FROM ContentDocumentLink WHERE Id IN :contentDocumentLinkIdsToDelete];
        }
        
        // Delete associated ContentDocuments, which will automatically delete associated ContentVersions
        if (!contentDocumentIdsToDelete.isEmpty()) {
            delete [SELECT Id FROM ContentDocument WHERE Id IN :contentDocumentIdsToDelete];
        }
    }

    public class DocumentProperties {
        @InvocableVariable(label = 'Record Id'
                           description = 'The Id of the record to attach the document to'
                           required = true)
        public String recordId;
        @InvocableVariable(label = 'Document Names'
                           description = 'Names of the documents to be generated'
                           required = true)
        public String docNames;
        @InvocableVariable(label = 'Document Type'
                           description = 'Type of the document generated'
                           required = true)
        public String docType;   
    }


    public PDS_Proposal__c proposal{get;set;}
    public String proposalId{get;set;}
    public List<PDS_Related_Product__c> relatedprods { get;set; }

    public PDS_ProposalDocGenContorller(){
        proposalId = ApexPages.currentPage().getParameters().get('id');
        if(proposalId!=null && String.isNotBlank(proposalId)) {
            proposal = [Select Id,Name from PDS_Proposal__c where Id =:proposalId];
            relatedprods = [SELECT Id,PDS_Available_Quantity__c,PDS_Batch_Number__c,PDS_Expiration_Date__c,PDS_NDC_Number__c,PDS_Product__r.Name,PDS_Proposal__c,PDS_SAP_Code__c FROM PDS_Related_Product__c WHERE PDS_Proposal__c = :proposal.Id ORDER BY PDS_Product__r.Name];
        }
    }
}