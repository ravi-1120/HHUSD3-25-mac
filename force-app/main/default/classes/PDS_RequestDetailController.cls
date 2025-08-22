public without sharing class PDS_RequestDetailController {
    
    @AuraEnabled
    public static PDS_Donation_Request__c getdonationreqdetails(String requestid){
        try {
            PDS_Donation_Request__c reqdata = [SELECT ID, Name,PDS_Additional_Information__c,PDS_Applicant_Institution__c,PDS_Applicant_Name__c,
                                               PDS_Application_Number__c,PDS_Approval_Date__c,PDS_Customer_Order_Number__c,PDS_Destination__c,
                                               PDS_Donation_Request_Date__c,PDS_Donation_Request_Status__c,PDS_Donation_Type__c,PDS_Donee__r.Name,PDS_Donee__r.Formatted_Name_vod__c,
                                               PDS_Forwarding_Agent__c,PDS_Indication__c,PDS_Minimum_Expiration_Dating__c,PDS_Packing_List_Received_Date__c,
                                               PDS_PO_Number__c,PDS_Quantity_Shipped__c,PDS_Request_Resolution__c,PDS_Request_Submit_Date__c,PDS_Open_For_ReAllocation__c,
                                               PDS_Tax_Doc_Received_Date__c,PDS_Tax_Report_Inclusion__c,PDS_U_S_Invoice_Number__c,RecordType.Name,PDS_Proposal__r.Name,PDS_Shipping_Status__c,
                                               (Select Id,Name,PDS_Additional_Information__c,PDS_Country__c,PDS_Local_Partner__c,
                                                PDS_Product__r.Name,PDS_Product__r.PDS_SAP_Code__c,PDS_Quantity_Approved__c,PDS_Quantity_Requested__c,PDS_Quantity_Shipped__c,
                                                PDS_Quantity_Unit__c,PDS_Ship_Date__c,PDS_Shipping_Status__c,PDS_Tablets_Requested__c,PDS_Batch_Number__c,PDS_Expiration_Date__c,PDS_Original_Requested_Quantity__c,
                                                PDS_Total_Market_Value__c,PDS_Total_SIC__c,PDS_Treatments_Approved__c,PDS_Treatments_Delivered__c,PDS_Product__r.PDS_Cold_Chain__c,PDS_Product__r.PDS_NDC_Number__c
                                                from Product_Line_Items__r WHERE PDS_Shipping_Status__c != 'Cancelled'),PDS_Final_Recipient__r.PDS_First_Name__c,PDS_Final_Recipient__r.PDS_Address_2__c,
                                                PDS_Final_Recipient__r.PDS_Address_3__c,PDS_Final_Recipient__r.PDS_Email__c,PDS_Final_Recipient__r.PDS_Email_Address_2__c,PDS_Final_Recipient__r.PDS_Email_Address_3__c,
                                                PDS_Final_Recipient__r.PDS_Email_Address_4__c,PDS_Final_Recipient__r.PDS_Fax_Number__c,PDS_Final_Recipient__r.PDS_Organization__c,PDS_Final_Recipient__r.PDS_Phone__c,
                                                PDS_Final_Recipient__r.PDS_Phone_2__c,PDS_Final_Recipient__r.PDS_Shipping_City__c,PDS_Final_Recipient__r.PDS_Shipping_Country__c,
                                                PDS_Final_Recipient__r.PDS_Shipping_Postal_Code__c,PDS_Final_Recipient__r.PDS_Shipping_State__c,PDS_Final_Recipient__r.PDS_Shipping_Street__c,
                                                PDS_Final_Recipient__r.PDS_Unit__c,PDS_Consignee__r.PDS_First_Name__c,PDS_Consignee__r.PDS_Address_2__c,
                                                PDS_Consignee__r.PDS_Address_3__c,PDS_Consignee__r.PDS_Email__c,PDS_Consignee__r.PDS_Email_Address_2__c,PDS_Consignee__r.PDS_Email_Address_3__c,
                                                PDS_Consignee__r.PDS_Email_Address_4__c,PDS_Consignee__r.PDS_Fax_Number__c,PDS_Consignee__r.PDS_Organization__c,PDS_Consignee__r.PDS_Phone__c,
                                                PDS_Consignee__r.PDS_Phone_2__c,PDS_Consignee__r.PDS_Shipping_City__c,PDS_Consignee__r.PDS_Shipping_Country__c,
                                                PDS_Consignee__r.PDS_Shipping_Postal_Code__c,PDS_Consignee__r.PDS_Shipping_State__c,PDS_Consignee__r.PDS_Shipping_Street__c,
                                                PDS_Consignee__r.PDS_Unit__c,PDS_Ship_Notify__r.PDS_First_Name__c,PDS_Ship_Notify__r.PDS_Address_2__c,
                                                PDS_Ship_Notify__r.PDS_Address_3__c,PDS_Ship_Notify__r.PDS_Email__c,PDS_Ship_Notify__r.PDS_Email_Address_2__c,PDS_Ship_Notify__r.PDS_Email_Address_3__c,
                                                PDS_Ship_Notify__r.PDS_Email_Address_4__c,PDS_Ship_Notify__r.PDS_Fax_Number__c,PDS_Ship_Notify__r.PDS_Organization__c,PDS_Ship_Notify__r.PDS_Phone__c,
                                                PDS_Ship_Notify__r.PDS_Phone_2__c,PDS_Ship_Notify__r.PDS_Shipping_City__c,PDS_Ship_Notify__r.PDS_Shipping_Country__c,
                                                PDS_Ship_Notify__r.PDS_Shipping_Postal_Code__c,PDS_Ship_Notify__r.PDS_Shipping_State__c,PDS_Ship_Notify__r.PDS_Shipping_Street__c,
                                                PDS_Ship_Notify__r.PDS_Unit__c,PDS_Total_Donation_Value__c,PDS_Total_Approved_Value__c
                                                FROM PDS_Donation_Request__c WHERE ID =: requestid];
        if (reqdata.PDS_Indication__c != null) {
            reqdata.PDS_Indication__c = translatePicklistValue('PDS_Donation_Request__c', 'PDS_Indication__c', reqdata.PDS_Indication__c);
        }
            System.debug(LoggingLevel.WARN,'reqdata' +reqdata);

            return reqdata;
        } catch (Exception e) { System.debug(LoggingLevel.WARN, 'error ===> '+ e.getMessage()); return null;}
    }

    public static String translatePicklistValue(String objectApiName, String fieldApiName, String value) {
        try {
            List<Map<String, String>> picklistValues = PDS_Utility.getPicklistValues(objectApiName, fieldApiName);
            for (Map<String, String> entry : picklistValues) {
                if (entry.get('value') != null && entry.get('value').equals(value)) {
                    return entry.get('label');
                }
            }
        } catch (Exception e) {
            System.debug(LoggingLevel.WARN, 'Error translating picklist value: ' + e.getMessage());
        }
        return value;
    }
    @AuraEnabled
    public static Map<String, Object> getContentDocuments(String requestId) {
        Map<String, Object> fileDataMap = new Map<String, Object>();
        try {
            Set<Id> contentDocumentIds = new Set<Id>();
            for (ContentDocumentLink link : [SELECT ContentDocumentId
                                            FROM ContentDocumentLink
                                            WHERE LinkedEntityId = :requestId]) {
                contentDocumentIds.add(link.ContentDocumentId);
            }

            Map<Id, String> contentDocumentTitles = new Map<Id, String>();
            Map<Id, String> contentDocumentFileTypes = new Map<Id, String>();
            Map<Id, String> contentDocumentFileExtensions = new Map<Id, String>();

            for (ContentDocument doc : [SELECT Id, Title, FileType,FileExtension
                                        FROM ContentDocument
                                        WHERE Id IN :contentDocumentIds
                                        AND (Title LIKE '%Application%' OR Title LIKE '%Approval Letter%' OR Title LIKE '%Proposal%' OR Title LIKE '%Delivery receipt%' OR Title LIKE '%Tax receipt%')]) {
                contentDocumentTitles.put(doc.Id, doc.Title);
                contentDocumentFileTypes.put(doc.Id, doc.FileType);
                contentDocumentFileExtensions.put(doc.Id, doc.FileExtension);

            }

            for (ContentVersion version : [SELECT ContentDocumentId, VersionData
                                        FROM ContentVersion
                                        WHERE ContentDocumentId IN :contentDocumentIds]) {
                String fileName = contentDocumentTitles.get(version.ContentDocumentId);
                if (fileName != null) {
                    String versionData = 'data:application/octet-stream;base64,' + EncodingUtil.base64Encode(version.VersionData);
                    String fileType = contentDocumentFileTypes.get(version.ContentDocumentId);
                    String fileExtension = contentDocumentFileExtensions.get(version.ContentDocumentId);
                    Map<String, String> fileDetails = new Map<String, String>();
                    fileDetails.put('fileData', versionData);
                    fileDetails.put('fileType', fileType);
                    fileDetails.put('fileExtension', fileExtension);
                    fileDataMap.put(fileName, fileDetails);
                }
            }
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error: ' + e.getMessage());
        }
        return fileDataMap;
    }


    @AuraEnabled
    public static string cancelRequest(String requestid){
        String returnvalue = '';
        try {
            PDS_Donation_Request__c req = [SELECT ID, Name,PDS_Request_Resolution__c, PDS_Donation_Request_Status__c,PDS_Shipping_Status__c FROM PDS_Donation_Request__c WHERE ID =: requestid];
            System.debug(LoggingLevel.WARN,'before req : '+req.PDS_Donation_Request_Status__c);
            req.PDS_Request_Resolution__c = 'Canceled';
            req.PDS_Donation_Request_Status__c = 'Closed';
            // req.PDS_Shipping_Status__c = 'Pending';
            System.debug(LoggingLevel.WARN,'after req:'+req.PDS_Donation_Request_Status__c);
            update req;
            returnvalue = 'Request Cancelled';
        } catch (Exception e) { returnvalue = e.getMessage();} 
        return returnvalue;
    }
    
    @AuraEnabled
    public static void updateRecordStatus(Id recordId) {
        try {
            PDS_Donation_Request__c req = [SELECT ID, Name,PDS_Request_Resolution__c, PDS_Donation_Request_Status__c,PDS_Shipping_Status__c FROM PDS_Donation_Request__c WHERE ID =: recordId];
            req.PDS_Shipping_Status__c = 'Delivered';
            req.PDS_Next_Email_Date__c = System.now();
            update req;
        } catch (Exception e) {
            throw new AuraHandledException('Error updating record: ' + e.getMessage());
        }
    }

    // @AuraEnabled
    // public static String submitDeliveryDocuments(Map<String, Object> donationReqDocuments) {
    //     List<String> resultMessages = new List<String>();
    //     String reqId = '';

    //     try {
    //         reqId = String.valueOf(donationReqDocuments.get('id'));
    //         String doneName = String.valueOf(donationReqDocuments.get('doneName'));
    //         String authNum = String.valueOf(donationReqDocuments.get('authorizationNumber'));

    //         // Get existing counts before processing
    //         Long deliveryReceiptCount = 0;
    //         Long taxLetterCount = 0;

    //         List<AggregateResult> agrResult = [
    //             SELECT count(Id) cnt 
    //             FROM ContentDocumentLink 
    //             WHERE LinkedEntityId = :reqId AND ContentDocument.Title LIKE '%Delivery receipt%'
    //         ];
    //         if (!agrResult.isEmpty() && agrResult[0].get('cnt') != null) {
    //             deliveryReceiptCount = (Long)agrResult[0].get('cnt');
    //         }

    //         agrResult = [
    //             SELECT count(Id) cnt 
    //             FROM ContentDocumentLink 
    //             WHERE LinkedEntityId = :reqId AND ContentDocument.Title LIKE '%Tax receipt%'
    //         ];
    //         if (!agrResult.isEmpty() && agrResult[0].get('cnt') != null) {
    //             taxLetterCount = (Long)agrResult[0].get('cnt');
    //         }

    //         // Process both file types: deliveryReceipts and taxLetters
    //         List<String> docTypes = new List<String>{'deliveryReceipts', 'taxLetters'};
    //         for (String docKey : docTypes) {
    //             Object filesObj = donationReqDocuments.get(docKey);
    //             if (filesObj != null) {
    //                 List<Map<String, String>> filesToAttach = new List<Map<String, String>>();
    //                 List<Object> rawList = (List<Object>) filesObj;

    //                 Integer batchIndex = 0;
    //                 Long baseCount = (docKey == 'deliveryReceipts') ? deliveryReceiptCount : taxLetterCount;
    //                 String docType = (docKey == 'deliveryReceipts') ? 'deliveryReceipt' : 'taxLetter';

    //                 for (Object item : rawList) {
    //                     if (item instanceof Map<Object, Object>) {
    //                         Map<Object, Object> rawMap = (Map<Object, Object>) item;
    //                         Map<String, String> fileToAttach = new Map<String, String>();

    //                         for (Object key : rawMap.keySet()) {
    //                             fileToAttach.put(String.valueOf(key), String.valueOf(rawMap.get(key)));
    //                         }

    //                         String fileType = String.valueOf(rawMap.get('fileType'));
    //                         if (fileType != null) {
    //                             fileType = fileType.trim();
    //                             if (fileType.startsWith('.')) {
    //                                 fileType = fileType.substring(1);
    //                             }
    //                         } else {
    //                             fileType = '';
    //                         }

    //                         String baseFileName = getDocumentNameWithCount(reqId, authNum, doneName, docType, baseCount + batchIndex);
    //                         String finalFileName = baseFileName;

    //                         if (fileType != '' && !baseFileName.toLowerCase().endsWith('.' + fileType.toLowerCase())) {
    //                             finalFileName += '.' + fileType.toLowerCase();
    //                         }

    //                         fileToAttach.put('fileTitle', finalFileName);

    //                         filesToAttach.add(fileToAttach);
    //                         batchIndex++;
    //                     }
    //                 }

    //                 List<PDS_Utility.FileAttachmentResult> attachResults = PDS_Utility.attachMultipleRecordDocuments(reqId, filesToAttach);

    //                 for (PDS_Utility.FileAttachmentResult res : attachResults) {
    //                     String label = (docKey == 'deliveryReceipts') ? 'Delivery Receipt: ' : 'Tax Letter: ';
    //                     resultMessages.add(label + (res.fileName != null ? res.fileName : '') + ' - ' + res.status + ': ' + res.message);
    //                 }
    //             }
    //         }

    //         updateDonationRequestCheckboxAsync(reqId);

    //         return String.join(resultMessages, '\n');
    //     } catch (Exception e) {
    //         System.debug('Exception: ' + e.getMessage());
    //         System.debug('Stack Trace: ' + e.getStackTraceString());
    //         throw new AuraHandledException('Error submitting documents: ' + e.getMessage());
    //     }
    // }
@AuraEnabled
public static String submitDeliveryDocuments(Map<String, Object> donationReqDocuments) {
    List<String> resultMessages = new List<String>();
    String reqId = '';

    try {
        reqId = String.valueOf(donationReqDocuments.get('id'));
        String doneName = String.valueOf(donationReqDocuments.get('doneName'));
        String authNum = String.valueOf(donationReqDocuments.get('authorizationNumber'));

        // Get existing counts
        Long deliveryReceiptCount = 0;
        Long taxLetterCount = 0;

        List<AggregateResult> agrResult = [
            SELECT count(Id) cnt 
            FROM ContentDocumentLink 
            WHERE LinkedEntityId = :reqId AND ContentDocument.Title LIKE '%Delivery receipt%'
        ];
        if (!agrResult.isEmpty() && agrResult[0].get('cnt') != null) {
            deliveryReceiptCount = (Long)agrResult[0].get('cnt');
        }

        agrResult = [
            SELECT count(Id) cnt 
            FROM ContentDocumentLink 
            WHERE LinkedEntityId = :reqId AND ContentDocument.Title LIKE '%Tax receipt%'
        ];
        if (!agrResult.isEmpty() && agrResult[0].get('cnt') != null) {
            taxLetterCount = (Long)agrResult[0].get('cnt');
        }

        List<String> docTypes = new List<String>{'deliveryReceipts', 'taxLetters'};
        Integer safeBatchSize = 5;

        for (String docKey : docTypes) {
            Object filesObj = donationReqDocuments.get(docKey);
            if (filesObj != null) {
                List<Map<String, String>> filesToAttach = new List<Map<String, String>>();
                List<Object> rawList = (List<Object>) filesObj;

                Integer batchIndex = 0;
                Long baseCount = (docKey == 'deliveryReceipts') ? deliveryReceiptCount : taxLetterCount;
                String docType = (docKey == 'deliveryReceipts') ? 'deliveryReceipt' : 'taxLetter';

                for (Object item : rawList) {
                    if (item instanceof Map<Object, Object>) {
                        Map<Object, Object> rawMap = (Map<Object, Object>) item;
                        Map<String, String> fileToAttach = new Map<String, String>();

                        for (Object key : rawMap.keySet()) {
                            fileToAttach.put(String.valueOf(key), String.valueOf(rawMap.get(key)));
                        }

                        String fileType = String.valueOf(rawMap.get('fileType'));
                        if (fileType != null && fileType.startsWith('.')) {
                            fileType = fileType.substring(1);
                        }

                        String baseFileName = getDocumentNameWithCount(reqId, authNum, doneName, docType, baseCount + batchIndex);
                        String finalFileName = baseFileName;
                        if (fileType != null && fileType != '' && !baseFileName.toLowerCase().endsWith('.' + fileType.toLowerCase())) {
                            finalFileName += '.' + fileType.toLowerCase();
                        }

                        fileToAttach.put('fileTitle', finalFileName);
                        filesToAttach.add(fileToAttach);
                        batchIndex++;
                    }
                }

                Integer totalFiles = filesToAttach.size();
                for (Integer i = 0; i < totalFiles; i += safeBatchSize) {
                    Integer endIndex = Math.min(i + safeBatchSize, totalFiles);
                    List<Map<String, String>> batchFiles = new List<Map<String, String>>();
                    for (Integer j = i; j < endIndex; j++) {
                        batchFiles.add(filesToAttach[j]);
                    }

                    List<PDS_Utility.FileAttachmentResult> attachResults = PDS_Utility.attachMultipleRecordDocuments(reqId, batchFiles);

                    for (PDS_Utility.FileAttachmentResult res : attachResults) {
                        String label = (docKey == 'deliveryReceipts') ? 'Delivery Receipt: ' : 'Tax Letter: ';
                        resultMessages.add(label + (res.fileName != null ? res.fileName : '') + ' - ' + res.status + ': ' + res.message);
                    }
                }
            }
        }

        updateDonationRequestCheckboxAsync(reqId);
        return String.join(resultMessages, '\n');

    } catch (Exception e) {
        System.debug('Exception: ' + e.getMessage());
        System.debug('Stack Trace: ' + e.getStackTraceString());
        throw new AuraHandledException('Error submitting documents: ' + e.getMessage());
    }
}

    public static String getDocumentNameWithCount(String reqId, String authNum, String doneName, String docType, Long count) {
        String currentYear = String.valueOf(System.today().year());
        String currentMonth = System.today().month() >= 10 ? String.valueOf(System.today().month()) : '0' + String.valueOf(System.today().month());
        String currentDay = System.today().day() >= 10 ? String.valueOf(System.today().day()) : '0' + String.valueOf(System.today().day());
        String baseName = currentYear + ' ' + authNum + ' ' + currentMonth + '-' + currentDay + ' ' + doneName +
            (docType == 'deliveryReceipt' ? ' (Delivery receipt)' : ' (Tax receipt)');
        if (count > 0) {
            baseName += ' ' + String.valueOf(count);
        }
        return baseName;
    }

    @future
    public static void updateDonationRequestCheckboxAsync(String reqId) {
        updateDonationRequestCheckbox(reqId);
    }

    public static void updateDonationRequestCheckbox(String reqId) {
        if (String.isEmpty(reqId)) return;
        List<ContentDocumentLink> links = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :reqId];
        if (!links.isEmpty()) {
            PDS_Donation_Request__c req = [SELECT Id, PDS_Delivery_Receipt__c, PDS_Tax_Receipt__c FROM PDS_Donation_Request__c WHERE Id = :reqId LIMIT 1];
            // req.PDS_Delivery_Receipt__c = links.size() > 0;
            req.PDS_Tax_Receipt__c = links.size() > 0;
            update req;
        }
    }

}