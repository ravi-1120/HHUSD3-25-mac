Public without sharing class PDS_EmailController{
    
    @InvocableMethod(label = 'PDS send email with attachements'
                     description = 'Handles sending emails with attachments based on the request status')
    public static void sendEmailWithAttachment(List < emailProperties > emailProperties) {
        Id recordId = emailProperties[0].recordId;
        String toAddList = emailProperties[0].emailList;
        String docList = emailProperties[0].docList;
        Boolean emailService = emailProperties[0].emailService;
        String emailName = emailProperties[0].emailTemplateName;
        try{
            System.debug('emailName ' + emailName);
            //Retrieve doc names from metadata to be attached in email
            PDS_Application_Setting__mdt[] pdsSettings = [select id,PDS_EmailService_Address__c,DeveloperName from PDS_Application_Setting__mdt where DeveloperName='MDP_Flow_Settings'];
            
            List<String> multiDocs = new List<String>();
            
            if (docList.contains(',')) {
                for (String title : docList.split(',')) {
                    multiDocs.add('ContentDocument.Title LIKE \'%' + title.trim() + '%\'');
                }
            } else {
                multiDocs.add('ContentDocument.Title LIKE \'%' + docList.trim() + '%\'');
            }
            
            String query = 'SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = \'' + recordId + '\' AND (' + String.join(multiDocs, ' OR ') + ') ORDER BY ContentDocument.LastModifiedDate DESC';
            
            List<ContentDocumentLink> contentDocumentLinks = Database.query(query);
            System.debug('contentDocumentLinks'+contentDocumentLinks);
            
            if (!contentDocumentLinks.isEmpty()) {
                Set<Id> contentDocumentIds = new Set<Id>();
                for (ContentDocumentLink link : contentDocumentLinks) {
                    contentDocumentIds.add(link.ContentDocumentId);
                }
                
                // Query ContentVersions related to the ContentDocumentIds
                List<ContentVersion> contentVersions = [SELECT Id, Title, VersionData,FileType,FileExtension FROM ContentVersion WHERE ContentDocumentId IN :contentDocumentIds];
                
                PDS_Donation_Request__c request = [SELECT Id, Name, RecordType.Name,PDS_Applicant_Name__c, PDS_Approver__c, PDS_Approver__r.Name, PDS_Reviewer__r.Name, PDS_Approver__r.Email, PDS_Total_Donation_Value__c, PDS_Donation_Request_Status__c, PDS_Donee__r.Name,PDS_Donee__r.Formatted_Name_vod__c,PDS_Customer_Order_Number__c,PDS_Application_Number__c,PDS_Regional_Manager_Name__c,PDS_Requestor_Name__c,
                                                   PDS_Country__c,PDS_Region__c,(SELECT PDS_Country__c FROM Product_Line_Items__r) 
                                                   FROM PDS_Donation_Request__c WHERE Id =: recordId LIMIT 1];

                Set<String> countryNames = new Set<String>();
                Set<String> productNames = new Set<String>();

                List<PDS_Product_Line_Item__c> productLineItems = [SELECT Id, PDS_Country__c, PDS_Product__r.Name, PDS_Total_Market_Value__c,PDS_Product_Name__c,PDS_Product_SIze__c,PDS_Quantity__c,PDS_Total_SIC__c
                                                                FROM PDS_Product_Line_Item__c
                                                                WHERE PDS_Donation_Request__c = :recordId AND PDS_Shipping_Status__c != 'Cancelled'] ;

                for (PDS_Product_Line_Item__c item : productLineItems) {
                    if (item.PDS_Country__c != null) {
                        countryNames.add(item.PDS_Country__c);
                    }
                    if (item.PDS_Product__r != null && item.PDS_Product__r.Name != null) {
                        productNames.add(item.PDS_Product__r.Name);
                    }
                }

                String countryNamesStr = countryNames.size() == 1 ? new List<String>(countryNames)[0] : String.join(new List<String>(countryNames), ', ');
                String productNamesStr = productNames.size() == 1 ? new List<String>(productNames)[0] : String.join(new List<String>(productNames), ', ');
                
                /*List<ProcessInstanceWorkitem> pi = [SELECT Id, ActorId, ProcessInstance.Status FROM ProcessInstanceWorkitem WHERE ProcessInstance.TargetObjectId =: recordId AND ProcessInstance.Status = 'Pending']; 
                String processInstanceStepURL = Label.PDS_ApprovalProcessURL;
                String approvalProcessURL;
                if(!pi.isEmpty()){
                    approvalProcessURL = processInstanceStepURL +pi[0].Id;
                }*/
                
                //Send an email if there are documents available
                if (!contentVersions.isEmpty()) {
                    Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                    List<Messaging.EmailFileAttachment> emailAttachments = new List<Messaging.EmailFileAttachment>();
                    System.debug('To Emails Flow ' + toAddList);
                    List < String > toAddresses;
                    if (toAddList.contains(',')) {
                        toAddresses = toAddList.split(',');
                    } else {
                        toAddresses = new List < String > {toAddList};
                            }
                    System.debug('To Emails ' + toAddresses);
                    
                    email.setToAddresses(toAddresses);
                    String emailBody = '';
                    //Email Header
                    emailBody +='<table width="70%" cellpadding="10" cellspacing="0" border="0" style="background: #F4FAF8; color:white;font-family: Arial; font-size: 12px;font-weight: 400; text-align: center;">'+
                        '<tr><td><table width="100%" cellpadding="0" cellspacing="5" border="0" style="text-align: center;">'+
                        '<tr><td><img src="https://msdlogin.my.salesforce.com/servlet/servlet.ImageServer?id=015UW000002PDlh&oid=00DU0000000IRl9&lastMod=1720831020000" width="20%" height="20%"/></td></tr>'+
                        '</table></td></tr></table>';
                    
                    if(emailName == 'Process Shipping'){
                        // email.setSubject('Request for shipment processing, Auth # '+request.Name);
                        email.setSubject('MECTIZAN: '+ request.PDS_Customer_Order_Number__c +', Application #'+request.PDS_Application_Number__c+','+' '+ countryNamesStr); //E2EAD-316
                        List<OrgWideEmailAddress> orgWideEmailAddresses = [SELECT Id, Address FROM OrgWideEmailAddress WHERE Address = 'medsmessaging@merck.com' LIMIT 1];
                        if (orgWideEmailAddresses.size() > 0) {
                            email.setOrgWideEmailAddressId(orgWideEmailAddresses[0].Id);
                        }
                        String country = request.Product_Line_Items__r.size() > 0 ? request.Product_Line_Items__r[0].PDS_Country__c : '[]';
                        emailBody +='<table width="70%" style="background: #fff; font-family: Arial; font-size: 14px;font-weight: 400; text-align: left;" cellpadding="20" cellspacing="0" border="0">'+
                            '<tr><td>'+
                            '<table cellpadding="0" cellspacing="12" border="0">'+
                            '<tr><td>Hello everyone,</td></tr>'+
                            '<tr><td>Please find attached documents per the approved  MECTIZAN donation for '+country+'. The name of the donee is '+request.PDS_Donee__r.Formatted_Name_vod__c+'.</td></tr>'+
                            '<tr><td>Best regards,<br/>MEDs Automated Notification System</td></tr>'+
                            '</table>'+
                            '</td></tr>'+
                            '</table>';
                    }else if(emailName == 'Approval'){
                        Decimal totalValue=0.00;
                        if(request.RecordType.Name == 'MDP'){
                            email.setSubject('Proposed Donation- Auth # '+request.Name);
                            totalValue = productLineItems.size() > 0 ? productLineItems[0].PDS_Total_SIC__c : 0;
                        }else{
                            email.setSubject('Request Approval - Auth # '+request.Name);
                            // totalValue = request.PDS_Total_Donation_Value__c;
                            //totalValue = request.PDS_Total_Donation_Values__c;
                            Decimal totalSIC = 0;
                            for (PDS_Product_Line_Item__c item : productLineItems) {
                                if (item.PDS_Total_SIC__c != null) {
                                    totalSIC += item.PDS_Total_SIC__c;
                                }
                            }
                            totalValue = totalSIC;
                        }
                        List<OrgWideEmailAddress> orgWideEmailAddresses = [SELECT Id, Address FROM OrgWideEmailAddress WHERE Address = 'medsmessaging@merck.com' LIMIT 1];
                        if (orgWideEmailAddresses.size() > 0) {
                            email.setOrgWideEmailAddressId(orgWideEmailAddresses[0].Id);
                        }
                        String totalValueString1 = String.valueOf(totalValue);
						String totalValueDecimalPart = '';

						Integer totalValueDecimalIndex = totalValueString1.indexOf('.');
						if (totalValueDecimalIndex != -1) {
						    totalValueDecimalPart = '.' + totalValueString1.substring(totalValueDecimalIndex + 1);
						}
						String formattedTotalValue = (totalValue.intValue()).format() + totalValueDecimalPart;
                       	  
                        
                        String emailButtons = '<table border="0" cellpadding="0" cellspacing="0">' +
                        '<tr>' +
                            '<td align="center">' +
                                '<table border="0" cellpadding="0" cellspacing="0" width="60" style="max-width: 60px; height: 30px;">' +
                                    '<tr style="background-color: #00857C;">' +
                                        '<td style="background-color: #00857C; height: 30px;">' +
                                            '<a href="' + System.label.PDS_Portal_URL + '/donation-request/approval-process?status=approve&prid=' + recordId + '" ' +
                                            'style="display: inline-block; color: #FFFFFF; text-decoration: none; font-size: 14px; line-height: 16px; font-weight: 700; letter-spacing: 0.861539px; background-color: #00857C; padding: 6px; border-radius: 5px; font-family: Arial; text-align: center; border: solid 1px #00857C;">' +
                                            'Approve' +
                                            '</a>' +
                                        '</td>' +
                                    '</tr>' +
                                '</table>' +
                            '</td>' +
                            '<td style="width: 10px;">&nbsp;</td>' +
                            '<td align="center">' +
                                '<table border="0" cellpadding="0" cellspacing="0" width="60" style="max-width: 60px; height: 30px;">' +
                                    '<tr style="background-color: #DB1E28;">' +
                                        '<td style="background-color: #DB1E28; height: 30px;">' +
                                            '<a href="' + System.label.PDS_Portal_URL + '/donation-request/approval-process?status=reject&prid=' + recordId + '" ' +
                                            'style="display: inline-block; color: #FFFFFF; text-decoration: none; font-size: 14px; line-height: 16px; font-weight: 700; letter-spacing: 0.861539px; background-color: #DB1E28; padding: 6px; border-radius: 5px; font-family: Arial; text-align: center; border: solid 1px #DB1E28;">' +
                                            'Reject' +
                                            '</a>' +
                                        '</td>' +
                                    '</tr>' +
                                '</table>' +
                            '</td>' +
                        '</tr>' +
                    '</table>';


                        
                    emailBody +='<table width="70%" style="background: #fff; font-family: Arial; font-size: 14px;font-weight: 400; text-align: left;" cellpadding="20" cellspacing="0" border="0">'+
                        '<tr><td>'+
                        '<table cellpadding="0" cellspacing="12" border="0">'+
                        '<tr><td>Hello ' + request.PDS_Approver__r.Name +',</td></tr>'+
                        '<tr><td>Your approval is requested to process the donation of <strong>'+productNamesStr+'</strong> products, as shown on the attached no-charge invoice to <strong>'+request.PDS_Donee__r.Formatted_Name_vod__c+'</strong>, for use in <strong>'+countryNamesStr+'</strong>. Total cost of the material is <strong>US $'+formattedTotalValue+'</strong>.</td></tr>'+
                        '<tr><td>'+emailButtons+'</td></tr>'+
                        '<tr><td>Best regards,<br/>'+request.PDS_Reviewer__r.Name+'</td></tr>'+
                        '</table>'+
                        '</td></tr>'+
                        '</table>';
                        
                    }
                    else if(emailName == 'EDP Pending'){
                        // email.setSubject('New Entity Donation Request \'' + request.Name + '\' - (\'' + request.PDS_Region__c + '\')');
                        email.setSubject('New Entity Donation Request ' + request.Name + ' - (' + request.PDS_Region__c + ')');
                        List<OrgWideEmailAddress> orgWideEmailAddresses = [SELECT Id, Address FROM OrgWideEmailAddress WHERE Address = 'medsmessaging@merck.com' LIMIT 1];
                        if (orgWideEmailAddresses.size() > 0) {
                            email.setOrgWideEmailAddressId(orgWideEmailAddresses[0].Id);
                        }
                        String productTable = '<table border="1" cellpadding="5" cellspacing="0" style="border-collapse: collapse; width: 100%; font-family: Arial; font-size: 14px;">';
                        productTable += '<tr style="background-color: #f2f2f2;"><th style="padding: 8px; text-align: left;">Product Name</th><th style="padding: 8px; text-align: left;">Quantity</th></tr>'; // Table header

                        for (PDS_Product_Line_Item__c item : productLineItems) {
                            productTable += '<tr><td style="padding: 8px;">' + item.PDS_Product_Name__c + '</td><td style="padding: 8px;">' + item.PDS_Quantity__c + '</td></tr>';
                        }
                        productTable += '</table>';
                        emailBody += '<table width="70%" style="background: #fff; font-family: Arial; font-size: 14px;font-weight: 400; text-align: left;" cellpadding="20" cellspacing="0" border="0">' +
                                     '<tr><td><table cellpadding="0" cellspacing="12" border="0">' +
                                     '<tr><td>Dear ' + request.PDS_Regional_Manager_Name__c + ',</td></tr>' +
                                     '<tr><td>This email is to inform you of a new and fully completed product donation concurrence form submitted into the Medicine Entry Donation System (MEDs) for the ' + request.PDS_Region__c + ' region. Please find the details for your awareness.</td></tr>'+
                                     '<tr><td>Kind Regards,<br/><br/>' + 'Medicine Entry Donation System(MEDs)<br/>' + 'Global Impact Investing & Giving<br/>' +'<span style="color: #00857C;font-weight: 700;">Social Impact & Sustainability</span>'   + '</td></tr></table></td></tr></table>';                        
                    
                    }
                    else if(emailName == 'EDP Approval'){
                        email.setSubject('Your Entity Donation request #'+request.Name+' has been concurred:');
                        List<OrgWideEmailAddress> orgWideEmailAddresses = [SELECT Id, Address FROM OrgWideEmailAddress WHERE Address = 'medsmessaging@merck.com' LIMIT 1];
                        if (orgWideEmailAddresses.size() > 0) {
                            email.setOrgWideEmailAddressId(orgWideEmailAddresses[0].Id);
                        }
                        String productTable = '<table border="1" cellpadding="5" cellspacing="0" style="border-collapse: collapse; width: 100%; font-family: Arial; font-size: 14px;">';
                        productTable += '<tr style="background-color: #f2f2f2;"><th style="padding: 8px; text-align: left;">Product Name</th><th style="padding: 8px; text-align: left;">Quantity</th></tr>'; // Table header

                        for (PDS_Product_Line_Item__c item : productLineItems) {
                            productTable += '<tr><td style="padding: 8px;">' + item.PDS_Product_Name__c + '</td><td style="padding: 8px;">' + item.PDS_Quantity__c + '</td></tr>';
                        }
                        productTable += '</table>';
                        emailBody += '<table width="70%" style="background: #fff; font-family: Arial; font-size: 14px;font-weight: 400; text-align: left;" cellpadding="20" cellspacing="0" border="0">' +
                                     '<tr><td><table cellpadding="0" cellspacing="12" border="0">' +
                                     '<tr><td>Dear ' + request.PDS_Requestor_Name__c + ',</td></tr>' +
                                     '<tr><td>Thank you for providing the completed Concurrence Form submission and related due diligence documentation for your planned donation of below products for the country </strong>'+ request.PDS_Country__c + '.</td></tr>' +
                                    '<tr><td>' + productTable + '</td></tr>' + 
                                     '<tr><td>Based on the information you provided, as well as the confirmation of the completion of required due diligence and affirmation of required internal approvals, the Office of Social Impact & Sustainability(OSIS) concurs with this planned one-time donation.</strong></td></tr>' +
                                     '<tr><td>Please keep all the documentation and support to file for record keeping and audit trackability.</strong></td></tr>' +  
                                     '<tr><td>Kind Regards,<br/><br/>' + 'Medicine Entry Donation System(MEDs)<br/>' + 'Global Impact Investing & Giving<br/>' +'<span style="color: #00857C;font-weight: 700;">Social Impact & Sustainability</span>'   + '</td></tr></table></td></tr></table>';                        
                    
                    }
                    else if(emailName == 'EDP Rejected'){
                        email.setSubject('Your Entity Donation request #'+request.Name+' is not concurred:');
                        List<OrgWideEmailAddress> orgWideEmailAddresses = [SELECT Id, Address FROM OrgWideEmailAddress WHERE Address = 'medsmessaging@merck.com' LIMIT 1];
                        if (orgWideEmailAddresses.size() > 0) {
                            email.setOrgWideEmailAddressId(orgWideEmailAddresses[0].Id);
                        }
                        String productTable = '<table border="1" cellpadding="5" cellspacing="0" style="border-collapse: collapse; width: 100%; font-family: Arial; font-size: 14px;">';
                        productTable += '<tr style="background-color: #f2f2f2;"><th style="padding: 8px; text-align: left;">Product Name</th><th style="padding: 8px; text-align: left;">Quantity</th></tr>'; // Table header

                        for (PDS_Product_Line_Item__c item : productLineItems) {
                            productTable += '<tr><td style="padding: 8px;">' + item.PDS_Product_Name__c + '</td><td style="padding: 8px;">' + item.PDS_Quantity__c + '</td></tr>';
                        }
                        productTable += '</table>';
                        emailBody += '<table width="70%" style="background: #fff; font-family: Arial; font-size: 14px;font-weight: 400; text-align: left;" cellpadding="20" cellspacing="0" border="0">' +
                                     '<tr><td><table cellpadding="0" cellspacing="12" border="0">' +
                                     '<tr><td>Dear ' + request.PDS_Requestor_Name__c + ',</td></tr>' +
                                     '<tr><td>Thank you for providing the completed Concurrence Form submission and related due diligence documentation for your planned donation of below products.</strong></td></tr>' +
                                     '<tr><td>' + productTable + '</td></tr>' + 
                                     '<tr><td>Based on the information you provided,the Office of Social Impact & Sustainability(OSIS) is not able to provide concurrence for this potential donation at this time.</strong></td></tr>' +
                                     '<tr><td>If you have any questions or need additional clarification,please reach out to Maria Verbanac(maria.verbanac@merck.com) Global Impact Investing & Giving/OSIS for further information.</strong></td></tr>' +  
                                     '<tr><td>Kind Regards,<br/><br/>' + 'Medicine Entry Donation System(MEDs)<br/>' + 'Global Impact Investing & Giving<br/>' +'<span style="color: #00857C;font-weight: 700;">Social Impact & Sustainability</span>' + '</td></tr></table></td></tr></table>';                      
                    
                    }
                    else{
                        email.setSubject('('+request.Name+')');
                        emailBody = '<Placeholder body>';
                    }
                    
                    //Email Footer
                    emailBody +='<table width="70%" style="background: #00857C;  color:white;font-family: Arial; font-size: 12px;font-weight: 400; text-align: left;" cellpadding="10" cellspacing="0" border="0">'+
                        '<tr><td>'+
                        '<table cellpadding="0" cellspacing="5" border="0">'+
                        '<tr><td><img src="https://msdlogin.my.salesforce.com/servlet/servlet.ImageServer?id=015UW000002PDli&oid=00DU0000000IRl9&lastMod=1720831020000" width="100" height="35"/></td></tr>'+
                        // '<tr><td style="color:white;">Copyright © 2025 Merck & Co., Inc., Rahway, NJ USA, and its affiliates. All rights reserved.</td></tr>'+
                        '<tr><td style="color:white;">Copyright © ' + DateTime.now().year() + ' Merck & Co., Inc., Rahway, NJ USA, and its affiliates. All rights reserved.</td></tr>'+
                        // '<tr><td style="color:white;">'+PDS_Utility.getCopyrightLabel()+'</td></tr>'+
                        '</table>'+
                        '</td></tr>'+
                        '</table>';
                    
                    email.setHtmlBody(emailBody);
                    
                    //Add reply to address when enabling approve via email functionality
                    if(emailService != false){
                        email.setReplyTo(pdsSettings[0].PDS_EmailService_Address__c);   
                    }
                    
                    // for (ContentVersion contentVersion : contentVersions) {
                    //     Messaging.EmailFileAttachment emailAttachment = new Messaging.EmailFileAttachment();
                    //     emailAttachment.setFileName(contentVersion.Title +'.' + contentVersion.FileExtension;);
                    //     emailAttachment.setBody(contentVersion.VersionData);
                    //     emailAttachments.add(emailAttachment);
                    // }

                    List<String> includeExtensionsFor = new List<String>{'Other Project File', 'Legal Approval', 'Compliance Approval', 'MD Approval'};

                    for (ContentVersion contentVersion : contentVersions) {
                        if (contentVersion.VersionData != null) {
                            Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
                            
                            // Check if the Title contains any of the specified keywords
                            Boolean includeExtension = false;
                            for (String keyword : includeExtensionsFor) {
                                if (contentVersion.Title.containsIgnoreCase(keyword)) {
                                    includeExtension = true;
                                    break;
                                }
                            }
                            String fileName = contentVersion.Title;
                            if (includeExtension) {
                                fileName += '.' + contentVersion.FileExtension;
                            }
                            
                            attachment.setFileName(fileName);
                            attachment.setBody(contentVersion.VersionData);
                            emailAttachments.add(attachment);
                        }
                    }

                    //Add all attachments to email
                    email.setFileAttachments(emailAttachments);
                    Messaging.SendEmailResult[] results = Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{email});
                    if (results[0].isSuccess()) {
                        System.debug('Email sent successfully.');
                    } else {
                        System.debug('Failed to send email: ' + results[0].getErrors()[0].getMessage());
                    }
                } else {
                    System.debug('No ContentVersion found for the ContentDocumentId.');
                }     
            }      
        } Catch(Exception e){
            System.debug('Email Error Message: ' + e.getMessage());
        }      
    }
    
    public class emailProperties {
        @InvocableVariable(label = 'Record Id'
                           description = 'The Id of the record to attach the document to'
                           required = true)
        public Id recordId;
        @InvocableVariable(label = 'Flow Type'
                           description = 'Type of the donation request flow'
                           required = true)
        public String flowType;
        @InvocableVariable(label = 'Email List'
                           description = 'List of emails seperated by comma'
                           required = true)
        public String emailList;
        @InvocableVariable(label = 'Document List'
                           description = 'List of documents to be attached'
                           required = true)
        public String docList; 
        @InvocableVariable(label = 'Email Service'
                           description = 'let user approve request by email reply'
                           required = true)
        public Boolean emailService;
        @InvocableVariable(label = 'Email Template'
                           description = 'Name of the email template to be used'
                           required = false)
        public String emailTemplateName; 
    }   

}