public class MSD_CORE_HEQ_ResourceController {
    
    @AuraEnabled(cacheable=true)
    public static List<Map<String, Object>> FileDetails(String recordId) {
        try {
            
            String profilename = [SELECT Profile.Name FROM User WHERE Id =: Userinfo.getUserId()].Profile.Name;
            String getProfileName;
            if(profileName == LABEL.MSD_CORE_HEQ_CustomerProfile){
                getProfileName = LABEL.MSD_CORE_HEQ_CustomerProfile;
            }else{
                getProfileName = LABEL.MSD_CORE_HEQ_AEProfile;
            }
            
            String whereClause = 'WHERE msd_core_profile__c = \'' + getProfileName + '\' AND msd_core_isactive__c = true ORDER BY msd_core_order__c ASC';
            List<Map<String, Object>> metadata = MSD_CORE_HEQ_Utility.getAllFieldValues('MSD_CORE_HEQ_Resource_Configs__mdt', whereClause);
            System.debug('metadata>>' + metadata);
            
            // Using a list to store unique API Names and an ordered map to manage label-API name relationships
            List<String> fieldAPINames = new List<String>();
            List<Map<String, String>> apiNameLabelMappings = new List<Map<String, String>>();
            
            for (Map<String, Object> fieldMetadata : metadata) {
                String apiName = (String) fieldMetadata.get('msd_core_field_apiname__c');
                String fieldLabel = (String) fieldMetadata.get('label');
                
                // Add unique API Name to the query list
                if (!fieldAPINames.contains(apiName)) {
                    fieldAPINames.add(apiName);
                }
                
                // Store the mapping for both duplicate field API names and different labels
                Map<String, String> apiLabelMap = new Map<String, String>();
                apiLabelMap.put('apiName', apiName);
                apiLabelMap.put('label', fieldLabel);
                apiNameLabelMappings.add(apiLabelMap);
            }
            
            // Construct SOQL query with unique field API Names
            String soqlQuery = 'SELECT ' + String.join(fieldAPINames, ', ') + ' FROM ContentVersion WHERE Id =: recordId AND IsMajorVersion = TRUE AND IsLatest  = TRUE';
            List<ContentVersion> contentVersionRecords = Database.query(soqlQuery);
            System.debug('contentVersionRecords::>>' + contentVersionRecords);
            
            List<Map<String, Object>> resultList = new List<Map<String, Object>>();
            
            // Iterate through the contentVersionRecords and populate the resultList with field values and associated labels
            for (ContentVersion content : contentVersionRecords) {
                Map<String, Object> recordMap = new Map<String, Object>();
                
                for (Map<String, String> apiLabelMapping : apiNameLabelMappings) {
                    String apiName = apiLabelMapping.get('apiName');
                    String label = apiLabelMapping.get('label');
                    
                    Object fieldValue = content.get(apiName);
                    recordMap.put(label, fieldValue != null ? fieldValue : 'N/A');
                }
                
                resultList.add(recordMap);
            }
            
            return resultList;
            
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching topic details: ' + e.getMessage());
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static Map<String, String> getResourceDetails(String metadataType, String recordApiName, List<String> fieldNames) {
        Map<String, String> fieldValues = new Map<String, String>();
        String query = 'SELECT ' + String.join(fieldNames, ',') + ' FROM ' + metadataType + ' WHERE MasterLabel = :recordApiName';
        System.debug('Query is: ' + query);
        List<SObject> records = Database.query(query);
        if (!records.isEmpty()) {
            SObject record = records[0];
            for (String fieldName : fieldNames) {
                fieldValues.put(fieldName, (String) record.get(fieldName));
            }
        }
        return fieldValues;
    }
    
    @AuraEnabled
    public static String sendEmailNotification(
        List<map<String, String>> userInfoMapList, String orderNum, String resourceName, String resourceID, String username, String recordID, String userId, String externallink, String accountName, String videoLink) {
        String publicUrlOfResource = '';
        String btnname;

        // A list to hold the names of customers without an email.
        List<String> customersWithoutEmail = new List<String>();

        // Step 1: Pre-validation to check for missing emails.
        // This loop ensures we catch all recipients with missing emails before proceeding.
        for (map<String, String> userInfoMap : userInfoMapList) {
            String emailAddress = userInfoMap.get('email');
            Boolean isSelf = Boolean.valueOf(userInfoMap.get('self'));
        
            // If a customer is not "self" and has no email, add their name to the error list.
            if (!isSelf && String.isBlank(emailAddress)) {
                customersWithoutEmail.add(userInfoMap.get('name'));
            }
        }

        // Step 2: If any customers are missing an email, stop the process and return a specific error message.
        if (!customersWithoutEmail.isEmpty()) {
            return 'Please update the email address(es) in Veeva Online and resend the resource.';
        }

            try {
                if (userInfoMapList == null || userInfoMapList.size() == 0) {
                    return System.label.MSD_CORE_HEQ_No_Users_Selected;
                }
                
                // Fetch the Email Template
                EmailTemplate emailTemplate = [
                    SELECT Id, Body, Subject, HtmlValue
                    FROM EmailTemplate
                    WHERE DeveloperName = 'HEQ_E_delivered_Resources_Ready_for_Download'
                    LIMIT 1
                ];
                if (emailTemplate == null) {
                    System.debug('Email template not found.');
                    return 'Email template not found.';
                }
                
                // Fetch Org Wide Email Address
                MSD_CORE_HEQ_Portal_Setting__mdt[] heqSettings = [
                    SELECT Id, MSD_CORE_HEQ_ORG_Wide_Address__c, MSD_CORE_Expiry_Days__c
                    FROM MSD_CORE_HEQ_Portal_Setting__mdt
                    WHERE DeveloperName = 'MSD_CORE_Health_EQ_Portal'
                ];
                if (heqSettings.isEmpty()) {
                    return 'Organization-wide email address setting not found.';
                }
                
                String orgwideadd = heqSettings[0].MSD_CORE_HEQ_ORG_Wide_Address__c;
                Integer expiryInDays = (Integer) heqSettings[0].MSD_CORE_Expiry_Days__c;
                
                // Prepare Email Message
                List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
                List<MSD_CORE_HEQ_Order_History__c> orderRecords = new List<MSD_CORE_HEQ_Order_History__c>();
                
                System.debug('%%% orderNum ' + orderNum);
                
                if (String.isNotBlank(orderNum)) {
                    System.debug('%%% externallink ' + externallink);
                    if (String.isNotBlank(externallink)) {
                        publicUrlOfResource = externallink;
                        btnname = 'OPEN';
                    } else if (videoLink == 'Video') {
                        publicUrlOfResource = LABEL.MSD_CORE_HEQ_SitePath_For_Download + '/external-download?fid=' + MSD_CORE_HEQ_ResourceController.getS3URL(recordID);
                        btnname = 'DOWNLOAD';
                    } else {
                        publicUrlOfResource = MSD_CORE_HEQ_Utility.createContentDistributionLink(orderNum, expiryInDays);
                        btnname = 'DOWNLOAD';
                    }
                } else {
                    publicUrlOfResource = '';
                }
                
                System.debug('%%% publicUrlOfResource ' + publicUrlOfResource);
                
                // Process each record in userInfoMapList
                for (map<String, String> userInfoMap : userInfoMapList) {
                    Boolean isSelf = Boolean.valueOf(userInfoMap.get('self')); // Extract the self parameter
                    
                    // Create the order tracking record
                    MSD_CORE_HEQ_Order_History__c orderRecord = new MSD_CORE_HEQ_Order_History__c();
                    orderRecord.MSD_CORE_HEQ_Customer_Name__c = (String) userInfoMap.get('name');
                    orderRecord.MSD_CORE_HEQ_Email__c = (String) userInfoMap.get('email');
                    orderRecord.MSD_CORE_HEQ_Last_Shared__c = System.now();
                    orderRecord.MSD_CORE_HEQ_Order_Type__c = 'e-Delivery';
                    orderRecord.MSD_CORE_HEQ_Resource_ID__c = recordID;
                    orderRecord.MSD_CORE_HEQ_Resource_Name__c = resourceName;
                    orderRecord.MSD_CORE_HEQ_Resource_Code__c = resourceID;
                    orderRecord.CreatedById = userId;
                    orderRecord.MSD_CORE_HEQ_External_link__c = externallink;
                    orderRecord.MSD_CORE_HEQ_Account__c = (String) userInfoMap.get('accountId');
                    orderRecord.MSD_CORE_HEQ_isSelf__c = isSelf;
                    
                    orderRecords.add(orderRecord);
                    
                    // Skip email preparation only if self = true for this user
                    if (isSelf) {
                        System.debug('Skipping email for user: ' + userInfoMap.get('name') + ' because self = true.');
                        continue; // Skip email sending for this user
                    }
                    
                    // Customize Email Body and Subject
                    String emailBody = emailTemplate.HtmlValue
                        .replace('{aeName}', username)
                        .replace('{orderNum}', '')
                        .replace('{resourceName}', resourceName)
                        .replace('{resourceCode}', String.isEmpty(resourceID) ? ' ' : resourceID)
                        .replace('{downloadBtn}', '<a href="' + publicUrlOfResource + '" style="display: inline-block; color: #FFFFFF; text-decoration: none; font-size: 14px; font-weight: 700; line-height: 20px; text-align: center; background-color: #00857C; padding: 8px 16px; border-radius: 5px; font-family: Arial, sans-serif;">' + btnname + '</a>')
                        .replace('{privacyLink}', '<a href="' + System.Label.MSD_CORE_HEQ_PrivacyLink + '">Merck Privacy Statement.</a>');
                    
                    String formattedSubject = emailTemplate.Subject.replace('{aeName}', username);
                    
                    Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                    email.setToAddresses(new String[] { (String) userInfoMap.get('email') });
                    email.setSubject(formattedSubject);
                    email.setHtmlBody(emailBody);
                    email.setSaveAsActivity(false);
                    
                    OrgWideEmailAddress[] owea = [SELECT Id FROM OrgWideEmailAddress WHERE Address = :orgwideadd LIMIT 1];
                    if (!owea.isEmpty()) {
                        email.setOrgWideEmailAddressId(owea[0].Id);
                    }
                    
                    emails.add(email);
                    System.debug('Email prepared for user: ' + userInfoMap.get('name') + ' with email: ' + userInfoMap.get('email'));
                }
                
                // Send Emails
                if (!emails.isEmpty()) {
                    Messaging.sendEmail(emails);
                    System.debug('Emails sent successfully. Total emails sent: ' + emails.size());
                }
                
                // Insert Order Records
                insert orderRecords;

                System.debug('orderRecords after insert==>' +orderRecords);
                
                // Collect the Ids of inserted records and send confirmation email
                List<Id> insertedIds = new List<Id>();
                for (MSD_CORE_HEQ_Order_History__c record : orderRecords) {
                    insertedIds.add(record.Id);
                }
                SendAEConfirmationEmail(insertedIds, userId, publicUrlOfResource, btnname);

                String jsonString = JSON.serialize(userInfoMapList);
                MSD_CORE_HEQ_ResourceController.reportingLogger(jsonString, orderNum);
                
                return 'Emails sent successfully.';
            } catch (Exception e) {
                return 'Error sending email: ' + e.getMessage() + '--- Line: ' + e.getLineNumber();
            }
    }

    @future
    public static void reportingLogger(String userInfoJson, String contentVersionId) {
        try {
            List<Object> rawList = (List<Object>) JSON.deserializeUntyped(userInfoJson);
            List<MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapperCV> wrapperList = new List<MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapperCV>();

            for (Object obj : rawList) {
                Map<String, Object> userInfoMap = (Map<String, Object>) obj;
                Boolean isSelf = Boolean.valueOf(userInfoMap.get('self'));
                MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapperCV wrapper = new MSD_CORE_HEQ_ReportingDataModelHelper.ReportingDataModelWrapperCV();

                wrapper.contentVersionId = contentVersionId;

                wrapper.type = 'E-delivery';
                wrapper.customerName = String.valueOf(userInfoMap.get('name'));
                wrapper.customerEmail = String.valueOf(userInfoMap.get('email'));
                Object idVal = userInfoMap.get('id');
                if (idVal != null && String.valueOf(idVal).startsWith('005')) {
                    wrapper.userId = String.valueOf(idVal);
                }else if(isSelf){
                    wrapper.userId = UserInfo.getUserId();
                    wrapper.type = 'AE Download';
                    wrapper.customerName = '';
                    wrapper.customerEmail = '';
                }
                
                wrapper.accountId = String.valueOf(userInfoMap.get('accountId'));

                wrapperList.add(wrapper);
            }

            MSD_CORE_HEQ_ReportingDataModelHelper.createSCDLForReporting(wrapperList);

        } catch (Exception ex) {
            System.debug('Error in reportingLogger: ' + ex.getMessage());
        }
    }

    public class CustomerResourceWrapper {
        @AuraEnabled
        public String customerName { get; set; }
        @AuraEnabled
        public String email { get; set; }
        @AuraEnabled
        public String accountName { get; set; }
        @AuraEnabled
        public List<ResourceWrapper> resources { get; set; }
        
        public CustomerResourceWrapper(String customerName, String email, String accountName) {
            this.customerName = customerName;
            this.email = email;
            this.accountName = accountName;
            this.resources = new List<ResourceWrapper>();
        }
    }
    
    public class ResourceWrapper {
        public String resourceName { get; set; }
        public String resourceId { get; set; }
        public String lastShared { get; set; }
        public String resourceCode { get; set; } 
        public String recordId {get;set;}
        public Boolean showReshareLink { get; set; }
        public String externalLink { get; set; }
        public Boolean isSelf { get; set; }
        
        public ResourceWrapper(String resourceName, String resourceId, String lastShared, String resourceCode, String recordId, Boolean showReshareLink, String externalLink, Boolean isSelf) {
            this.resourceName = resourceName;
            this.resourceId = resourceId;
            this.lastShared = lastShared;
            this.resourceCode = resourceCode;
            this.recordId = recordId;
            this.showReshareLink = showReshareLink != null ? showReshareLink : false;
            this.externalLink = externalLink;
            this.isSelf = isSelf != null ? isSelf : false;
        }
    }
    
    @AuraEnabled
    public static String getCustomerResources() {
        String currentUserId = UserInfo.getUserId();
        List<MSD_CORE_HEQ_Order_History__c> allOrders = [
            SELECT Id,
            MSD_CORE_HEQ_Customer_Name__c,
            MSD_CORE_HEQ_Email__c,
            MSD_CORE_HEQ_Resource_Name__c,
            MSD_CORE_HEQ_Resource_ID__c,
            MSD_CORE_HEQ_Last_Shared__c,
            MSD_CORE_HEQ_Resource_Code__c,
            MSD_CORE_HEQ_External_link__c,
            MSD_CORE_HEQ_isSelf__c,
            MSD_CORE_HEQ_Account__r.MSD_CORE_HEQ_Parent_Account_Name__c  // Updated relationship field name
            FROM MSD_CORE_HEQ_Order_History__c
            WHERE CreatedById = :currentUserId
        ];
        
        Set<String> resourceIds = new Set<String>();
        for (MSD_CORE_HEQ_Order_History__c order : allOrders) {
            if (order.MSD_CORE_HEQ_Resource_ID__c != null) {
                resourceIds.add(order.MSD_CORE_HEQ_Resource_ID__c);
            }
        }
        
        // Map to store resharing eligibility for each resource
        Map<String, Boolean> resourceReshareStatusMap = new Map<String, Boolean>();
        
        if (!resourceIds.isEmpty()) {
            List<ContentVersion> contentVersions = [
                SELECT Id, Title, MSD_CORE_Is_Active__c, ContentDocumentId, MSD_CORE_Status__c
                FROM ContentVersion
                WHERE Id IN :resourceIds AND IsMajorVersion = TRUE AND IsLatest  = TRUE
            ];
            
            //Map<Id, ContentDocumentLink> userContentDocumentLinks = MSD_CORE_HEQ_Utility.getUserContentDocumentLinks();
            
            for (ContentVersion cv : contentVersions) {
                if (cv.MSD_CORE_Is_Active__c && (cv.MSD_CORE_Status__c == 'Approved for Distribution' || cv.MSD_CORE_Status__c == 'Completed')) {
                    resourceReshareStatusMap.put(cv.Id, true);
                } else {
                    resourceReshareStatusMap.put(cv.Id, false);
                }
            }
        }
        
        Map<String, CustomerResourceWrapper> customerMap = new Map<String, CustomerResourceWrapper>();
        
        for (MSD_CORE_HEQ_Order_History__c order : allOrders) {
            String customerName = order.MSD_CORE_HEQ_Customer_Name__c;
            
            // Get account name using the correct relationship name
            String accountName = (order.MSD_CORE_HEQ_Account__r != null && 
                                  order.MSD_CORE_HEQ_Account__r.MSD_CORE_HEQ_Parent_Account_Name__c != null) ? 
                order.MSD_CORE_HEQ_Account__r.MSD_CORE_HEQ_Parent_Account_Name__c : 'N/A';
            
            if (!customerMap.containsKey(customerName)) {
                customerMap.put(customerName, new CustomerResourceWrapper(customerName, order.MSD_CORE_HEQ_Email__c, accountName));
            }
            
            String lastSharedDateStr = order.MSD_CORE_HEQ_Last_Shared__c != null 
                ? String.valueOf(order.MSD_CORE_HEQ_Last_Shared__c) 
                : 'N/A';
            
            Boolean showReshareLink = resourceReshareStatusMap.containsKey(order.MSD_CORE_HEQ_Resource_ID__c)
                ? resourceReshareStatusMap.get(order.MSD_CORE_HEQ_Resource_ID__c)
                : false;
            
            String externalLink = order.MSD_CORE_HEQ_External_link__c != null 
                ? order.MSD_CORE_HEQ_External_link__c 
                : '';
            
            ResourceWrapper resource = new ResourceWrapper(
                order.MSD_CORE_HEQ_Resource_Name__c,
                order.MSD_CORE_HEQ_Resource_ID__c,
                lastSharedDateStr,
                order.MSD_CORE_HEQ_Resource_Code__c,
                order.Id,
                showReshareLink,
                externalLink,
                order.MSD_CORE_HEQ_isSelf__c
            );
            
            customerMap.get(customerName).resources.add(resource);
        }
        
        return JSON.serialize(new List<CustomerResourceWrapper>(customerMap.values()));
    }
    
    @AuraEnabled
    public static String resendEmailNotification(String username, String email, String resourceId, String resourceName, String orderNum, String userId, String recordID, String customername, String externalLink, String accountName, String videoLink, Boolean self) {
        
        if (String.isEmpty(username) || String.isEmpty(email) || String.isEmpty(resourceName) || String.isEmpty(userId)) {
            throw new AuraHandledException('Invalid input parameters provided.');
        }        
        System.debug('Customer Name: ' + customername);
        System.debug('Email: ' + email);
        System.debug('Resource ID: ' + resourceId);
        System.debug('Resource Name: ' + resourceName);
        System.debug('Order Number: ' + orderNum);
        System.debug('User ID: ' + userId);
        System.debug('External Link: ' + externalLink);
        
        ContentVersion contentVersion = [SELECT MSD_CORE_HEQ_Content_Type__c FROM ContentVersion WHERE Id = :recordID AND IsMajorVersion = TRUE AND IsLatest  = TRUE LIMIT 1];
        
        if (contentVersion != null) {
            videoLink = contentVersion.MSD_CORE_HEQ_Content_Type__c;
        }
        
        List<Map<String, String>> userInfoMapList = new List<Map<String, String>>();
        Map<String, String> userInfo = new Map<String, String>();
        userInfo.put('name', customername);
        userInfo.put('email', email);
        userInfo.put('self', String.valueOf(self));
        userInfoMapList.add(userInfo);
        
        // Call the existing sendEmailNotification method
        sendEmailNotification(
            userInfoMapList,
            orderNum, 
            resourceName,
            resourceId, 
            username,
            recordID,  
            userId,
            externallink,
            accountName,
            videoLink
        );
        return 'success';
    }
    
    public class OrderWrapper {
        @AuraEnabled public MSD_CORE_HEQ_Order__c order;
        @AuraEnabled public List<OrderItemWrapper> orderItems;
        
        public OrderWrapper(MSD_CORE_HEQ_Order__c order, List<OrderItemWrapper> orderItems) {
            this.order = order;
            this.orderItems = orderItems;
        }
    }
    
    public class OrderItemWrapper {
        @AuraEnabled public MSD_CORE_HEQ_Order_Items__c orderItem;
        @AuraEnabled public Boolean showReorderLink;
        
        public OrderItemWrapper(MSD_CORE_HEQ_Order_Items__c orderItem, Boolean showReorderLink) {
            this.orderItem = orderItem;
            this.showReorderLink = showReorderLink;
        }
    }
    
    @AuraEnabled
    public static List<OrderWrapper> getCustomerPrintOrders(Boolean isConfirmationPage, String parentId) {
        String currentUserId = UserInfo.getUserId();
        List<OrderWrapper> allOrderWrappers = new List<OrderWrapper>();
        
        Map<Id, Boolean> reorderLinkMap = new Map<Id, Boolean>();
        
        try {
            String query = 'SELECT Id, Name, MSD_CORE_Cust_Order_Number__c, toLabel(MSD_CORE_Order_Status__c), MSD_CORE_Requestor__c, ' +
                'MSD_CORE_Customer__r.Id,MSD_CORE_Customer__r.Name, MSD_CORE_Customer__r.FirstName, MSD_CORE_Customer__r.LastName, MSD_CORE_Customer__r.Email, ' +
                'MSD_CORE_Customer__r.Account.Name, MSD_CORE_Customer__r.Account.Parent.Name,  MSD_CORE_Customer__r.Account.MSD_CORE_HEQ_Parent_Account_Name__c,' +
                'MSD_CORE_Account__r.FirstName, MSD_CORE_Account__r.LastName,' +
                'MSD_CORE_Account__c, MSD_CORE_Account__r.Name, MSD_CORE_Account__r.MSD_CORE_HEQ_Email__c, MSD_CORE_Account__r.MSD_CORE_HEQ_Parent_Account_Name__c,' +
                'MSD_CORE_Integration_Status__c, CreatedDate, MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_1__c, ' +
                'MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_2__c, MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_City__c, ' +
                'MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_State__c, MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Zip_Code__c, ' +
                '(SELECT Id, MSD_CORE_Resource_Id__c, MSD_CORE_Item_Quantity__c, MSD_CORE_Print_File_Name__c, MSD_CORE_HEQ_ItemCode__c ' +
                'FROM HEQ_Order_Items__r), MSD_CORE_HEQ_Tracking_Number__c, MSD_CORE_HEQ_Carrier__c ' +
                'FROM MSD_CORE_HEQ_Order__c WHERE MSD_CORE_Requestor__c = :currentUserId';
            
            if (isConfirmationPage) {
                query += ' AND MSD_CORE_Parent_Order_Id__c = :parentId';
            }
            
            List<MSD_CORE_HEQ_Order__c> allOrders = Database.query(query);
            
            Set<String> resourceIds = new Set<String>();
            
            for (MSD_CORE_HEQ_Order__c order : allOrders) {
                if (order.HEQ_Order_Items__r != null) {
                    for (MSD_CORE_HEQ_Order_Items__c orderItem : order.HEQ_Order_Items__r) {
                        if (orderItem.MSD_CORE_Resource_Id__c != null) {
                            resourceIds.add(orderItem.MSD_CORE_Resource_Id__c);
                        }
                    }
                }
            }
            
            Map<String, Boolean> resourceStatusMap = new Map<String, Boolean>();
            
            if (!resourceIds.isEmpty()) {
                List<ContentVersion> contentVersions = [SELECT Id, Title, MSD_CORE_Is_Active__c, ContentDocumentId, MSD_CORE_Status__c 
                                                        FROM ContentVersion 
                                                        WHERE Id IN :resourceIds AND IsMajorVersion = TRUE AND IsLatest  = TRUE];
                
                //Map<Id, ContentDocumentLink> userContentDocumentLinks = MSD_CORE_HEQ_Utility.getUserContentDocumentLinks();
                
                for (ContentVersion cv : contentVersions) {
                    if ((cv.MSD_CORE_Status__c == 'Approved for Distribution' || cv.MSD_CORE_Status__c == 'Completed') &&
                        cv.MSD_CORE_Is_Active__c
                       ) {
                           resourceStatusMap.put(cv.Id, true);
                       }
                }
            }
            
            for (MSD_CORE_HEQ_Order__c order : allOrders) {
                List<OrderItemWrapper> orderItemWrappers = new List<OrderItemWrapper>();
                
                if (order.HEQ_Order_Items__r != null) {
                    for (MSD_CORE_HEQ_Order_Items__c orderItem : order.HEQ_Order_Items__r) {
                        Boolean showReorderLink = false;
                        if (orderItem.MSD_CORE_Resource_Id__c != null && resourceStatusMap.containsKey(orderItem.MSD_CORE_Resource_Id__c)) {
                            showReorderLink = resourceStatusMap.get(orderItem.MSD_CORE_Resource_Id__c);
                        }
                        orderItemWrappers.add(new OrderItemWrapper(orderItem, showReorderLink));
                    }
                }
                
                allOrderWrappers.add(new OrderWrapper(order, orderItemWrappers));
            }
            
            System.debug('Orders after adding showReorderLink: ' + allOrderWrappers);
            return allOrderWrappers;
            
        } catch (Exception e) {
            System.debug('Error while fetching customer orders: ' + e.getMessage());
            throw new AuraHandledException('An error occurred while fetching customer orders: ' + e.getMessage() +'---'+e.getLineNumber());
        }
    }
    
    public static String getS3URL(Id resourceId) {
        
        String s3URL;
        try {
            s3URL = [SELECT Id, MSD_CORE_S3_Source_Path__c FROM ContentVersion WHERE Id = :resourceId AND IsMajorVersion = TRUE AND IsLatest  = TRUE LIMIT 1].MSD_CORE_S3_Source_Path__c;
        } catch (Exception e) {
            System.debug('Error retrieving ContentVersion name: ' + e.getMessage());
        }
        return s3URL;
    }

    public static void SendAEConfirmationEmail(List<Id> orderRecordIds, String userId, String publicUrlOfResource, String btnname) {
        try {
            if (orderRecordIds == null || orderRecordIds.isEmpty()) {
                System.debug('No order records found to process confirmation email.');
                return;
            }
            
            // Query the CreatedBy field's email and relevant order details
            List<MSD_CORE_HEQ_Order_History__c> orderRecords = [
                SELECT Id, CreatedBy.Email, CreatedBy.Name, MSD_CORE_HEQ_Customer_Name__c, Name, 
                MSD_CORE_HEQ_Resource_Name__c,MSD_CORE_HEQ_Order_Type__c, MSD_CORE_HEQ_Resource_ID__c
                FROM MSD_CORE_HEQ_Order_History__c
                WHERE Id IN :orderRecordIds
            ];
            
            if (orderRecords.isEmpty()) {
                System.debug('No order records found for confirmation email.');
                return;
            }
            
            // Fetch the confirmation email template
            EmailTemplate aeEmailTemplate = [SELECT Id, Subject, HtmlValue 
                                             FROM EmailTemplate 
                                             WHERE Name = 'HEQ Order confirmation(e-Delivery) to account exec'
                                             LIMIT 1];
            if (aeEmailTemplate == null) {
                System.debug('AE Confirmation Email Template not found.');
                return;
            }

            // Fetch Org Wide Email Address
            MSD_CORE_HEQ_Portal_Setting__mdt[] heqSettings = [
                SELECT Id, MSD_CORE_HEQ_ORG_Wide_Address__c, MSD_CORE_Expiry_Days__c
                FROM MSD_CORE_HEQ_Portal_Setting__mdt
                WHERE DeveloperName = 'MSD_CORE_Health_EQ_Portal'
            ];
            if (heqSettings.isEmpty()) {
                System.debug('heq settings not found');
                return;
            }
            
            String orgwideadd = heqSettings[0].MSD_CORE_HEQ_ORG_Wide_Address__c;
            Integer expiryInDays = (Integer) heqSettings[0].MSD_CORE_Expiry_Days__c;
            Id orgWideId;

            OrgWideEmailAddress[] owea = [SELECT Id FROM OrgWideEmailAddress WHERE Address = :orgwideadd LIMIT 1];
            if (!owea.isEmpty()) {
                orgWideId = owea[0].Id;
            }
            
            // Loop through the order records and send individual emails
            List<Messaging.SingleEmailMessage> emailMessages = new List<Messaging.SingleEmailMessage>();
            for (MSD_CORE_HEQ_Order_History__c orderRecord : orderRecords) {
                String resourceID = orderRecord.MSD_CORE_HEQ_Resource_ID__c;
                // if (String.isNotBlank(resourceID)) {
                //     publicUrlOfResource = MSD_CORE_HEQ_Utility.createContentDistributionLink(resourceID, expiryInDays);
                // }
                
                String aeEmailBody = aeEmailTemplate.HtmlValue;
                aeEmailBody = aeEmailBody.replace('{customerName}', orderRecord.MSD_CORE_HEQ_Customer_Name__c)
                    .replace('{deliveryMethod}', orderRecord.MSD_CORE_HEQ_Order_Type__c != null ? orderRecord.MSD_CORE_HEQ_Order_Type__c : '')
                    .replace('{resourceName}', orderRecord.MSD_CORE_HEQ_Resource_Name__c != null ? orderRecord.MSD_CORE_HEQ_Resource_Name__c : '')
                    .replace('{orderNum}', orderRecord.Name != null ? orderRecord.Name : '')
                    .replace('{downloadBtn}', 
                             (String.isNotBlank(publicUrlOfResource) 
                              ? '<a href="' + publicUrlOfResource + '" style="display: inline-block; color: #FFFFFF; text-decoration: none; font-size: 14px; font-weight: 700; line-height: 20px; text-align: center; background-color: #00857C; padding: 8px 16px; border-radius: 5px; font-family: Arial, sans-serif;">' + btnname + '</a>' 
                              : '')); 
                
                
                String aeSubject = aeEmailTemplate.Subject.replace('{aeName}', orderRecord.CreatedBy.Name);
                
                Messaging.SingleEmailMessage confirmationEmail = new Messaging.SingleEmailMessage();
                confirmationEmail.setToAddresses(new String[] {orderRecord.CreatedBy.Email});
                confirmationEmail.setSubject(aeSubject);
                confirmationEmail.setHtmlBody(aeEmailBody);
                confirmationEmail.setSaveAsActivity(false);
                confirmationEmail.setOrgWideEmailAddressId(orgWideId);
                
                emailMessages.add(confirmationEmail);
                System.debug('Confirmation email queued to AE: ' + orderRecord.CreatedBy.Email);
            }
            
            // Send all emails in a single transaction
            if (!emailMessages.isEmpty()) {
                Messaging.sendEmail(emailMessages);
                System.debug('Confirmation emails sent.');
            }
            
        } catch (Exception e) {
            System.debug('Error sending AE confirmation email: ' + e.getMessage() + '---' + e.getLineNumber());
        }
    }
    
    
    // private static Boolean hasUserAccess(Id contentDocumentId) {
    //     List<ContentDocumentLink> documentLinks = [SELECT Id 
    //                                             FROM ContentDocumentLink 
    //                                             WHERE ContentDocumentId = :contentDocumentId 
    //                                             AND LinkedEntityId = :UserInfo.getUserId()];
    //     return !documentLinks.isEmpty();
    // }
    
    
    
}