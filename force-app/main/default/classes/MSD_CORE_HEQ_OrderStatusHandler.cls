/**
* Component Name:      MSD_CORE_HEQ_OrderStatusHandler
* Created By:          Shravan (Focal CXM)
* Created Date:        7th Jan 2025
* @description:        This is a handler class for MSD_CORE_HEQ_OrderStatusEmailTrigger to initiage emails for the print order statuses.
* Test Class:          
*/ 

public class MSD_CORE_HEQ_OrderStatusHandler {
    
    private static Boolean isTriggerExecuted = false;
    
    // Fetch Org-Wide Email Address
    private static String orgWideEmailAddress;
    public MSD_CORE_HEQ_OrderStatusHandler() {
        MSD_CORE_HEQ_Portal_Setting__mdt[] heqSettings = [
            SELECT Id, MSD_CORE_HEQ_ORG_Wide_Address__c 
            FROM MSD_CORE_HEQ_Portal_Setting__mdt 
            WHERE DeveloperName = 'MSD_CORE_Health_EQ_Portal'
        ];
        
        if (!heqSettings.isEmpty() && String.isNotBlank(heqSettings[0].MSD_CORE_HEQ_ORG_Wide_Address__c)) {
            orgWideEmailAddress = heqSettings[0].MSD_CORE_HEQ_ORG_Wide_Address__c;
        } else {
            System.debug('No Org-Wide Email Address settings found.');
        }
    }
    
    // Store email templates in a static map
    private static Map<String, EmailTemplate> emailTemplatesMap = new Map<String, EmailTemplate>();
    
    static {
        // Query all necessary email templates and store them in the map
        for (EmailTemplate et : [SELECT Id, HtmlValue, Subject, Name FROM EmailTemplate 
                                 WHERE Name LIKE '%HEQ%']) {
                                     emailTemplatesMap.put(et.Name, et);
                                 }
    }
    
    public static void processOrderStatusChange(List<MSD_CORE_HEQ_Order__c> newOrders, Map<Id, MSD_CORE_HEQ_Order__c> oldOrderMap) {
        
        System.debug('Called Handler');
        System.debug('Called Handler'+newOrders);
        System.debug('Called Handler'+newOrders.size());
        
        if (isTriggerExecuted) {
            return;
        }
        
        isTriggerExecuted = true;
        
        Set<Id> orderIds = new Set<Id>();
        if (newOrders != null) {
            for (MSD_CORE_HEQ_Order__c order : newOrders) {
                orderIds.add(order.Id);
            }
        } else {
            System.debug('newOrders is null');
        }
        
        
        //Query to fetch all relevant orders
        Map<Id, MSD_CORE_HEQ_Order__c> printOrders = new Map<Id, MSD_CORE_HEQ_Order__c>(
            [SELECT Id, Name, MSD_CORE_Cust_Order_Number__c, LastModifiedDate, Order_Placement_ID__c, MSD_CORE_Account__c,
             MSD_CORE_Account__r.MSD_CORE_HEQ_Email__c, MSD_CORE_Account__r.FirstName, MSD_CORE_Account__r.LastName,
             toLabel(MSD_CORE_Order_Status__c), MSD_CORE_Requestor__c, MSD_CORE_Requestor__r.Email, 
             MSD_CORE_Requestor__r.FirstName, MSD_CORE_Requestor__r.LastName, MSD_CORE_Requestor__r.CompanyName, 
             MSD_CORE_Requestor__r.Address, MSD_CORE_Customer__r.Id, MSD_CORE_Customer__r.FirstName, 
             MSD_CORE_Customer__r.LastName, MSD_CORE_Customer__r.Email, MSD_CORE_Customer__r.CompanyName, 
             MSD_CORE_Customer__r.Account.Name, MSD_CORE_Customer__r.Account.Parent.Name, 
             MSD_CORE_Customer__r.Account.MSD_CORE_HEQ_Parent_Account_Name__c, MSD_CORE_Integration_Status__c, 
             CreatedDate, MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_1__c, 
             MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_2__c, MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_City__c, 
             MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_State__c, MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Zip_Code__c, 
             MSD_CORE_HEQ_Tracking_Number__c, MSD_CORE_HEQ_Carrier__c,
             (SELECT Id, MSD_CORE_Resource_Id__c, MSD_CORE_Content_Distribution_Link__c, MSD_CORE_Item_Quantity__c, MSD_CORE_Print_File_Name__c, MSD_CORE_HEQ_ItemCode__c 
              FROM HEQ_Order_Items__r) 
             FROM MSD_CORE_HEQ_Order__c 
             WHERE Id IN :orderIds]
        );
        
        // Collect orders for each email type
        List<MSD_CORE_HEQ_Order__c> enteredStatusOrders = new List<MSD_CORE_HEQ_Order__c>();
        List<MSD_CORE_HEQ_Order__c> cancelStatusOrders = new List<MSD_CORE_HEQ_Order__c>();
        List<MSD_CORE_HEQ_Order__c> shippedStatusOrders = new List<MSD_CORE_HEQ_Order__c>();
        List<MSD_CORE_HEQ_Order__c> inProcessStatusOrders = new List<MSD_CORE_HEQ_Order__c>();
        List<MSD_CORE_HEQ_Order__c> failedStatusOrders = new List<MSD_CORE_HEQ_Order__c>();
        List<MSD_CORE_HEQ_Order__c> registeredCustomerTandCAcceptance = new List<MSD_CORE_HEQ_Order__c>();
        List<MSD_CORE_HEQ_Order__c> unregisteredCustomerTandCAcceptance = new List<MSD_CORE_HEQ_Order__c>();
        List<MSD_CORE_HEQ_Order__c> emailsForRequestorTandCAcceptance = new List<MSD_CORE_HEQ_Order__c>();
        Set<Id> accountIds = new Set<Id>();
        
        for (MSD_CORE_HEQ_Order__c order : newOrders) {
            if (order.MSD_CORE_Account__c != null) {
                accountIds.add(order.MSD_CORE_Account__c);
            }
        }

        Map<Id, Account> accountsWithPortal = new Map<Id, Account>(
            [SELECT Id, IsCustomerPortal FROM Account WHERE Id IN :accountIds AND IsCustomerPortal = true]
        );
        
        // Step 2: Query all Accounts with IsCustomerPortal__c = false
        Map<Id, Account> accountsWithNoPortal = new Map<Id, Account>(
            [SELECT Id, IsCustomerPortal FROM Account WHERE Id IN :accountIds AND IsCustomerPortal = false]
        );
        // Iterate through orders and categorize
        if (newOrders != null && !newOrders.isEmpty()) {
            System.debug('newOrders>>>>>'+newOrders);
            System.debug('newOrders>>>>>'+newOrders.size());
            for (MSD_CORE_HEQ_Order__c newOrder : newOrders) {
                // Ensure printOrder and oldOrder are fetched safely
                MSD_CORE_HEQ_Order__c oldOrder = oldOrderMap.get(newOrder.Id);
                MSD_CORE_HEQ_Order__c printOrder = printOrders.get(newOrder.Id);
                
                // Only process if the printOrder is not null
                if (printOrder != null) {
                    // Check if oldOrder exists and if the order status has changed
                    if (oldOrder != null && newOrder.MSD_CORE_Order_Status__c != oldOrder.MSD_CORE_Order_Status__c) {
                        if (newOrder.MSD_CORE_Order_Status__c == System.Label.MSD_CORE_HEQ_Print_Enter_status) {
                            enteredStatusOrders.add(printOrder);
                        } else if (newOrder.MSD_CORE_Order_Status__c == System.Label.MSD_CORE_HEQ_Print_CANCEL_status) {
                            cancelStatusOrders.add(printOrder);
                        } else if (newOrder.MSD_CORE_Order_Status__c == System.Label.MSD_CORE_HEQ_Print_SHIPPED_status) {
                            shippedStatusOrders.add(printOrder);
                        } else if (newOrder.MSD_CORE_Order_Status__c == System.Label.MSD_CORE_HEQ_Print_INPROCESS_status) {
                            inProcessStatusOrders.add(printOrder);
                        } 
                    }
                    
                    // If the order's integration status is 'Failed', add to the failedStatusOrders list
                    // if (newOrder.MSD_CORE_Integration_Status__c == System.Label.MSD_CORE_HEQ_Print_Failed_status) {
                    //     failedStatusOrders.add(printOrder);
                    // } else if (newOrder.MSD_CORE_Integration_Status__c == 'T&C accepted') {
                    //     unregisteredCustomerTandCAcceptance.add(printOrder);
                    //     emailsForRequestorTandCAcceptance.add(printOrder);
                    // }
                    System.debug('newOrder.MSD_CORE_Order_Status__c>>>>>'+newOrder.MSD_CORE_Integration_Status__c);
                    System.debug('oldOrder.MSD_CORE_Order_Status__c>>>>>'+oldOrder.MSD_CORE_Integration_Status__c);
                    if(newOrder.MSD_CORE_Integration_Status__c != oldOrder.MSD_CORE_Integration_Status__c) {
                        if (newOrder.MSD_CORE_Integration_Status__c == System.Label.MSD_CORE_HEQ_Print_Failed_status) {
                            failedStatusOrders.add(printOrder);
                        }
                    }
                    if (oldOrder != null && newOrder.MSD_CORE_Integration_Status__c != oldOrder.MSD_CORE_Integration_Status__c) {
                        // if (newOrder.MSD_CORE_Integration_Status__c == 'T&C accepted') {
                        if (newOrder.MSD_CORE_Integration_Status__c == 'T&C accepted') {
                            if(accountsWithPortal.containsKey(printOrder.MSD_CORE_Account__c)){
                                registeredCustomerTandCAcceptance.add(printOrder);
                            }
                            else if(accountsWithNoPortal.containsKey(printOrder.MSD_CORE_Account__c)){
                                unregisteredCustomerTandCAcceptance.add(printOrder);                                 
                            }
                            
                            emailsForRequestorTandCAcceptance.add(printOrder);
                        }
                    }
                } else {
                    // If printOrder is null, log the information for debugging
                    System.debug('Skipping newOrder with missing printOrder: ' + newOrder.Id);
                }
            }
        } else {
            // If newOrders is null or empty, log the information
            System.debug('No new orders to process or newOrders is null.');
        }
        
        if (!enteredStatusOrders.isEmpty()) {
            //sendEmailsForEnteredStatus(enteredStatusOrders);
            sendEmailsForEnteredPrintVendor(enteredStatusOrders);
        }
        if (!cancelStatusOrders.isEmpty()) {
            //sendEmailsForCancelStatus(cancelStatusOrders);
        }
        if (!shippedStatusOrders.isEmpty()) {
            // MSD_CORE_HEQ_Utility.sendEmailsForShippedStatus(shippedStatusOrders);
        }
        if (!inProcessStatusOrders.isEmpty()) {
            //sendEmailsForRecievedStatus(printOrder);
            //sendEmailsForRecievedPrintVendor(inProcessStatusOrders);
        }
        if (!failedStatusOrders.isEmpty()) {
            sendEmailsForFailedStatus(failedStatusOrders);
        }
        if (!registeredCustomerTandCAcceptance.isEmpty()) {
            sendEmailsForRegisteredCustomerTandCAcceptance(registeredCustomerTandCAcceptance);
        }
        if (!unregisteredCustomerTandCAcceptance.isEmpty()) {
            sendEmailsForUnregisteredCustomerTandCAcceptance(unregisteredCustomerTandCAcceptance);
        }
        if (!emailsForRequestorTandCAcceptance.isEmpty()) {
            sendEmailsForRequestorTandCAcceptance(emailsForRequestorTandCAcceptance);
        }
    }
    
    private static void sendEmailsForEnteredPrintVendor(List<MSD_CORE_HEQ_Order__c> orders) {
        try {
            EmailTemplate aeTemplate = emailTemplatesMap.get('HEQ  Print Order File Delivery to Print Vendor');
            
            if (aeTemplate == null) {
                System.debug('Email Template not found for Entered Print vendor email.');
                return;
            }
            
            System.debug('Fetched Email Template for ENTERED Print vendor email: ' + aeTemplate.Id);
            
            // Fetch the AE email address from the order object, once for all emails
            String sendemail = System.Label.MSD_CORE_HEQ_Print_Vendor_Email;
            System.debug('Fetched Print vendor Email: ' + sendemail);
            
            // Initialize a list to hold all email messages to be sent
            List<Messaging.SingleEmailMessage> emailMessages = new List<Messaging.SingleEmailMessage>();
            
            // Step 1: Collect all resource IDs
            Set<String> resourceIDs = new Set<String>();
            for (MSD_CORE_HEQ_Order__c order : orders) {
                if (order.HEQ_Order_Items__r != null) {
                    for (MSD_CORE_HEQ_Order_Items__c item : order.HEQ_Order_Items__r) {
                        String resourceID = item.MSD_CORE_Resource_Id__c;
                        if (String.isNotBlank(resourceID)) {
                            resourceIDs.add(resourceID);
                        }
                    }
                }
            }
            
            // Step 2: Query all ContentDistribution records at once
            Map<String, ContentDistribution> contentDistributionMap = new Map<String, ContentDistribution>();
            if (!resourceIDs.isEmpty()) {
                List<ContentDistribution> contentDistributions = [
                    SELECT Id,ContentVersionId, DistributionPublicUrl, ContentDownloadUrl 
                    FROM ContentDistribution 
                    WHERE ContentVersionId IN :resourceIDs
                ];
                
                // Map the ContentVersionId to its ContentDownloadUrl
                for (ContentDistribution dist : contentDistributions) {
                    contentDistributionMap.put(dist.ContentVersionId, dist);
                }
            }
            
            // Step 3: Loop through each order and create the email messages
            for (MSD_CORE_HEQ_Order__c order : orders) {
                
                // Customize the email body
                String emailBody = aeTemplate.HtmlValue.replace('{privacyLink}', '<a href="' + System.Label.MSD_CORE_HEQ_PrivacyLink + '">Merck Privacy Statement</a>')
                    .replace('{customerName}', (order.MSD_CORE_Customer__r.FirstName != null ? order.MSD_CORE_Customer__r.FirstName : '') +
                             (order.MSD_CORE_Customer__r.FirstName != null && order.MSD_CORE_Customer__r.LastName != null ? ' ' : '') +
                             (order.MSD_CORE_Customer__r.LastName != null ? order.MSD_CORE_Customer__r.LastName : ''))
                    .replace('{aeName}', (order.MSD_CORE_Requestor__r.FirstName != null ? order.MSD_CORE_Requestor__r.FirstName : '') +
                             (order.MSD_CORE_Requestor__r.FirstName != null && order.MSD_CORE_Requestor__r.LastName != null ? ' ' : '') +
                             (order.MSD_CORE_Requestor__r.LastName != null ? order.MSD_CORE_Requestor__r.LastName : ''))
                    .replace('{orderNum}', order.MSD_CORE_Cust_Order_Number__c != null ? order.MSD_CORE_Cust_Order_Number__c : '')
                    .replace('{resourceName}', 
                             String.valueOf(order.HEQ_Order_Items__r != null && !order.HEQ_Order_Items__r.isEmpty() 
                                            ? order.HEQ_Order_Items__r[0].MSD_CORE_Print_File_Name__c 
                                            : ''))
                    .replace('{deliveryMethod}', 'Print');
                System.debug('Customized Email Body: ' + emailBody);
                
                // Initialize the resource list HTML body
                String resListBody = '';
                String htmlString = '';
                String orderNum = order.MSD_CORE_Cust_Order_Number__c != null ? order.MSD_CORE_Cust_Order_Number__c : '';
                
                if (order.HEQ_Order_Items__r != null && order.HEQ_Order_Items__r.size() > 0) {
                    for (MSD_CORE_HEQ_Order_Items__c item : order.HEQ_Order_Items__r) {
                        
                        // Initialize the resource name for this specific item
                        String resourceName = item.MSD_CORE_Print_File_Name__c != null ? item.MSD_CORE_Print_File_Name__c : 'No Resource Name';
                        String resourceCode = item.MSD_CORE_HEQ_ItemCode__c != null ? item.MSD_CORE_HEQ_ItemCode__c : '';
                        
                        // Initialize the resource ID
                        String resourceID = item.MSD_CORE_Resource_Id__c;
                        String publicUrlOfResource = item.MSD_CORE_Content_Distribution_Link__c;
                        
                        /*// Step 4: Check if Resource ID is available and get ContentDownloadUrl
                        if (String.isNotBlank(resourceID) && contentDistributionMap.containsKey(resourceID)) {
                            publicUrlOfResource = contentDistributionMap.get(resourceID).ContentDownloadUrl;
                        } else {
                            // If no URL exists, create a new one
                            if (String.isNotBlank(resourceID)) {
                                publicUrlOfResource = MSD_CORE_HEQ_Utility.createContentDistributionLink(resourceID, 30);
                            }
                        }*/
                        
                        // Set the button name
                        String downloadBtn = 'Download';
                        
                        // Create the download link (button)
                        String downloadLink = '';
                        if (String.isNotBlank(publicUrlOfResource)) {
                            downloadLink = '<a href="' + publicUrlOfResource + '" style="display: inline-block; color: #FFFFFF; text-decoration: none; font-size: 14px; font-weight: 700; line-height: 20px; text-align: center; background-color: #00857C; padding: 8px 16px; border-radius: 5px; font-family: Arial, sans-serif;">' 
                                + downloadBtn + '</a>';
                        } else {
                            downloadLink = '<span style="display: inline-block; color: #FFFFFF; background-color: #B0B0B0; padding: 8px 16px; border-radius: 5px; font-family: Arial, sans-serif;">' 
                                + downloadBtn + '</span>';
                        }
                        
                        // Generate HTML for this specific order item
                        resListBody = '<p style="font-family: \'Invention\'; font-size: 16px; margin-left:24px; margin-right:24px; margin-bottom:24px;">'  + ' <b>Order Number: </b>' + orderNum + ' ' + resourceName + ' ' +'(' + resourceCode + ')' + '</p>' +
                            '<table border="0" cellpadding="0" cellspacing="0" style="Margin-left:72px; border-radius:5px;" width="100%">' +
                            '<tbody>' +
                            '<tr style="border-radius:5px;">' +
                            '<td align="left" style="border-radius:5px;">' + downloadLink + '</td>' + 
                            '</td>' +
                            '</tr>' +
                            '</tbody>' +
                            '</table>';
                        
                        htmlString += resListBody;
                    }
                }
                
                emailBody = emailBody.replace('{resourceList}', htmlString);
                System.debug('Customized Email Body: ' + emailBody);
                
                // Subject from the email template
                String formattedSubject = aeTemplate.Subject;
                formattedSubject = formattedSubject.replace('{orderNum}', order.MSD_CORE_Cust_Order_Number__c != null ? order.MSD_CORE_Cust_Order_Number__c : '');
                System.debug('Formatted Email Subject: ' + formattedSubject);
                
                // Create and add the email message to the list
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                email.setSubject(formattedSubject);
                email.setHtmlBody(emailBody);
                email.setToAddresses(new String[] { sendemail });
                
                emailMessages.add(email);
            }
            
            // Send all the emails in bulk
            if (!emailMessages.isEmpty()) {
                sendEmailBulkified(emailMessages);
            }
            
        } catch (Exception e) {
            System.debug('Error sending email for ENTERED status: ' + e.getMessage() + ' (Line: ' + e.getLineNumber() + ')');
        }
    }
    
   /* private static void sendEmailsForRecievedPrintVendor(List<MSD_CORE_HEQ_Order__c> orders) {
        System.debug('sendEmailsForRecievedPrintVendor - Started for orders: ' + orders);
        
        try {
            List<Messaging.SingleEmailMessage> emailsToSend = new List<Messaging.SingleEmailMessage>();
            
            for (MSD_CORE_HEQ_Order__c order : orders) {
                EmailTemplate aeTemplate = emailTemplatesMap.get('HEQ  Print Order Notification to Print Vendor');
                if (aeTemplate == null) {
                    System.debug('Email Template not found for Entered Print vendor email.');
                    continue;
                }
                
                System.debug('Fetched Email Template for RECEIVED: ' + aeTemplate.Id);
                
                // Fetch the vendor email address
                String sendemail = System.Label.MSD_CORE_HEQ_Print_Vendor_Email;
                System.debug('Fetched Vendor Email: ' + sendemail);
                
                // Prepare the vendor download URL
                String publicUrlOfResource = '';
                String btnname = 'DOWNLOAD';
                
                if (order.HEQ_Order_Items__r != null && !order.HEQ_Order_Items__r.isEmpty()) {
                    String resourceID = order.HEQ_Order_Items__r[0].MSD_CORE_Resource_Id__c;
                    publicUrlOfResource = MSD_CORE_HEQ_Utility.createContentDistributionLink(resourceID, 30);
                }
                
                // Customize the email body
                String emailBody = aeTemplate.HtmlValue.replace('{privacyLink}', '<a href="' + System.Label.MSD_CORE_HEQ_PrivacyLink + '">Merck Privacy Statement</a>')
                    .replace('{customerName}', (order.MSD_CORE_Customer__r.FirstName != null ? order.MSD_CORE_Customer__r.FirstName : '') +
                             (order.MSD_CORE_Customer__r.FirstName != null && order.MSD_CORE_Customer__r.LastName != null ? ' ' : '') +
                             (order.MSD_CORE_Customer__r.LastName != null ? order.MSD_CORE_Customer__r.LastName : ''))
                    .replace('{aeName}', (order.MSD_CORE_Requestor__r.FirstName != null ? order.MSD_CORE_Requestor__r.FirstName : '') +
                             (order.MSD_CORE_Requestor__r.FirstName != null && order.MSD_CORE_Requestor__r.LastName != null ? ' ' : '') +
                             (order.MSD_CORE_Requestor__r.LastName != null ? order.MSD_CORE_Requestor__r.LastName : ''))
                    .replace('{orderNum}', order.MSD_CORE_Cust_Order_Number__c != null ? order.MSD_CORE_Cust_Order_Number__c : '')
                    .replace('{resourceName}', 
                             String.valueOf(order.HEQ_Order_Items__r != null && !order.HEQ_Order_Items__r.isEmpty() 
                                            ? order.HEQ_Order_Items__r[0].MSD_CORE_Print_File_Name__c 
                                            : ''))
                    .replace('{deliveryMethod}', 'Print');
                System.debug('Customized Email Body: ' + emailBody);
                
                // Initialize the email body
                String resListBody = '';
                String htmlString = '';
                String orderNum = order.MSD_CORE_Cust_Order_Number__c != null ? order.MSD_CORE_Cust_Order_Number__c : '';
                
                if (order.HEQ_Order_Items__r != null && order.HEQ_Order_Items__r.size() > 0) {
                    for (MSD_CORE_HEQ_Order_Items__c item : order.HEQ_Order_Items__r) {
                        
                        // Initialize the resource name for this specific item
                        String resourceName = item.MSD_CORE_Print_File_Name__c != null ? item.MSD_CORE_Print_File_Name__c : 'No Resource Name';
                        String resourceCode = item.MSD_CORE_HEQ_ItemCode__c != null ? item.MSD_CORE_HEQ_ItemCode__c : '';
                        
                        // Initialize the resource ID
                        String resourceID = item.MSD_CORE_Resource_Id__c;                       
                        // Check if Resource ID is available
                        if (String.isNotBlank(resourceID)) {
                            // Query for existing ContentDistribution URL based on resource ID
                            List<ContentDistribution> existingContentDistributions = [
                                SELECT Id, DistributionPublicUrl, ContentDownloadUrl 
                                FROM ContentDistribution 
                                WHERE ContentVersionId = :resourceID 
                                LIMIT 1
                            ];
                            
                            if (!existingContentDistributions.isEmpty()) {
                                // Use the existing URL
                                publicUrlOfResource = existingContentDistributions[0].ContentDownloadUrl;
                            } else {
                                // If no URL exists, create a new one
                                publicUrlOfResource = MSD_CORE_HEQ_Utility.createContentDistributionLink(resourceID, 30);
                            }
                        }
                        
                        // Set the button name
                        String downloadBtn = 'Download';
                        
                        // Create the download link (button)
                        String downloadLink = '';
                        if (String.isNotBlank(publicUrlOfResource)) {
                            downloadLink = '<a href="' + publicUrlOfResource + '" style="display: inline-block; color: #FFFFFF; text-decoration: none; font-size: 14px; font-weight: 700; line-height: 20px; text-align: center; background-color: #00857C; padding: 8px 16px; border-radius: 5px; font-family: Arial, sans-serif;">' 
                                + downloadBtn + '</a>';
                        } else {
                            downloadLink = '<span style="display: inline-block; color: #FFFFFF; background-color: #B0B0B0; padding: 8px 16px; border-radius: 5px; font-family: Arial, sans-serif;">' 
                                + downloadBtn + '</span>';
                        }
                        
                        // Generate HTML for this specific order item
                        resListBody = '<p style="font-family: \'Invention\'; font-size: 16px; margin-left:24px; margin-right:24px; margin-bottom:24px;">'  + ' <b>Order Number: </b>' + orderNum + ' ' + resourceName + ' ' +'(' + resourceCode + ')' + '</p>' +
                            '<table border="0" cellpadding="0" cellspacing="0" style="Margin-left:72px; border-radius:5px;" width="100%">' +
                            '<tbody>' +
                            '<tr style="border-radius:5px;">' +
                            '<td align="left" style="border-radius:5px;">' + downloadLink + '</td>' + 
                            '</td>' +
                            '</tr>' +
                            '</tbody>' +
                            '</table>';
                        
                        htmlString += resListBody;
                    }
                }
                
                emailBody = emailBody.replace('{resourceList}', htmlString);
                System.debug('Customized Email Body: ' + emailBody);
                
                // Prepare the subject
                String formattedSubject = aeTemplate.Subject;
                formattedSubject = formattedSubject.replace('{orderNum}', order.MSD_CORE_Cust_Order_Number__c != null ? order.MSD_CORE_Cust_Order_Number__c : '');
                System.debug('Formatted Email Subject: ' + formattedSubject);
                
                // Create the email message
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                email.setToAddresses(new List<String>{sendemail});
                email.setSubject(formattedSubject);
                email.setHtmlBody(emailBody);
                
                // Add to the list of emails to be sent
                emailsToSend.add(email);
                System.debug('Added email for order ' + order.Id + ' to email list.');
            }
            
            // Send all emails in the list
            if (!emailsToSend.isEmpty()) {
                System.debug('Total emails to send for RECEIVED status: ' + emailsToSend.size());
                sendEmailBulkified(emailsToSend);
            } else {
                System.debug('No emails to send for RECEIVED status orders.');
            }
            
        } catch (Exception e) {
            System.debug('Error sending email for RECEIVED status order(s): ' + e.getMessage() + ' (Line: ' + e.getLineNumber() + ')');
        }
    } */
    
   /* private static void sendEmailsForEnteredStatus(MSD_CORE_HEQ_Order__c order) {
        System.debug('sendEmailsForEnteredStatus - Started for order: ' + order.Id);
        
        try {
            // Fetch the Email Template for "HEQ Order confirmation to account exec"
            EmailTemplate aeTemplate = [
                SELECT Id, HtmlValue, Subject 
                FROM EmailTemplate 
                WHERE Name = 'HEQ Order confirmation to account exec' 
                LIMIT 1
            ];
            System.debug('Fetched Email Template for ENTERED: ' + aeTemplate.Id);
            
            // Fetch the AE email address from the order object
            String sendemail = order.MSD_CORE_Requestor__r.Email;
            System.debug('Fetched AE Email: ' + sendemail);
            
            // Customize the email body
            String emailBody = aeTemplate.HtmlValue.replace('{privacyLink}', '<a href="' + System.Label.MSD_CORE_HEQ_PrivacyLink + '">Merck Privacy Statement</a>')
                .replace('{customerName}', (order.MSD_CORE_Customer__r.FirstName != null ? order.MSD_CORE_Customer__r.FirstName : '') +
                         (order.MSD_CORE_Customer__r.FirstName != null && order.MSD_CORE_Customer__r.LastName != null ? ' ' : '') +
                         (order.MSD_CORE_Customer__r.LastName != null ? order.MSD_CORE_Customer__r.LastName : ''))
                .replace('{orderNum}', order.MSD_CORE_Cust_Order_Number__c != null ? order.MSD_CORE_Cust_Order_Number__c : '')
                .replace('{resourceName}', 
                         String.valueOf(order.HEQ_Order_Items__r != null && !order.HEQ_Order_Items__r.isEmpty() 
                                        ? order.HEQ_Order_Items__r[0].MSD_CORE_Print_File_Name__c 
                                        : ''))
                .replace('{deliveryMethod}', 'Print');
            System.debug('Customized Email Body: ' + emailBody);
            
            // Initialize the email body
            String resListBody = '';
            String htmlString = '';
            String deliveryMethod = 'Print';
            String orderNum = order.MSD_CORE_Cust_Order_Number__c != null ? order.MSD_CORE_Cust_Order_Number__c : '';
            
            if (order.HEQ_Order_Items__r != null && order.HEQ_Order_Items__r.size() > 0) {
                for (MSD_CORE_HEQ_Order_Items__c item : order.HEQ_Order_Items__r) {
                    
                    // Initialize the resource name for this specific item
                    String resourceName = item.MSD_CORE_Print_File_Name__c != null ? item.MSD_CORE_Print_File_Name__c : 'No Resource Name';
                    
                    // Initialize the resource ID
                    String resourceID = item.MSD_CORE_Resource_Id__c;
                    String publicUrlOfResource = '';
                    
                    // Check if Resource ID is available
                    if (String.isNotBlank(resourceID)) {
                        // Query for existing ContentDistribution URL based on resource ID
                        List<ContentDistribution> existingContentDistributions = [
                            SELECT Id, DistributionPublicUrl, ContentDownloadUrl 
                            FROM ContentDistribution 
                            WHERE ContentVersionId = :resourceID 
                            LIMIT 1
                        ];
                        
                        if (!existingContentDistributions.isEmpty()) {
                            // Use the existing URL
                            publicUrlOfResource = existingContentDistributions[0].ContentDownloadUrl;
                        } else {
                            // If no URL exists, create a new one
                            publicUrlOfResource = MSD_CORE_HEQ_Utility.createContentDistributionLink(resourceID, 30);
                        }
                    }
                    
                    // Set the button name
                    String downloadBtn = 'Download';
                    
                    // Create the download link (button)
                    String downloadLink = '';
                    if (String.isNotBlank(publicUrlOfResource)) {
                        downloadLink = '<a href="' + publicUrlOfResource + '" style="display: inline-block; color: #FFFFFF; text-decoration: none; font-size: 14px; font-weight: 700; line-height: 20px; text-align: center; background-color: #00857C; padding: 8px 16px; border-radius: 5px; font-family: Arial, sans-serif;">' 
                            + downloadBtn + '</a>';
                    } else {
                        downloadLink = '<span style="display: inline-block; color: #FFFFFF; background-color: #B0B0B0; padding: 8px 16px; border-radius: 5px; font-family: Arial, sans-serif;">' 
                            + downloadBtn + '</span>';
                    }
                    
                    // Generate HTML for this specific order item
                    resListBody = '<p style="font-family: \'Invention\'; font-size: 16px; margin-left:72px; margin-right:24px; margin-bottom:24px;">' +
                        deliveryMethod + ' - <b>Order Number: </b>' + orderNum + ' ' + resourceName + '</p>' +
                        '<table border="0" cellpadding="0" cellspacing="0" style="Margin-left:72px; border-radius:5px;" width="100%">' +
                        '<tbody>' +
                        '<tr style="border-radius:5px;">' +
                        '<td align="left" style="border-radius:5px;">' + downloadLink + '</td>' + 
                        '</td>' +
                        '</tr>' +
                        '</tbody>' +
                        '</table>';
                    
                    htmlString += resListBody;
                }
            }
            
            emailBody = emailBody.replace('{resourceList}', htmlString);
            
            // Use the subject from the email template
            String formattedSubject = aeTemplate.Subject;
            System.debug('Formatted Email Subject: ' + formattedSubject);
            
            // Send the email
            //MSD_CORE_HEQ_OrderStatusHandler.sendEmail(order, emailBody, formattedSubject, sendemail);
            
        } catch (Exception e) {
            System.debug('Error sending email for ENTERED status: ' + e.getMessage() + ' (Line: ' + e.getLineNumber() + ')');
        }
    } */
    
    private static void sendEmailsForFailedStatus(List<MSD_CORE_HEQ_Order__c> orders) {
        System.debug('sendEmailsForFailedStatus - Failed for orders: ' + orders.size());
        
        try {
            // List to collect the emails
            List<Messaging.SingleEmailMessage> emailsToSend = new List<Messaging.SingleEmailMessage>();
            
            // Fetch the Email Template
            EmailTemplate aeTemplate = emailTemplatesMap.get('HEQ Print Order failure notification to AE');
            
            // If the template is not found, log and return
            if (aeTemplate == null) {
                System.debug('Email Template not found for failed email.');
                return;
            }
            
            System.debug('Fetched Email Template for failure: ' + aeTemplate.Id);
            
            // Loop through the orders
            for (MSD_CORE_HEQ_Order__c order : orders) {
                // Skip orders with missing email address
                if (order.MSD_CORE_Requestor__r == null || String.isEmpty(order.MSD_CORE_Requestor__r.Email)) {
                    System.debug('Skipping order due to missing requestor email: ' + order.Id);
                    continue;
                }
                String formattedCreatedDate = order.CreatedDate.format('MM/dd/yyyy');
                String sendemail = order.MSD_CORE_Requestor__r.Email;
                
                // Customize the email body for each order
                String emailBody = aeTemplate.HtmlValue.replace('{orderNum}', order.Name != null ? order.Name : '')
                    .replace('{resourceName}', 
                             String.valueOf(order.HEQ_Order_Items__r != null && !order.HEQ_Order_Items__r.isEmpty() 
                                            ? order.HEQ_Order_Items__r[0].MSD_CORE_Print_File_Name__c 
                                            : ''))
                    .replace('{orderDate}', formattedCreatedDate);
                
                
                // Prepare the email subject
                String formattedSubject = aeTemplate.Subject;
                formattedSubject = formattedSubject.replace('{orderNum}', order.Name != null ? order.Name : '');
                
                // Create the email and add it to the list
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                email.setToAddresses(new String[] { sendemail });
                email.setSubject(formattedSubject);
                email.setHtmlBody(emailBody);
                emailsToSend.add(email);
            }
            // Log if there are emails to send
            if (!emailsToSend.isEmpty()) {
                System.debug('Total emails to send: ' + emailsToSend.size());
                sendEmailBulkified(emailsToSend);
            }
        }
        
        
        catch (Exception e) {
            System.debug('Error sending email for FAILED status: ' + e.getMessage() + ' (Line: ' + e.getLineNumber() + ')');
        }
        
    } 
    
    
  /*  private static void sendEmailsForCancelStatus(List<MSD_CORE_HEQ_Order__c> orders) {
        System.debug('sendEmailsForCancelStatus - Started for orders: ' + orders);
        
        try {
            // List to collect the emails
            List<Messaging.SingleEmailMessage> emailsToSend = new List<Messaging.SingleEmailMessage>();
            
            // Fetch the Email Template
            EmailTemplate aeTemplate = emailTemplatesMap.get('HEQ Print Order Rejected by Vendor to AE');
            
            // If the template is not found, log and return
            if (aeTemplate == null) {
                System.debug('Email Template not found for canceled email.');
                return;
            }
            
            System.debug('Fetched Email Template for CANCEL: ' + aeTemplate.Id);
            
            // Loop through the orders
            for (MSD_CORE_HEQ_Order__c order : orders) {
                // Skip orders with missing email address
                if (order.MSD_CORE_Requestor__r == null || String.isEmpty(order.MSD_CORE_Requestor__r.Email)) {
                    System.debug('Skipping order due to missing requestor email: ' + order.Id);
                    continue;
                }
                
                // Log the email address of the requestor
                String sendEmail = order.MSD_CORE_Requestor__r.Email;
                System.debug('Requestor Email for order ' + order.Id + ': ' + sendEmail);
                
                // Format the LastModifiedDate
                String formattedLastModifiedDate = order.LastModifiedDate.format('MM/dd/yyyy');
                System.debug('Formatted LastModifiedDate for order ' + order.Id + ': ' + formattedLastModifiedDate);
                
                // Prepare the email body using the template
                String emailBody = aeTemplate.HtmlValue;
                emailBody = emailBody.replace('{orderNum}', order.MSD_CORE_Cust_Order_Number__c != null ? order.MSD_CORE_Cust_Order_Number__c : '')
                    .replace('{resourceCode}', 
                             String.valueOf(order.HEQ_Order_Items__r != null && !order.HEQ_Order_Items__r.isEmpty() 
                                            ? order.HEQ_Order_Items__r[0].MSD_CORE_HEQ_ItemCode__c != null 
                                            ? order.HEQ_Order_Items__r[0].MSD_CORE_HEQ_ItemCode__c 
                                            : ' ' 
                                            : ' '))
                    .replace('{resourceName}', 
                             String.valueOf(order.HEQ_Order_Items__r != null && !order.HEQ_Order_Items__r.isEmpty() 
                                            ? order.HEQ_Order_Items__r[0].MSD_CORE_Print_File_Name__c 
                                            : ''))
                    .replace('{rejectedDate}', formattedLastModifiedDate);
                
                System.debug('Formatted email body for order ' + order.Id + ': ' + emailBody);
                
                // Prepare the email subject using the template
                String formattedSubject = aeTemplate.Subject;
                formattedSubject = formattedSubject.replace('{orderNum}', order.MSD_CORE_Cust_Order_Number__c != null ? order.MSD_CORE_Cust_Order_Number__c : '');
                System.debug('Formatted email subject for order ' + order.Id + ': ' + formattedSubject);
                
                // Create the email message
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                email.setToAddresses(new List<String>{sendEmail});
                email.setSubject(formattedSubject);
                email.setHtmlBody(emailBody);
                
                // Add to the list of emails to be sent
                emailsToSend.add(email);
                System.debug('Added email for order ' + order.Id + ' to email list.');
            }
            
            // Log if there are emails to send
            if (!emailsToSend.isEmpty()) {
                System.debug('Total emails to send: ' + emailsToSend.size());
                sendEmailBulkified(emailsToSend);
            } else {
                System.debug('No emails to send for cancel status orders.');
            }
        } catch (Exception e) {
            // Catch and log any exception
            System.debug('Error sending bulk email for CANCEL status: ' + e.getMessage() + ' (Line: ' + e.getLineNumber() + ')');
        }
    } */
    
  /*  private static void sendEmailsForRecievedStatus(MSD_CORE_HEQ_Order__c order) {
        System.debug('sendEmailsForRecievedStatus - Recieved for order: ' + order.Id);
        
        try {
            String sendemail = order.MSD_CORE_Requestor__r.Email;
            String formattedCreatedDate = order.CreatedDate.format('MM/dd/yyyy');
            String formattedLastModifiedDate = order.LastModifiedDate.format('MM/dd/yyyy');
            EmailTemplate aeTemplate = [
                SELECT Id, HtmlValue, Subject 
                FROM EmailTemplate 
                WHERE Name = 'HEQ Your order has been received email' 
                LIMIT 1
            ];
            System.debug('Fetched Email Template for CANCEL: ' + aeTemplate.Id);
            
            String aeAddress = '';
            String aeState = '';
            String aeZipCode = '';
            
            if (order.MSD_CORE_Requestor__r != null && order.MSD_CORE_Requestor__r.Address != null) {
                System.debug('### Entered');
                aeAddress = order.MSD_CORE_Requestor__r.Address.getStreet() != null ? order.MSD_CORE_Requestor__r.Address.getStreet() : '';
                aeState = order.MSD_CORE_Requestor__r.Address.getState() != null ? order.MSD_CORE_Requestor__r.Address.getState() : '';
                aeZipCode = order.MSD_CORE_Requestor__r.Address.getPostalCode() != null ? order.MSD_CORE_Requestor__r.Address.getPostalCode() : '';
            }
            
            String emailBody = aeTemplate.HtmlValue;
            emailBody = emailBody.replace('{orderNum}', order.MSD_CORE_Cust_Order_Number__c != null ? order.MSD_CORE_Cust_Order_Number__c : '')
                .replace('{orderDate}', formattedCreatedDate)
                .replace('{orderID}', String.valueOf(order.Order_Placement_ID__c != null ? order.Order_Placement_ID__c : ''))
                .replace('{First Name}', String.valueOf(order.MSD_CORE_Requestor__r.FirstName != null ? order.MSD_CORE_Requestor__r.FirstName : ''))
                .replace('{Last Name}', String.valueOf(order.MSD_CORE_Requestor__r.LastName != null ? order.MSD_CORE_Requestor__r.LastName : ''))
                .replace('{company}', String.valueOf(order.MSD_CORE_Requestor__r.CompanyName != null ? order.MSD_CORE_Requestor__r.CompanyName : ''))
                .replace('{aeAddress}', aeAddress)
                .replace('{aeState}', aeState)
                .replace('{aeZipCode}', aeZipCode)
                .replace('{MM/DD/YYYY}', order.MSD_CORE_Order_Shipped_Date__c != null ? order.MSD_CORE_Order_Shipped_Date__c : '')
                .replace('{first Name}', String.valueOf(order.MSD_CORE_Customer__r.FirstName != null ? order.MSD_CORE_Customer__r.FirstName : ''))
                .replace('{last Name}', String.valueOf(order.MSD_CORE_Customer__r.LastName != null ? order.MSD_CORE_Customer__r.LastName : ''))
                .replace('{Company}', String.valueOf(order.MSD_CORE_Customer__r.CompanyName != null ? order.MSD_CORE_Customer__r.CompanyName : '')) 
                .replace('{address}', String.valueOf(order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_1__c != null ? order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_1__c : ''))
                .replace('{city}', String.valueOf(order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_City__c != null ? order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_City__c : ''))
                .replace('{state}', String.valueOf(order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_State__c != null ? order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_State__c : ''))
                .replace('{zipCode}', String.valueOf(order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Zip_Code__c != null ? order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Zip_Code__c : ''))
                .replace('{ResourceCode}', String.valueOf(order.HEQ_Order_Items__r != null && !order.HEQ_Order_Items__r.isEmpty() 
                                                          ? order.HEQ_Order_Items__r[0].MSD_CORE_HEQ_ItemCode__c 
                                                          : ''))
                .replace('{ResourceName}', String.valueOf(order.HEQ_Order_Items__r != null && !order.HEQ_Order_Items__r.isEmpty() 
                                                          ? order.HEQ_Order_Items__r[0].MSD_CORE_Print_File_Name__c 
                                                          : ''))
                .replace('{Quantity}', order.HEQ_Order_Items__r != null && !order.HEQ_Order_Items__r.isEmpty() 
                         ? String.valueOf(order.HEQ_Order_Items__r[0].MSD_CORE_Item_Quantity__c) 
                         : '0')
                
                .replace('{UPSTrackingCode}', String.valueOf(order.MSD_CORE_HEQ_Tracking_Number__c != null ? order.MSD_CORE_HEQ_Tracking_Number__c : ''))
                .replace('{rejectedDate}', formattedLastModifiedDate);
            
            String formattedSubject = aeTemplate.Subject;
            formattedSubject = formattedSubject.replace('{orderNum}', order.MSD_CORE_Cust_Order_Number__c != null ? order.MSD_CORE_Cust_Order_Number__c : '');
            
            System.debug('Customized Email Body for CANCEL: ' + emailBody);
            System.debug('Customized Email Subject for CANCEL: ' + formattedSubject);
            
            MSD_CORE_HEQ_OrderStatusHandler.sendEmail(order, emailBody, formattedSubject, sendemail);
        } catch (Exception e) {
            System.debug('Error sending email for CANCEL status: ' + e.getMessage() + ' (Line: ' + e.getLineNumber() + ')');
        }
    } */
    
    private static void sendConfirmationEmail(MSD_CORE_HEQ_Order__c order, EmailTemplate emailTemplate) {
        try {
            String sendemail = order.MSD_CORE_Requestor__r.Email;
            System.debug('Fetched AE Email: ' + sendemail);
            
            
            String emailBody = emailTemplate.HtmlValue.replace(
                '{privacyLink}', 
                '<a href="' + System.Label.MSD_CORE_HEQ_PrivacyLink + '">Merck Privacy Statement</a>'
            );
            System.debug('Customized Email Body: ' + emailBody);
            
            String formattedSubject = emailTemplate.Subject;
            System.debug('Formatted Email Subject: ' + formattedSubject);
            
            MSD_CORE_HEQ_OrderStatusHandler.sendEmail(order, emailBody, formattedSubject, sendemail);
        } catch (Exception e) {
            System.debug('Error sending email to AE: ' + e.getMessage() + ' (Line: ' + e.getLineNumber() + ')');
        }
    }
    
    public static void sendEmail(MSD_CORE_HEQ_Order__c order, String emailBody, String formattedSubject, String sendemail) {
        try {
            
            MSD_CORE_HEQ_Portal_Setting__mdt[] heqSettings = [select id, MSD_CORE_HEQ_ORG_Wide_Address__c, DeveloperName from MSD_CORE_HEQ_Portal_Setting__mdt where DeveloperName='MSD_CORE_Health_EQ_Portal'];
            String orgwideadd = heqSettings[0].MSD_CORE_HEQ_ORG_Wide_Address__c;
            
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setToAddresses(new String[] { sendemail });
            email.setHtmlBody(emailBody);
            email.setSubject(formattedSubject);
            email.setSaveAsActivity(false);
            
            OrgWideEmailAddress[] owea = [SELECT Id FROM OrgWideEmailAddress WHERE Address = :orgwideadd LIMIT 1];
            if (!owea.isEmpty()) {
                email.setOrgWideEmailAddressId(owea[0].Id);
            }
            
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { email });
            System.debug('Email sent successfully to: ' + email);
        } catch (Exception e) {
            System.debug('Error sending email: ' + e.getMessage() + ' (Line: ' + e.getLineNumber() + ')');
        }
    } 
    
    public static void updateOrderStatus(List< MSD_CORE_HEQ_Order__c> newOrdersList){
        
        /*Map<Id, Boolean> orderTNCMap = new Map<Id, Boolean>();
        orderTNCMap = getCustomerTnCMap(newOrdersList);

        System.debug('orderTNCMap>>>'+orderTNCMap);
        System.debug('orderTNCMap>>>'+orderTNCMap.size());
        
        for(MSD_CORE_HEQ_Order__c ord : newOrdersList){
            if(!orderTNCMap.isEmpty()){
                if(orderTNCMap.containsKey(ord.MSD_CORE_Customer__c)){
                    System.debug('IFFFf');
                    if(orderTNCMap.get(ord.MSD_CORE_Customer__c) == false){                       
                        System.debug('IFFFf 810');
                        ord.MSD_CORE_Integration_Status__c = 'T&C acceptance pending';
                        ord.MSD_CORE_Order_Failure_Reason__c = 'Customer has not accepted Terms and Conditions';
                    }
                }
            } else if(orderTNCMap.isEmpty() && ord.MSD_CORE_Account__c != NULL && ord.MSD_CORE_Customer__c== NULL) {
                ord.MSD_CORE_Integration_Status__c = 'T&C acceptance pending';
                ord.MSD_CORE_Order_Failure_Reason__c = 'Unregistered Customer';
                ord.MSD_CORE_HEQ_Unregistered_Status__c = 'Unregistered';
            }           
        }*/
        
    }
    
    private static map<Id, boolean> getCustomerTnCMap(List<MSD_CORE_HEQ_Order__c> newOrdersList){
        map<Id, Boolean> customerTNCMap = new map<Id, Boolean>();
        Set<Id> customerIdSet = new Set<Id>();
        for(MSD_CORE_HEQ_Order__c ord : newOrdersList){
            customerIdSet.add(ord.MSD_CORE_Customer__c);
        }
        System.debug('newOrdersList>>>'+ newOrdersList);
        System.debug('customerIdSet>>>'+ customerIdSet);
        for(MSD_CORE_HEQ_UserPreference__c userPref: [SELECT Id, MSD_CORE_User__c, MSD_CORE_Accepted_T_C__c FROM MSD_CORE_HEQ_UserPreference__c
                                                      WHERE MSD_CORE_User__c in: customerIdSet]){
                                                          customerTNCMap.put(userPref.MSD_CORE_User__c, userPref.MSD_CORE_Accepted_T_C__c);
                                                      }
        
        return customerTNCMap;
    }

    private static map<Id, MSD_CORE_HEQ_Order__c> getCustomerOrderMap(map<Id, MSD_CORE_HEQ_Order__c> newOrderMap){
        map<Id, MSD_CORE_HEQ_Order__c> customerOrderMap = new map<Id, MSD_CORE_HEQ_Order__c>();
        map<Id, boolean> customerTnCMap = getCustomerTnCMap(newOrderMap.values());
        for(Id ordId : newOrderMap.keyset()){
            MSD_CORE_HEQ_Order__c ord = newOrderMap.get(ordId);
            Id custId = ord.MSD_CORE_Customer__c;
            if(!customerTnCMap.isEmpty() && customerTnCMap.containsKey(custId)){
                Boolean hasAccepted = customerTnCMap.get(custId);
                if(!hasAccepted){
                    customerOrderMap.put(custId, ord);
                }
            }
        }
        
        return customerOrderMap;
    }
    
    public static void CustomerTandCemail(List<MSD_CORE_HEQ_Order__c> newOrders) {
        // Step 1: Get the map of customers and whether or not they have accepted T&Cs
        Map<Id, Boolean> mapOfCustomerAndTnCAccepted = getCustomerTnCMap(newOrders);
        System.debug('Fetched customer and T&C acceptance map: ' + mapOfCustomerAndTnCAccepted);
        
        // Step 2: Get the set of customer IDs who haven't accepted T&Cs
        Set<Id> customersToEmail = new Set<Id>();
        for (MSD_CORE_HEQ_Order__c order : newOrders) {
            if (mapOfCustomerAndTnCAccepted.containsKey(order.MSD_CORE_Customer__c) &&
                !mapOfCustomerAndTnCAccepted.get(order.MSD_CORE_Customer__c)) {
                    customersToEmail.add(order.MSD_CORE_Customer__c);
                }
        }
        System.debug('Customers who have not accepted T&Cs: ' + customersToEmail);
        
        // Step 3: Get customer emails in bulk using the map
        Map<Id, User> mapOfCustomerAndEmail = new Map<Id, User>(
            [SELECT Id, Email FROM User WHERE Id IN :customersToEmail]
        );
        System.debug('Fetched customer emails: ' + mapOfCustomerAndEmail);
        
        EmailTemplate aeTemplate = emailTemplatesMap.get('HEQ Request to accept T&C to customer');
        
        if (aeTemplate == null) {
            System.debug('Email Template not found for TandC registered email.');
            return;
        }
        
        System.debug('Fetched Email Template for TandC registered: ' + aeTemplate.Id);
        
        // Step 5: Prepare a list to store emails to be sent
        List<Messaging.SingleEmailMessage> lstOfEmailsToBeSent = new List<Messaging.SingleEmailMessage>();
        System.debug('Initialized email list to send: ' + lstOfEmailsToBeSent);
        
        // Step 6: Loop through each customer who has not accepted T&Cs
        Map<Id, List<MSD_CORE_HEQ_Order__c>> customerOrderMap = new Map<Id, List<MSD_CORE_HEQ_Order__c>>();
        
        Set<Id> requestorIds = new Set<Id>();
        for (MSD_CORE_HEQ_Order__c order : newOrders) {
            if (order.MSD_CORE_Requestor__c != null) {
                requestorIds.add(order.MSD_CORE_Requestor__c);
            }
        }
        
        Map<Id, User> requestorUsers = new Map<Id, User>(
            [SELECT Id, FirstName, LastName, Email FROM User WHERE Id IN :requestorIds]
        );
        
        // Group orders by customer
        for (MSD_CORE_HEQ_Order__c order : newOrders) {
            if (customersToEmail.contains(order.MSD_CORE_Customer__c)) {
                if (!customerOrderMap.containsKey(order.MSD_CORE_Customer__c)) {
                    customerOrderMap.put(order.MSD_CORE_Customer__c, new List<MSD_CORE_HEQ_Order__c>());
                }
                customerOrderMap.get(order.MSD_CORE_Customer__c).add(order);
            }
        }
        System.debug('Grouped orders by customer: ' + customerOrderMap);
        
        // Step 7: Send the email for each customer
        for (Id customerId : customerOrderMap.keySet()) {
            List<MSD_CORE_HEQ_Order__c> orders = customerOrderMap.get(customerId);
            
            // Get the email for this customer from the map
            String customerEmail = mapOfCustomerAndEmail.containsKey(customerId) ? mapOfCustomerAndEmail.get(customerId).Email : null;
            
            // Only proceed if the customer has an email address
            if (customerEmail != null) {
                try {
                    System.debug('Preparing email for customer ID: ' + customerId + ' with email: ' + customerEmail);
                    
                    // Combine order details for all orders of the customer
                    String orderNumbers = '';
                    String orderIds = '';
                    for (MSD_CORE_HEQ_Order__c order : orders) {
                        orderNumbers += (order.Name != null ? order.Name : '') + ', ';
                        orderIds += order.Id + ', ';
                    }
                    
                    // Clean up the order numbers and order IDs (remove trailing commas)
                    orderNumbers = orderNumbers.removeEnd(', ');
                    orderIds = orderIds.removeEnd(', ');
                    
                    System.debug('Order numbers for customer ' + customerId + ': ' + orderNumbers);
                    System.debug('Order IDs for customer ' + customerId + ': ' + orderIds);
                    
                    // Retrieve requestor details from the first order (assuming same requestor for all orders of this customer)
                    MSD_CORE_HEQ_Order__c firstOrder = orders[0];
                    User requestorUser = requestorUsers.get(firstOrder.MSD_CORE_Requestor__c);
                    
                    String aeName = (requestorUser.FirstName != null ? requestorUser.FirstName : '') + 
                        (requestorUser.LastName != null ? ' ' + requestorUser.LastName : '');
                    
                    // Get the Email for aeEmail
                    String aeEmail = (requestorUser.Email != null) ? requestorUser.Email : '';
                    String btnname = 'Review Attestation';
                    
                    // Customize the email body with dynamic content
                    String emailBody = aeTemplate.HtmlValue
                        .replace('{aeName}', aeName)
                        .replace('{aeEmail}', aeEmail)
                        .replace('{orderNum}', orderNumbers)
                        .replace('{orderIds}', orderIds)
                        .replace('{privacyLink}', '<a href="' + System.Label.MSD_CORE_HEQ_PrivacyLink + '">Merck Privacy Statement</a>')
                        .replace('{AcceptBtn}', 
                                 (String.isNotBlank(System.Label.MSD_CORE_HEQ_Customer_Button) 
                                  ? '<a href="' + System.Label.MSD_CORE_HEQ_Customer_Button + '" style="display: inline-block; color: #FFFFFF; text-decoration: none; font-size: 14px; font-weight: 700 !important; line-height: 20px; text-align: center; background-color: #00857C; padding: 8px 16px !important; border-radius: 5px; font-family: Arial !important;">' + btnname + '</a>' 
                                  : ''));
                    
                    System.debug('Email Body for customer ' + customerId + ': ' + emailBody);
                    
                    // Customize the email subject
                    String emailSubject = aeTemplate.Subject.replace('{aeName}', aeName);
                    System.debug('Email Subject for customer ' + customerId + ': ' + emailSubject);
                    
                    // Create the email message
                    Messaging.SingleEmailMessage emailMessageToBeSent = new Messaging.SingleEmailMessage();
                    emailMessageToBeSent.setToAddresses(new String[] { customerEmail });
                    emailMessageToBeSent.setHtmlBody(emailBody);
                    emailMessageToBeSent.setSubject(emailSubject);
                    emailMessageToBeSent.setSaveAsActivity(false);
                    
                    // Add the email to the list
                    lstOfEmailsToBeSent.add(emailMessageToBeSent);
                    System.debug('Email added to the send list for customer ' + customerId);
                } catch (Exception e) {
                    System.debug('Error processing order for customer ' + customerId + ': ' + e.getMessage());
                    System.debug('Error processing order for customer ' + customerId + ': ' + e.getLineNumber());
                }
            } else {
                System.debug('No email found for customer ID ' + customerId);
            }
        }
        
        // Step 8: Send all emails in bulk
        if (!lstOfEmailsToBeSent.isEmpty()) {
            System.debug('Sending ' + lstOfEmailsToBeSent.size() + ' emails...');
            sendEmailBulkified(lstOfEmailsToBeSent);
        } else {
            System.debug('No emails to send.');
        }
    }
    
    public static void UnregisteredTandCemail(List<MSD_CORE_HEQ_Order__c> newOrders) {
        System.debug('UnregisteredTandCemail called');
        // Step 1: Gather all unique account IDs
        Set<Id> accountIds = new Set<Id>();
        for (MSD_CORE_HEQ_Order__c order : newOrders) {
            if (order.MSD_CORE_Account__c != null) {
                accountIds.add(order.MSD_CORE_Account__c);
            }
        }
        
        // Step 2: Query all Accounts with IsCustomerPortal__c = false
        Map<Id, Account> accountsWithNoPortal = new Map<Id, Account>(
            [SELECT Id, IsCustomerPortal FROM Account WHERE Id IN :accountIds AND IsCustomerPortal = false]
        );
        
        System.debug('accountsWithNoPortal called' + accountsWithNoPortal);
        map<Id, MSD_CORE_HEQ_UserPreference__c> unRegUserPrefMap = MSD_CORE_HEQ_UnregisteredCustomerHandler.getUnRegisteredUserPrefRecords();
        
        // Step 3: Get customer emails using the related account IDs
        Set<Id> customersToEmail = new Set<Id>();
        for (MSD_CORE_HEQ_Order__c order : newOrders) {
            if (accountsWithNoPortal.containsKey(order.MSD_CORE_Account__c)) {
                MSD_CORE_HEQ_UserPreference__c unRegUserPrefRecord = unRegUserPrefMap.get(order.MSD_CORE_Account__c);
                Boolean unRegUserTnCAccepted =  unRegUserPrefRecord != Null && unRegUserPrefRecord.MSD_CORE_Accepted_T_C__c;
                if(!unRegUserTnCAccepted){
                    customersToEmail.add(order.MSD_CORE_Account__c);
                }                
            }
        }
        
        System.debug('customersToEmail called' + customersToEmail);
        
        // Step 4: Query user emails for the customers who need to be emailed
        Map<Id, Account> mapOfCustomerAndEmail = new Map<Id, Account>(
            [SELECT Id, name, PersonEmail, MSD_CORE_HEQ_Email__c FROM Account WHERE Id IN :customersToEmail]
        );
        System.debug('mapOfCustomerAndEmail called' + mapOfCustomerAndEmail);        
        
        
        // Retrieve the email template for unregistered T&C acceptance
        EmailTemplate aeTemplate = emailTemplatesMap.get('HEQ Request to accept T&C to customer');
        if (aeTemplate == null) {
            System.debug('Email Template not found for Unregistered TandC email.');
            return;
        }
        
        // Step 5: Prepare a map to store the order numbers and IDs for each customer
        Map<Id, String> customerOrderNumbers = new Map<Id, String>();
        Map<Id, String> customerOrderIds = new Map<Id, String>();
        
        for (MSD_CORE_HEQ_Order__c order : newOrders) {
            if (accountsWithNoPortal.containsKey(order.MSD_CORE_Account__c)) {
                String orderNumbers = customerOrderNumbers.get(order.MSD_CORE_Account__c);
                String orderIds = customerOrderIds.get(order.MSD_CORE_Account__c);
                
                orderNumbers = (orderNumbers == null ? '' : orderNumbers) + (order.Name != null ? order.Name : '') + ', ';
                orderIds = (orderIds == null ? '' : orderIds) + order.Id + ', ';
                
                customerOrderNumbers.put(order.MSD_CORE_Account__c, orderNumbers);
                customerOrderIds.put(order.MSD_CORE_Account__c, orderIds);
            }
        }
        
        // Step 6: Loop through customers to send emails
        List<Messaging.SingleEmailMessage> lstOfEmailsToBeSent = new List<Messaging.SingleEmailMessage>();
        
        Set<Id> requestorIds = new Set<Id>();
        for (MSD_CORE_HEQ_Order__c order : newOrders) {
            if (order.MSD_CORE_Requestor__c != null) {
                requestorIds.add(order.MSD_CORE_Requestor__c);
            }
        }
        
        Map<Id, User> requestorUsers = new Map<Id, User>(
            [SELECT Id, FirstName, LastName, Email FROM User WHERE Id IN :requestorIds]
        );
        
        // Iterate over the customers that need to be emailed
        for (Id customerId : customersToEmail) {
            // Get the email for this customer
            Account customer = mapOfCustomerAndEmail.get(customerId);
            String customerEmail = customer != null ? customer.MSD_CORE_HEQ_Email__c : null; 
            
            if (customerEmail != null) {
                try {
                    // Combine order details for all orders of the customer
                    String orderNumbers = customerOrderNumbers.get(customerId);
                    String orderIds = customerOrderIds.get(customerId);
                    
                    // Retrieve requestor details from the first order
                    MSD_CORE_HEQ_Order__c firstOrder = null;
                    for (MSD_CORE_HEQ_Order__c order : newOrders) {
                        if (order.MSD_CORE_Account__c == customerId) {
                            firstOrder = order;
                        }
                    }
                    
                    if (firstOrder != null) {
                        User requestorUser = requestorUsers.get(firstOrder.MSD_CORE_Requestor__c);
                        
                        String aeName = (requestorUser.FirstName != null ? requestorUser.FirstName : '') + 
                            (requestorUser.LastName != null ? ' ' + requestorUser.LastName : '');
                        
                        // Get the Email for aeEmail
                        String aeEmail = (requestorUser.Email != null) ? requestorUser.Email : '';
                        
                        
                        // Customize the email body with dynamic content
                        String emailBody = aeTemplate.HtmlValue
                            .replace('{aeName}', aeName)
                            .replace('{aeEmail}', aeEmail)
                            .replace('{orderNum}', orderNumbers)
                            .replace('{privacyLink}', '<a href="' + System.Label.MSD_CORE_HEQ_PrivacyLink + '">Merck Privacy Statement</a>')
                            // .replace('{AcceptBtn}', 
                            //          ('<a href="' + System.Label.MSD_CORE_HEQ_Site_URL + '/unregistered-terms-and-conditions?Id=' 
                            //           + EncodingUtil.urlEncode(MSD_CORE_HEQ_UnregisteredCustomerHandler.getEncryptedAccountId(String.valueOf(customerId)), 'UTF-8')
                            //            + '&orderId=' + EncodingUtil.urlEncode(String.valueOf(orderIds), 'UTF-8') 
                            //           + '" style="display: inline-block; color: #FFFFFF; text-decoration: none; font-size: 14px; font-weight: 700 !important; line-height: 20px; text-align: center; background-color: #00857C; padding: 8px 16px !important; border-radius: 5px; font-family: Arial !important;">' 
                            //           + 'Review Attestation' + '</a>'));
                            .replace('{AcceptBtn}', 
                                    '<table role="presentation" border="0" cellpadding="0" cellspacing="0" align="left">' +
                                    '<tr>' +
                                        '<td align="left" bgcolor="#00857C" style="border-radius: 5px;">' +
                                        '<table role="presentation" border="0" cellpadding="0" cellspacing="0">' +
                                            '<tr>' +
                                            '<td align="left" style="padding: 8px 16px; border-radius: 5px;">' +
                                                '<a href="' + System.Label.MSD_CORE_HEQ_Site_URL + '/unregistered-terms-and-conditions?Id=' 
                                                    + EncodingUtil.urlEncode(MSD_CORE_HEQ_UnregisteredCustomerHandler.getEncryptedAccountId(String.valueOf(customerId)), 'UTF-8')
                                                    + '&orderId=' + EncodingUtil.urlEncode(String.valueOf(orderIds), 'UTF-8') 
                                                    + '" style="font-family: Arial, sans-serif; font-size: 14px; font-weight: bold; line-height: 20px; text-decoration: none; color: #ffffff; display: block;">' 
                                                    + 'Review Attestation' +
                                                '</a>' +
                                            '</td>' +
                                            '</tr>' +
                                        '</table>' +
                                        '</td>' +
                                    '</tr>' +
                                    '</table>'
                                );
                                
                            System.debug('emailBody===>>' +emailBody);
                        
                        // Customize the email subject
                        String emailSubject = aeTemplate.Subject.replace('{aeName}', aeName);
                        
                        // Create the email message
                        Messaging.SingleEmailMessage emailMessageToBeSent = new Messaging.SingleEmailMessage();
                        emailMessageToBeSent.setToAddresses(new String[] { customerEmail });
                        emailMessageToBeSent.setHtmlBody(emailBody);
                        emailMessageToBeSent.setSubject(emailSubject);
                        emailMessageToBeSent.setSaveAsActivity(false);
                        
                        // Add the email to the list
                        lstOfEmailsToBeSent.add(emailMessageToBeSent);
                    }
                } catch (Exception e) {
                    System.debug('Error processing order for customer (Account) ' + customerId + ': ' + e.getMessage());
                }
            } else {
                System.debug('No email found for customer (Account) ' + customerId);
            }
        }
        
        // Step 7: Send all emails
        if (!lstOfEmailsToBeSent.isEmpty()) {
            System.debug('Sending ' + lstOfEmailsToBeSent.size() + ' emails...');
            sendEmailBulkified(lstOfEmailsToBeSent);
        } else {
            System.debug('No emails to send.');
        }
    }

    private static void sendEmailsForRegisteredCustomerTandCAcceptance(List<MSD_CORE_HEQ_Order__c> orders) {
        System.debug('sendEmailsForRegisteredCustomerTandCAcceptance - Processing orders: ' + orders.size());
        
        try {
            // List to collect the emails
            List<Messaging.SingleEmailMessage> lstOfEmailsToBeSent = new List<Messaging.SingleEmailMessage>();
            
            // Fetch the Email Template for registered customer and T&C acceptance
            EmailTemplate tcTemplate = emailTemplatesMap.get('HEQ T&C acceptance confirmation to customer');
            
            // If the template is not found, log and return
            if (tcTemplate == null) {
                System.debug('Email Template not found for T&C acceptance notification.');
                return;
            }
            
            System.debug('Fetched Email Template for T&C acceptance: ' + tcTemplate.Id);
            
            // Loop through the orders
            for (MSD_CORE_HEQ_Order__c order : orders) {
                // Skip orders with missing account details
                if (order.MSD_CORE_Account__c == null ||
                    order.MSD_CORE_Account__r == null ||
                    String.isEmpty(order.MSD_CORE_Account__r.MSD_CORE_HEQ_Email__c)) {
                        System.debug('Skipping order due to missing account email: ' + order.Id);
                        continue;
                    }
                
                String accountEmail = order.MSD_CORE_Account__r.MSD_CORE_HEQ_Email__c != null ? order.MSD_CORE_Account__r.MSD_CORE_HEQ_Email__c : '';
                
                // Construct the dynamic email body
                String emailBody = tcTemplate.HtmlValue
                    .replace('{privacyLink}', '<a href="' + System.Label.MSD_CORE_HEQ_PrivacyLink + '">Merck Privacy Statement</a>');
                String aeName = (order.MSD_CORE_Requestor__r.FirstName != null ? order.MSD_CORE_Requestor__r.FirstName : '') + 
                            (order.MSD_CORE_Requestor__r.LastName != null ? ' ' + order.MSD_CORE_Requestor__r.LastName : '');
                
                emailBody = emailBody.replace('{aeName}', aeName);
                // Customize the email subject
                String formattedSubject = tcTemplate.Subject;
                
                // Create the email message
                Messaging.SingleEmailMessage emailMessageToBeSent = new Messaging.SingleEmailMessage();
                emailMessageToBeSent.setToAddresses(new String[] { accountEmail });
                emailMessageToBeSent.setHtmlBody(emailBody);
                emailMessageToBeSent.setSubject(formattedSubject);
                emailMessageToBeSent.setSaveAsActivity(false);
                
                // Add the email to the list
                lstOfEmailsToBeSent.add(emailMessageToBeSent);
            }
            
            // Step 7: Send all emails
            if (!lstOfEmailsToBeSent.isEmpty()) {
                System.debug('Sending ' + lstOfEmailsToBeSent.size() + ' emails...');
                sendEmailBulkified(lstOfEmailsToBeSent);
            } else {
                System.debug('No emails to send.');
            }
        } catch (Exception e) {
            System.debug('Error sending email for registered customer T&C acceptance: ' + e.getMessage() + ' (Line: ' + e.getLineNumber() + ')');
        }
    }
    
    private static void sendEmailsForUnregisteredCustomerTandCAcceptance(List<MSD_CORE_HEQ_Order__c> orders) {
        System.debug('sendEmailsForUnregisteredCustomerTandCAcceptance - Processing orders: ' + orders.size());
        
        try {
            // List to collect the emails
            List<Messaging.SingleEmailMessage> lstOfEmailsToBeSent = new List<Messaging.SingleEmailMessage>();
            
            // Fetch the Email Template for unregistered customer and T&C acceptance
            EmailTemplate tcTemplate = emailTemplatesMap.get('HEQ T&C acceptance confirmation to unregistered customer');
            
            // If the template is not found, log and return
            if (tcTemplate == null) {
                System.debug('Email Template not found for T&C acceptance notification.');
                return;
            }
            
            System.debug('Fetched Email Template for T&C acceptance: ' + tcTemplate.Id);
            
            // Loop through the orders
            for (MSD_CORE_HEQ_Order__c order : orders) {
                // Skip orders with missing account details
                if (order.MSD_CORE_Account__c == null ||
                    order.MSD_CORE_Account__r == null ||
                    String.isEmpty(order.MSD_CORE_Account__r.MSD_CORE_HEQ_Email__c)) {
                        System.debug('Skipping order due to missing account email: ' + order.Id);
                        continue;
                    }
                
                String accountEmail = order.MSD_CORE_Account__r.MSD_CORE_HEQ_Email__c != null ? order.MSD_CORE_Account__r.MSD_CORE_HEQ_Email__c : '';
                
                // Construct the dynamic email body
                String emailBody = tcTemplate.HtmlValue
                    .replace('{privacyLink}', '<a href="' + System.Label.MSD_CORE_HEQ_PrivacyLink + '">Merck Privacy Statement</a>');
                String aeName = (order.MSD_CORE_Requestor__r.FirstName != null ? order.MSD_CORE_Requestor__r.FirstName : '') + 
                            (order.MSD_CORE_Requestor__r.LastName != null ? ' ' + order.MSD_CORE_Requestor__r.LastName : '');
                
                emailBody = emailBody.replace('{aeName}', aeName);
                // Customize the email subject
                String formattedSubject = tcTemplate.Subject;
                
                // Create the email message
                Messaging.SingleEmailMessage emailMessageToBeSent = new Messaging.SingleEmailMessage();
                emailMessageToBeSent.setToAddresses(new String[] { accountEmail });
                emailMessageToBeSent.setHtmlBody(emailBody);
                emailMessageToBeSent.setSubject(formattedSubject);
                emailMessageToBeSent.setSaveAsActivity(false);
                
                // Add the email to the list
                lstOfEmailsToBeSent.add(emailMessageToBeSent);
            }
            
            // Step 7: Send all emails
            if (!lstOfEmailsToBeSent.isEmpty()) {
                System.debug('Sending ' + lstOfEmailsToBeSent.size() + ' emails...');
                sendEmailBulkified(lstOfEmailsToBeSent);
            } else {
                System.debug('No emails to send.');
            }
        } catch (Exception e) {
            System.debug('Error sending email for unregistered customer T&C acceptance: ' + e.getMessage() + ' (Line: ' + e.getLineNumber() + ')');
        }
    }
    
    private static void sendEmailsForRequestorTandCAcceptance(List<MSD_CORE_HEQ_Order__c> orders) {
        System.debug('sendEmailsForRequestorTandCAcceptance - Processing orders: ' + orders.size());
        
        try {
            // List to collect the emails
            List<Messaging.SingleEmailMessage> lstOfEmailsToBeSent = new List<Messaging.SingleEmailMessage>();
            
            // Fetch the Email Template for requestor and T&C acceptance
            EmailTemplate requestorTcTemplate = emailTemplatesMap.get('HEQ T&C acceptance confirmation to AE');
            
            // If the template is not found, log and return
            if (requestorTcTemplate == null) {
                System.debug('Email Template not found for Requestor T&C acceptance notification.');
                return;
            }
            
            System.debug('Fetched Email Template for Requestor T&C acceptance: ' + requestorTcTemplate.Id);
            
            // Loop through the orders
            for (MSD_CORE_HEQ_Order__c order : orders) {
                // Skip orders with missing requestor details
                if (order.MSD_CORE_Requestor__c == null ||
                    order.MSD_CORE_Requestor__r == null ||
                    String.isEmpty(order.MSD_CORE_Requestor__r.Email)) {
                        System.debug('Skipping order due to missing requestor email: ' + order.Id);
                        continue;
                    }
                
                // Get the account information (First Name, Last Name, and Email)
                String firstName = order.MSD_CORE_Account__r.FirstName != null ? order.MSD_CORE_Account__r.FirstName : '';
                String lastName = order.MSD_CORE_Account__r.LastName != null ? order.MSD_CORE_Account__r.LastName : '';
                String requestorEmail = order.MSD_CORE_Requestor__r.Email;
                String requestorFirstName = order.MSD_CORE_Requestor__r.FirstName != null ? order.MSD_CORE_Requestor__r.FirstName : '';
                String requestorLastName = order.MSD_CORE_Requestor__r.LastName != null ? order.MSD_CORE_Requestor__r.LastName : '';
                
                // Construct the dynamic email body
                String emailBody = requestorTcTemplate.HtmlValue
                    .replace('{privacyLink}', '<a href="' + System.Label.MSD_CORE_HEQ_PrivacyLink + '">Merck Privacy Statement</a>')
                    .replace('{customerName}', firstName + ' ' + lastName)
                    .replace('{aeName}', requestorFirstName + ' ' + requestorLastName);
                
                String formattedSubject = requestorTcTemplate.Subject;
                formattedSubject = formattedSubject.replace('{CustomerName}', firstName + ' ' + lastName);
                
                // Create the email message
                Messaging.SingleEmailMessage emailMessageToBeSent = new Messaging.SingleEmailMessage();
                emailMessageToBeSent.setToAddresses(new String[] { requestorEmail });
                emailMessageToBeSent.setHtmlBody(emailBody);
                emailMessageToBeSent.setSubject(formattedSubject);
                emailMessageToBeSent.setSaveAsActivity(false);
                
                // Add the email to the list
                lstOfEmailsToBeSent.add(emailMessageToBeSent);
            }
            
            // Step 7: Send all emails
            if (!lstOfEmailsToBeSent.isEmpty()) {
                System.debug('Sending ' + lstOfEmailsToBeSent.size() + ' emails...');
                sendEmailBulkified(lstOfEmailsToBeSent);
            } else {
                System.debug('No emails to send.');
            }
        } catch (Exception e) {
            System.debug('Error sending email for Requestor T&C acceptance: ' + e.getMessage() + ' (Line: ' + e.getLineNumber() + ')');
        }
    }
        
    public static void sendEmailBulkified(List<Messaging.SingleEmailMessage> lstOfEmailsToBeSent) {
        try {
            MSD_CORE_HEQ_Portal_Setting__mdt[] heqSettings = [select id, MSD_CORE_HEQ_ORG_Wide_Address__c, DeveloperName from MSD_CORE_HEQ_Portal_Setting__mdt where DeveloperName='MSD_CORE_Health_EQ_Portal'];
            String orgwideadd = heqSettings[0].MSD_CORE_HEQ_ORG_Wide_Address__c;
            List<Messaging.SingleEmailMessage> lstOfMainEmailsToBeSent = new List<Messaging.SingleEmailMessage>();
            List<OrgWideEmailAddress> owea = [SELECT Id FROM OrgWideEmailAddress WHERE Address = :orgwideadd];
            if (owea.size()>0) {
                for(Messaging.SingleEmailMessage emailRec: lstOfEmailsToBeSent) {
                    emailRec.setOrgWideEmailAddressId(owea[0].Id);
                    lstOfMainEmailsToBeSent.add(emailRec);
                }                
            }            
            Messaging.sendEmail(lstOfMainEmailsToBeSent);
        } catch (Exception e) {
            System.debug('Error sending email: ' + e.getMessage() + ' (Line: ' + e.getLineNumber() + ')');
        }
    }
    
}