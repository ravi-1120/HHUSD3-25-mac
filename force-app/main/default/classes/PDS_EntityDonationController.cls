/**
* @File Name : PDS_EntityDonationController.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : October 8, 2024
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | October 8, 2024 |   | Initial Version
**/
public without sharing class PDS_EntityDonationController {


    @AuraEnabled(cacheable=true)
    public static String getLoginUrl() {
        String loginUrl ='';
        try {
            MEDs_Pingfed_Config__mdt pingfedDetails = [Select Id,Login_Service_URL__c, Client_Id__c, Redirect_URL__c from MEDs_Pingfed_Config__mdt LIMIt 1];
            if(pingfedDetails != null){
                loginUrl += pingfedDetails.Login_Service_URL__c;
                loginUrl += 'client_id='+pingfedDetails.Client_Id__c;
                loginUrl += '&redirect_uri='+pingfedDetails.Redirect_URL__c;
            }  
        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage());
            //throw new AuraHandledException('An error occurred: ' + e.getMessage());
        }
        return loginUrl.trim();
    }

 @AuraEnabled
    public static MEDs_Pingfed_Config__mdt getPingFedConfig() {
        return [
            SELECT UserInfo_Service_URL__c, Redirect_URL__c, Id, Login_Service_URL__c, Client_Id__c
            FROM MEDs_Pingfed_Config__mdt
            LIMIT 1
        ];
    }
//Form Saving

public class DonationRequestWrapper {
    @AuraEnabled public PDS_Donation_Request__c donationRequest;
    @AuraEnabled public List<Id> productLineItemIds;
    @AuraEnabled public Map<Id, List<Id>> productToLineItemsMap;
    
    public DonationRequestWrapper(PDS_Donation_Request__c donationRequest, List<Id> productLineItemIds, Map<Id, List<Id>> productToLineItemsMap) {
        this.donationRequest = donationRequest;
        this.productLineItemIds = productLineItemIds;
        this.productToLineItemsMap = productToLineItemsMap;
    }
}

@AuraEnabled
public static DonationRequestWrapper submitDonationRequest(String requestString) {
    PDS_Donation_Request__c donationRequest = new PDS_Donation_Request__c();
    List<PDS_Product_Line_Item__c> lineItemsToInsert = new List<PDS_Product_Line_Item__c>();
    List<Id> productLineItemIds = new List<Id>();
    Map<Id, List<Id>> productToLineItemsMap = new Map<Id, List<Id>>();
    DonationRequestWrapper resultWrapper;

    try {
        PDSDonationRequest req = (PDSDonationRequest)JSON.deserialize(requestString, PDSDonationRequest.class);

        Id recordTypeId = getRecordTypeIdByName(req.recordTypeName, 'PDS_Donation_Request__c');

        Id reviewerId = getUserIdByUsername(req.reviewer);
        Id approverId = getUserIdByUsername(req.approver);

        PDS_Donation_Request__c donationObj = new PDS_Donation_Request__c();
        donationObj.RecordTypeId = recordTypeId;
        donationObj.PDS_Donation_Type__c = 'Entity Donation';
        // donationObj.PDS_Donation_Request_Status__c = 'Draft';
        // if (String.isNotBlank(req.donationType)) donationObj.PDS_Donation_Type__c = req.donationType;
        if (String.isNotBlank(req.donationReqId)) donationObj.Id = req.donationReqId;
        if (reviewerId != null) donationObj.PDS_Reviewer__c = reviewerId;
        if (approverId != null) donationObj.PDS_Approver__c = approverId;

        if (String.isNotBlank(req.department)) donationObj.PDS_Sponsoring_Department__c = req.department;
        if (String.isNotBlank(req.contactPerson)) donationObj.PDS_Sponsoring_Department_Contact__c = req.contactPerson;
        if (String.isNotBlank(req.contactPersonEmail)) donationObj.PDS_Contact_Email__c = req.contactPersonEmail;
        if (String.isNotBlank(req.donationRecepient)) donationObj.PDS_Donation_Recepient__c = req.donationRecepient;
        if (String.isNotBlank(req.country)) donationObj.PDS_Country__c = req.country;
        if (String.isNotBlank(req.orgType)) donationObj.PDS_Organization_Type__c = req.orgType;
        if (String.isNotBlank(req.legalApp)) donationObj.PDS_Other_Organization_Type__c = req.otherOrg;
        if (String.isNotBlank(req.comApp)) donationObj.PDS_Region__c = req.region; 
        if (String.isNotBlank(req.purpose)) donationObj.PDS_Product_Donation_Purpose__c = req.purpose;
        if (String.isNotBlank(req.influenceCheck)) {
            donationObj.PDS_Influence_of_Sponsoring_Department__c = req.influenceCheck.equalsIgnoreCase('true');
            // donationObj.PDS_Influence_of_Sponsoring_Department__c = req.influenceCheck.equalsIgnoreCase('Yes') ? true : false;
        }
        if (String.isNotBlank(req.sponsoringDivisionCheckbox)) {
            donationObj.PDS_Product_Handling__c = req.sponsoringDivisionCheckbox.equalsIgnoreCase('true');
            // donationObj.PDS_Influence_of_Sponsoring_Department__c = req.sponsoringDivisionCheckbox.equalsIgnoreCase('Yes') ? true : false;
        }
        if(String.isNotBlank(req.prodHandling)) donationObj.PDS_Objectives__c = req.prodHandling;   //for new field
        if (String.isNotBlank(req.pharmaco)) {
                if (req.pharmaco == 'I acknowledge and understand') {
                    donationObj.PDS_Pharmacovigilance_Concurrence__c = true;
                } else if (req.pharmaco == 'Not Applicable') {
                    donationObj.PDS_Pharmacovigilance_Concurrence__c = false; 
                }
        }
        if (String.isNotBlank(req.dueDiligence)) {
            donationObj.PDS_Due_Diligence__c = req.dueDiligence.equalsIgnoreCase('true');
        }
        if (String.isNotBlank(req.mdApp)) donationObj.PDS_Has_Managing_Director_Approval__c = req.mdApp.equalsIgnoreCase('Yes');
        if (String.isNotBlank(req.mdApprover)) donationObj.PDS_Managing_Director__c = req.mdApprover;
        if (String.isNotBlank(req.legalApp)) donationObj.PDS_Has_Legal_Approval__c = req.legalApp.equalsIgnoreCase('Yes');
        if (String.isNotBlank(req.legalApprover)) donationObj.PDS_Legal_Approver__c = req.legalApprover;
        if (String.isNotBlank(req.comApp)) 
        {donationObj.PDS_Has_Complaince_Approval__c = req.comApp.equalsIgnoreCase('Yes');}
        if (String.isNotBlank(req.compliance)) donationObj.PDS_Complaince_Approver__c = req.compliance;
        if (String.isNotBlank(req.allApprovers)) {
            donationObj.PDS_Is_Approvals_Completed__c = req.allApprovers.equalsIgnoreCase('Yes');
        }
        if (String.isNotBlank(req.comments)) donationObj.PDS_Comments__c = req.comments;
        if (String.isNotBlank(req.regionalManager)) donationObj.PDS_Regional_Manager_Name__c = req.regionalManager;
        if (String.isNotBlank(req.regionalManagerEmail)) donationObj.PDS_Regional_Manager_Email__c = req.regionalManagerEmail;
        if (req.userDetails != null) {
            if (String.isNotBlank(req.userDetails.userEmail)) {
                donationObj.PDS_Requestor_Email__c = req.userDetails.userEmail;
            }
            if (String.isNotBlank(req.userDetails.userName)) {
                donationObj.PDS_Requestor_Name__c = req.userDetails.userName;
            }
        }

        // Insert the record
        upsert donationObj;


        if (donationObj.Id != null && req.productLineItems != null && !req.productLineItems.isEmpty()) {
            Id recordTypeIdLineItem = getRecordTypeIdByName('EDP', 'PDS_Product_Line_Item__c');
            System.debug('Entered Product Line Items: ');
            for (PDSDonationRequest.ProductLineItem item : req.productLineItems) {
                    System.debug('Entered Product Line Items1: ');
                    PDS_Product_Line_Item__c lineItem = new PDS_Product_Line_Item__c(
                            RecordTypeId = recordTypeIdLineItem,
                            PDS_Donation_Request__c = donationObj.Id,
                            PDS_Product_Name__c = item.name,
                            // PDS_Product_SIze__c = item.size,
                            PDS_Market_Value__c = Decimal.valueOf(item.marketValue),
                            PDS_Quantity__c = Integer.valueOf(item.quantity) 
                        );
                    if (String.isNotBlank(item.expirationDate))lineItem.PDS_Expiration_Date__c = Date.valueOf(item.expirationDate);
                    if (String.isNotBlank(item.size))lineItem.PDS_Product_SIze__c = item.size;
                    if (String.isNotBlank(item.lineItemId)) lineItem.Id = item.lineItemId;
                    lineItemsToInsert.add(lineItem);
            }
            try {
                upsert lineItemsToInsert;
            } catch (DmlException e) {
                System.debug('Error upserting line items: ' + e.getMessage());
            }
        }

            donationRequest = [SELECT Id, Name,(Select Id,Name from Product_Line_Items__r) FROM PDS_Donation_Request__c WHERE Id = :donationObj.id LIMIT 1];

            // // Attach documents if provided
            String currentYear = String.valueOf(System.today().year());
            String authNumber = donationRequest.Name;

            Map<String, String> fileMappings = new Map<String, String>{
                'mdFile'           => currentYear + ' ' + authNumber + ' (MD Approval)',
                'uploadLegal'      => currentYear + ' ' + authNumber + ' (Legal Approval)',
                'uploadCompliance' => currentYear + ' ' + authNumber + ' (Compliance Approval)',
                'uploadOtherFile'  => currentYear + ' ' + authNumber + ' (Other Project File)'
            };

            List<Map<String, String>> documents = new List<Map<String, String>>();

            for (String key : fileMappings.keySet()) {
                String fileValue = null;
                String fileName = null;

                // Explicitly reference the fields instead of using get()
                if (key == 'mdFile') {
                    fileValue = req.mdFile;
                    fileName = req.mdFilename;
                } else if (key == 'uploadLegal') {
                    fileValue = req.uploadLegal;
                    fileName = req.uploadLegalname;
                } else if (key == 'uploadCompliance') {
                    fileValue = req.uploadCompliance;
                    fileName = req.uploadCompliancename;
                } else if (key == 'uploadOtherFile') {
                    fileValue = req.uploadOtherFile;
                    fileName = req.uploadOtherFilename;
                }

                if (String.isNotBlank(fileValue)) {
                    documents.add(new Map<String, String>{
                        'fileContent' => fileValue,
                        'fileName'    => fileName,
                        'fileLabel'   => fileMappings.get(key)
                    });
                }
            }

            if (!documents.isEmpty()) {
                PDS_Utility.attachRecordListOfDocuments(donationObj.id, documents);
            }


            // Need to check end
        productLineItemIds = new List<Id>();
        productToLineItemsMap = new Map<Id, List<Id>>();
        resultWrapper = new DonationRequestWrapper(donationRequest, productLineItemIds, productToLineItemsMap);
        
        // Publish platform event after upsert
        if (donationObj.Id != null) {
            PDS_Donation_Requests__e platformEvent = new PDS_Donation_Requests__e(
                PDS_Donation_Request_Id__c = donationObj.Id
            );

            Database.SaveResult result = EventBus.publish(platformEvent);

            if (!result.isSuccess()) {
                for (Database.Error err : result.getErrors()) {
                    System.debug('Error publishing PDS_Donation_Requests__e event: ' + err.getMessage());
                }
            }
        }
        
    } catch (Exception e) {
        System.debug('Error during donation request submission: ' + e.getMessage());
        System.debug('Stack Trace: ' + e.getStackTraceString());
    }

    return resultWrapper;
}

    private static Id getUserIdByUsername(String username) {
        Id userId;
        try {
            User user = [SELECT Id FROM User WHERE Username = :username LIMIT 1];
            if (user != null) {
                userId = user.Id;
            }
        } catch (Exception e) {
            System.debug('Error retrieving User Id: ' + e.getMessage());
        }
        return userId;
    }

    public static Date parseDate(String dateString) {
        if (dateString != null && dateString.contains('-')) {
            List<String> dateParts = dateString.split('-');
            if (dateParts.size() == 3) {
                return Date.newInstance(Integer.valueOf(dateParts[0]), Integer.valueOf(dateParts[1]), Integer.valueOf(dateParts[2]));
            }
        }
        return null;
    }
    private static Id getRecordTypeIdByName(String recordTypeName, String objectApiName) {
        Id recordTypeId;
        try {
            RecordType rt = [SELECT Id FROM RecordType WHERE SObjectType = :objectApiName AND Name = :recordTypeName LIMIT 1];
            if (rt != null) {
                recordTypeId = rt.Id;
            }
        } catch (Exception e) {
            System.debug('Error retrieving Record Type Id: ' + e.getMessage());
        }
        return recordTypeId;
    } 
    
    @AuraEnabled(cacheable=true)
    public static List<Entity__mdt> fetchMetadataByRegion(String region) {
        if (String.isBlank(region)) {
            throw new AuraHandledException('Region parameter is required.');
        }

        try {
            // Query the custom metadata for records matching the provided region
            List<Entity__mdt> metadataRecords = [
                SELECT Regional_Manager_Name__c, Regional_Manager_Email__c, Id,DeveloperName,MasterLabel
                FROM Entity__mdt
                WHERE MasterLabel = :region
            ];
            
            return metadataRecords;
        } catch (Exception e) {
            // Handle and log the error
            System.debug('Error fetching custom metadata: ' + e.getMessage());
            //throw new AuraHandledException('An error occurred while fetching the records. Please try again.');
            return new List<Entity__mdt>();
        }
    }




}