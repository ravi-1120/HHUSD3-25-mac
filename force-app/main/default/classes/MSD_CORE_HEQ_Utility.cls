/**
* Component Name:      MSD_CORE_HEQ_Utility
* Created By:          Ravi Modi (Focal CXM)
* Created Date:        12th July 2024
* @description:        Utility class for HEQ portal
* Test Class:          
*/
 
public class MSD_CORE_HEQ_Utility {
    
    /**
* Retrieves all field values of custom metadata records for the given custom metadata type,
* optionally filtered by a WHERE clause.
* @param customMetadataTypeName The API name of the custom metadata type.
* @param whereclause The WHERE clause to filter records.
* @return A list of maps, where each map contains field API names as keys and field values as values.
*/
    @AuraEnabled
    public static List<Map<String, Object>> getAllFieldValues(String customMetadataTypeName, String whereclause) {
        
        List<Map<String, Object>> recordsWithValues = new List<Map<String, Object>>();
        
        try {
            // Describe the custom metadata type
            Schema.SObjectType customMetadataType = Schema.getGlobalDescribe().get(customMetadataTypeName);
            if (customMetadataType == null) {
                throw new IllegalArgumentException('Custom metadata type not found: ' + customMetadataTypeName);
            }
            
            // Describe fields of the custom metadata type
            Map<String, Schema.SObjectField> fieldMap = customMetadataType.getDescribe().fields.getMap();
            
            // Construct the SOQL query
            String query = 'SELECT ';
            List<String> fieldNames = new List<String>(fieldMap.keySet());
            query += String.join(fieldNames, ',');
            query += ' FROM ' + customMetadataTypeName;
            if (whereclause != null) {
                query += ' ' + whereclause;
            }
            
            List<SObject> customMetadataRecords = Database.query(query);
            
            // Process each custom metadata record
            for (SObject record : customMetadataRecords) {
                Map<String, Object> fieldValues = new Map<String, Object>();
                for (String fieldName : fieldNames) {
                    fieldValues.put(fieldName, record.get(fieldName));
                }
                recordsWithValues.add(fieldValues);
            }
            
            return recordsWithValues;
        } catch (Exception e) {
            System.debug('Error>>'+e.getMessage() +'---' +e.getLineNumber( ) );
            return recordsWithValues;
        }
        
    }
    
    @AuraEnabled
    public static List<SObject> runQuery(String soqlQuery) {
        try {
            return Database.query(soqlQuery);
        } catch (Exception e) {
            throw new AuraHandledException('Error running query: ' + e.getMessage());
        }
    }
    
    /*This method creates a public url for a given resource using contentDistribution*/
    public static string createContentDistributionLink(String documentId, Integer expiryInDays) {

        /*List<ContentVersion> cvList = [SELECT Id, MSD_CORE_Expiration_Date__c FROM ContentVersion WHERE Id =: documentId];
        if(cvList == Null || !(cvList.size() > 0)){
            throw new IllegalArgumentException('ContentVersion not found: ' + documentId);
        }
        Date cvExpiryDate = cvList[0].MSD_CORE_Expiration_Date__c;
        List<ContentDistribution> lstExistCD = [Select Id, ContentDownloadUrl from ContentDistribution Where ContentVersionId =: documentId AND ExpiryDate >= :cvExpiryDate ORDER BY ExpiryDate DESC];
        
        if(lstExistCD != NULL && lstExistCD.size() > 0  && lstExistCD[0].ContentDownloadUrl != NULL){
            return lstExistCD[0].ContentDownloadUrl;
        }*/

        Date today = Date.today();

        List<ContentDistribution> existingList = [SELECT Id, ContentDownloadUrl, CreatedDate, DistributionPublicUrl, ExpiryDate FROM ContentDistribution WHERE ContentVersionId = :documentId
            AND DAY_ONLY(CreatedDate) = :today
            AND ExpiryDate >= :today
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];

        if (!existingList.isEmpty()) {
            return existingList[0].ContentDownloadUrl;
        }
        
        ContentDistribution contentDist = new ContentDistribution();
        contentDist.ContentVersionId = documentId;
        contentDist.ExpiryDate = Date.today().addDays(expiryInDays);
        contentDist.Name = 'Document Distribution - ' + DateTime.Now().Format();
        contentDist.PreferencesAllowOriginalDownload = true;
        contentDist.PreferencesExpires = true;
        contentDist.PreferencesNotifyOnVisit = false;
        contentDist.PreferencesLinkLatestVersion = true;
        insert contentDist;
        System.debug('>>>contentDist>>>>>'+contentDist);
        contentDist = [SELECT Id, DistributionPublicUrl, ContentDownloadUrl FROM ContentDistribution WHERE ContentVersionId =: documentId and ExpiryDate > TODAY ORDER BY CREATEDDATE DESC LIMIT 1];
        System.debug('>>>contentDist>>>>>'+contentDist);
        return contentDist.ContentDownloadUrl;
        
        //return 'https://msdlogin--hhusd1.sandbox.file.force.com/sfc/dist/version/download/?oid=00DcY000000deqP&ids=068cY0000013fNp&d=%2Fa%2FcY0000004b93%2FghhHzXPoObqc3lQCaopyIk5xTRUChoh6aztJHcqnvRM&asPdf=false';
    }
    
    public static map<String, String> getCustomSettings(String customSettingName){
        MSD_CORE_HEQ_Integration_Creds__c Creds = [SELECT MSD_CORE_HEQ_App_Id__c, MSD_CORE_HEQ_Company_Number__c,
                                                   MSD_CORE_HEQ_Endpoint_URL__c, MSD_CORE_HEQ_User_Name__c, MSD_CORE_HEQ_Login_Service_Suffix__c,
                                                   MSD_CORE_Place_Order_Service_Suffix__c, MSD_CORE_Ord_Inquiry_Service_Suffix__c,
                                                   MSD_CORE_HEQ_Password__c, MSD_CORE_Division_Number__c, MSD_CORE_HEQ_Session_Timeout__c,
                                                   MSD_CORE_Inventory_Service_Endpoint__c, MSD_CORE_Inventory_Service_Suffix__c,
                                                   MSD_CORE_S3_Endpoint__c, MSD_CORE_X_Merck_APIKey__c, MSD_CORE_Idp__c, 
                                                   MSD_CORE_Authorization__c, MSD_CORE_HEQ_Start_Date__c, MSD_CORE_HEQ_End_Date__c
                                                   FROM MSD_CORE_HEQ_Integration_Creds__c WHERE 
                                                   MSD_CORE_HEQ_Setting_Name__c = 'Hibbert_Integration'];

                                                   System.debug('Creds>>>>'+Creds);
        
        map<String, String> customSettingMap = new map<String, String>();
        
        customSettingMap.put('appId', Creds.MSD_CORE_HEQ_App_Id__c);
        customSettingMap.put('username', Creds.MSD_CORE_HEQ_User_Name__c);
        customSettingMap.put('password', Creds.MSD_CORE_HEQ_Password__c);
        customSettingMap.put('companyNumber', Creds.MSD_CORE_HEQ_Company_Number__c);
        customSettingMap.put('sessionTimeoutInMin', Creds.MSD_CORE_HEQ_Session_Timeout__c);
        customSettingMap.put('divisionNumber', Creds.MSD_CORE_Division_Number__c);
        customSettingMap.put('EndpointURL', Creds.MSD_CORE_HEQ_Endpoint_URL__c);
        customSettingMap.put('loginServiceSuffix', Creds.MSD_CORE_HEQ_Login_Service_Suffix__c);
        customSettingMap.put('placeOrderServiceSuffix', Creds.MSD_CORE_Place_Order_Service_Suffix__c);
        customSettingMap.put('orderInquiryServiceSuffix', Creds.MSD_CORE_Ord_Inquiry_Service_Suffix__c);
        customSettingMap.put('inventoryServiceEndpoint', Creds.MSD_CORE_Inventory_Service_Endpoint__c);
        customSettingMap.put('inventoryServiceSuffix', Creds.MSD_CORE_Inventory_Service_Suffix__c);     
        customSettingMap.put('s3_Endpoint', Creds.MSD_CORE_S3_Endpoint__c); 
        customSettingMap.put('x-Merck-APIKey', Creds.MSD_CORE_X_Merck_APIKey__c); 
        customSettingMap.put('idp', Creds.MSD_CORE_Idp__c);
        customSettingMap.put('authorization', Creds.MSD_CORE_Authorization__c);
        customSettingMap.put('start_date', String.valueOf(Creds.MSD_CORE_HEQ_Start_Date__c));
        customSettingMap.put('end_date', String.valueOf(Creds.MSD_CORE_HEQ_End_Date__c));

        System.debug('customSettingMap>>>'+customSettingMap);
        
        return customSettingMap;
    }
    
    public static List<String> getMatchingPublicGroupNames(Id userId) {
        Set<String> targetGroups = new Set<String>();
        String groupNames = System.Label.MSD_CORE_HEQ_TargetGroupNames;
        
        if (String.isNotBlank(groupNames) && groupNames.contains(';')) {
            targetGroups.addAll(groupNames.split(';'));
        } else if (String.isNotBlank(groupNames)) {
            targetGroups.add(groupNames);
        }
        
        List<String> matchingGroupNames = new List<String>();
        
        if (userId == null) {
            System.debug('UserId cannot be null');
            return matchingGroupNames;
        }
        
        /* Query groups for the specified user */
        List<GroupMember> userGroupMembers = [
            SELECT Group.DeveloperName
            FROM GroupMember
            WHERE UserOrGroupId = :userId
        ];
        
        /* Collect matching group names based on target groups */
        for (GroupMember member : userGroupMembers) {
            if (targetGroups.contains(member.Group.DeveloperName)) {
                matchingGroupNames.add(member.Group.DeveloperName);
            }
        }
        
        return matchingGroupNames;
    }
    
    public static List<String> getMatchingGroupNames(Id userId) {
        List<String> matchingGroupNames = new List<String>();
        
        if (userId == null) {
            System.debug('UserId cannot be null');
            return matchingGroupNames;
        }
        
        /* Extract target groups from custom label */
        Set<String> targetGroups = new Set<String>();
        String groupNames = System.Label.MSD_CORE_HEQ_TargetGroupNames;
        
        if (String.isNotBlank(groupNames) && groupNames.contains(';')) {
            targetGroups.addAll(groupNames.split(';'));
        } else if (String.isNotBlank(groupNames)) {
            targetGroups.add(groupNames);
        }
        
        if (targetGroups.isEmpty()) {
            System.debug('No target group names specified in custom label');
            return matchingGroupNames;
        }
        
        /* Query CollaborationGroupMember records for the specified user and target groups */
        List<CollaborationGroupMember> userCollaborationGroupMembers = [
            SELECT CollaborationGroup.Name
            FROM CollaborationGroupMember
            WHERE MemberId = :userId
            AND CollaborationGroup.Name IN :targetGroups
        ];
        
        /* Collect matching group names */
        for (CollaborationGroupMember member : userCollaborationGroupMembers) {
            matchingGroupNames.add(member.CollaborationGroup.Name);
        }
        
        return matchingGroupNames;
    }
    
    
    public Static Boolean runningInASandbox {
        get {
            if (runningInASandbox == null) {
                runningInASandbox = [SELECT IsSandbox FROM Organization LIMIT 1].IsSandbox;
            }
            return runningInASandbox;
        }
        set;
    }
    
    /**
* @param length The number of digits to return
* @return a random number the length of the input param length
* @description one limitation, will never start with 0
*/
    public static String generateRandomNumber(Integer length) {
        String result = '';
        while(result.length() < length){
            //Math.abs used to cast Crypto.getRandomLong() to a positive number
            result += String.valueOf(Math.abs(Crypto.getRandomLong()));
        }
        return result.substring(0,length);
    }
    
    public static Boolean isValidChatterGroup(Id linkedEntityId) {
        
        Set<String> allowedGroupNames = new Set<String>();
        String allowedGroupNamesLabel = 'HEQ Admins Group;HEQ Test';
        if (allowedGroupNamesLabel != null && allowedGroupNamesLabel.contains(';')) {
            allowedGroupNames.addAll(allowedGroupNamesLabel.split(';'));
        } else if (allowedGroupNamesLabel != null) {
            allowedGroupNames.add(allowedGroupNamesLabel);
        }
        
        // Query the CollaborationGroup object to check if the LinkedEntityId is a Chatter group
        List<CollaborationGroup> groups = [
            SELECT Id, Name FROM CollaborationGroup WHERE Id = :linkedEntityId
        ];
        
        // If the query returns a result and the group name is in the allowed list, return true
        if (!groups.isEmpty() && allowedGroupNames.contains(groups[0].Name)) {
            return true;
        }
        
        return false;
    }
    
    public static void sendOrderProcessingEmail(String subject, String orderIdList)
    {
        Map<String, String> orderMap = new Map<String, String>(); 
        
        String query = 'SELECT Id, Name,MSD_CORE_Order_Status__c, MSD_CORE_Cust_Order_Number__c, MSD_CORE_Integration_Status__c, MSD_CORE_Requestor__c,'+
            'MSD_CORE_Customer__c, Order_Placement_ID__c, MSD_CORE_Order_Number__c, MSD_CORE_Order_Failure_Reason__c,'+
            'MSD_CORE_HEQ_Tracking_Number__c, MSD_CORE_HEQ_Carrier__c, MSD_CORE_Parent_Order_Id__c '+
            'FROM MSD_CORE_HEQ_Order__c WHERE ' + 'MSD_CORE_Integration_Status__c = \'Failed\'';
        
        if(orderIdList != null && orderIdList != ''){
            if(orderIdList.endsWith(',')){
                orderIdList = orderIdList.removeEnd(',');
                orderIdList = '('+orderIdList+')';
            }
            query += ' WHERE Id IN '+orderIdList;
        }
        system.debug('sendOrderProcessingEmail>>>>query>>>>>>>>' +query);
        for(MSD_CORE_HEQ_Order__c order : Database.query(query))
        { 
            orderMap.put('Reference ID', order.MSD_CORE_Parent_Order_Id__c);
            orderMap.put('Order ID', order.Name);
            orderMap.put('Customer Order Number', order.MSD_CORE_Cust_Order_Number__c);
            orderMap.put('Status', order.MSD_CORE_Order_Status__c);
            orderMap.put('Integration Status', order.MSD_CORE_Integration_Status__c);
            orderMap.put('Requestor', order.MSD_CORE_Requestor__c);
            orderMap.put('Customer', order.MSD_CORE_Customer__c);
            orderMap.put('Failure Reason', order.MSD_CORE_Order_Failure_Reason__c);
            orderMap.put('Tracking number', order.MSD_CORE_HEQ_Tracking_Number__c);
            orderMap.put('Carrier', order.MSD_CORE_HEQ_Carrier__c);           
        }
        system.debug('orderMap-------->>'+orderMap.size());
        if (!orderMap.isEmpty()) {      
            String body = 'The batch job has completed processing. Details below:<br><br>';      
            body += '<table style="border: 1px solid black; border-collapse: collapse; width: 100%;">' +
                '<tr style="background-color: #f2f2f2;">';
            for(string key : orderMap.keySet()){
                body += '<th style="border: 1px solid black; padding: 5px;">' + key + '</th>';
            }
            body += '</tr>';
            body += '<tr>';
            for(string key : orderMap.keySet()){                
                body += '<th style="border: 1px solid black; padding: 5px;">' + orderMap.get(key) + '</th>';  
            }
            body += '</tr>';
            body += '</table>';
            system.debug('Ends with' + body.endsWith('</table>'));
            /* Fetch Health EQ Application Settings */
            MSD_CORE_HEQ_Portal_Setting__mdt[] heqSettings = [select id, MSD_CORE_HEQ_ORG_Wide_Address__c, DeveloperName from MSD_CORE_HEQ_Portal_Setting__mdt where DeveloperName='MSD_CORE_Health_EQ_Portal'];
            String orgwideadd = heqSettings[0].MSD_CORE_HEQ_ORG_Wide_Address__c;
            
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            OrgWideEmailAddress[] owea = [SELECT Id FROM OrgWideEmailAddress WHERE Address = :orgwideadd LIMIT 1];
            if (!owea.isEmpty()) {
                email.setOrgWideEmailAddressId(owea[0].Id);
            }
            // email.setToAddresses(new String[] { 'joshi.ambadas@focalcxm.com' });
            // email.setSubject(subject);
            // email.setHtmlBody(body);
            
            MSD_CORE_HEQ_Order__c ord = [Select id, MSD_CORE_Order_Failure_Reason__c FROM MSD_CORE_HEQ_Order__c limit 1];
            ord.MSD_CORE_Order_Failure_Reason__c = body;
            update ord; 
            system.debug('updated Id: ' + ord.Id);
            
            // Send email
            // Messaging.sendEmail(new Messaging.SingleEmailMessage[] { email });
            
            //
            List<String> lstEmails = null;
            String emailsListFromLabel = Label.MSD_CORE_HEQ_Email_List_For_Job_Emails;
            if(!String.isBlank(emailsListFromLabel)){
                lstEmails = emailsListFromLabel.split(';');
            }
            else{
                lstEmails = new String[] { 'joshi.ambadas@focalcxm.com' };
                    }
            sendEmail(body, subject, lstEmails);
            
        }
        
    }
    
    public static void sendOrderProcessingEmail(String subject, List<Id> orderIdList)
    {
        Map<String, String> orderMap = new Map<String, String>(); 
        
        String query = 'SELECT Id, Name,MSD_CORE_Order_Status__c, MSD_CORE_Cust_Order_Number__c, MSD_CORE_Integration_Status__c, MSD_CORE_Requestor__c,'+
            'MSD_CORE_Customer__c, Order_Placement_ID__c, MSD_CORE_Order_Number__c, MSD_CORE_Order_Failure_Reason__c,'+
            'MSD_CORE_HEQ_Tracking_Number__c, MSD_CORE_HEQ_Carrier__c, MSD_CORE_Parent_Order_Id__c '+
            'FROM MSD_CORE_HEQ_Order__c';
        
        if(orderIdList != null && orderIdList.size() >0){            
            query += ' WHERE Id IN (';
            for(Id id : orderIdList){
                
                query += '\'' + id + '\',';
            }
            if(query.endsWith(',')){
                query = query.removeEnd(',');
            }
            query += ')';
        }
        
        system.debug('sendOrderProcessingEmail>>>>query>>>>>>>>' +query.substringBefore('FROM'));
        system.debug('sendOrderProcessingEmail>>>>query>>>>>>>>' +query.substringAfter('FROM'));
        String body = 'The batch job has completed processing. Details below:<br><br>';      
        body += '<table style="border: 1px solid black; border-collapse: collapse; width: 100%;">' ;
        body += '<tr style="background-color: #ffffff;">';
        body += '<th style="border: 1px solid black; padding: 5px;">Reference ID</th>';
        body += '<th style="border: 1px solid black; padding: 5px;">Order ID</th>';
        body += '<th style="border: 1px solid black; padding: 5px;">Customer Order Number</th>';
        body += '<th style="border: 1px solid black; padding: 5px;">Status</th>';
        body += '<th style="border: 1px solid black; padding: 5px;">Integration Status</th>';
        body += '<th style="border: 1px solid black; padding: 5px;">Requestor</th>';
        body += '<th style="border: 1px solid black; padding: 5px;">Customer</th>';
        body += '<th style="border: 1px solid black; padding: 5px;">Failure Reason</th>';
        body += '<th style="border: 1px solid black; padding: 5px;">Tracking number</th>';
        body += '<th style="border: 1px solid black; padding: 5px;">Carrier</th>';
        body += '</tr>';
        
        system.debug('query--------->>'+query);
        
        for(MSD_CORE_HEQ_Order__c order : Database.query(query)){            
            
            body += '<tr>';
            body += '<td style="border: 1px solid black; padding: 5px;">' + order.MSD_CORE_Parent_Order_Id__c + '</td>';  
            body += '<td style="border: 1px solid black; padding: 5px;">' + order.Name + '</td>';  
            body += '<td style="border: 1px solid black; padding: 5px;">' + order.MSD_CORE_Cust_Order_Number__c + '</td>';  
            body += '<td style="border: 1px solid black; padding: 5px;">' + order.MSD_CORE_Order_Status__c + '</td>';  
            body += '<td style="border: 1px solid black; padding: 5px;">' + order.MSD_CORE_Integration_Status__c + '</td>';  
            body += '<td style="border: 1px solid black; padding: 5px;">' + order.MSD_CORE_Requestor__c + '</td>';  
            body += '<td style="border: 1px solid black; padding: 5px;">' + order.MSD_CORE_Customer__c + '</td>';  
            body += '<td style="border: 1px solid black; padding: 5px;">' + order.MSD_CORE_Order_Failure_Reason__c + '</td>';  
            body += '<td style="border: 1px solid black; padding: 5px;">' + order.MSD_CORE_HEQ_Tracking_Number__c + '</td>';  
            body += '<td style="border: 1px solid black; padding: 5px;">' + order.MSD_CORE_HEQ_Carrier__c + '</td>';  
            body += '</tr>';
            
        }
        body += '</table>';
        List<String> lstEmails = null;
        String emailsListFromLabel = Label.MSD_CORE_HEQ_Email_List_For_Job_Emails;
        if(!String.isBlank(emailsListFromLabel)){
            lstEmails = emailsListFromLabel.split(';');
        }
        else{
            lstEmails = new String[] { 'joshi.ambadas@focalcxm.com' };
                }
        sendEmail(body, subject, lstEmails);        
    }
    
    public static void sendEmail(string body, string subject, list<String> emailAddresses){
        /* Fetch Health EQ Application Settings */
        MSD_CORE_HEQ_Portal_Setting__mdt[] heqSettings = [select id, MSD_CORE_HEQ_ORG_Wide_Address__c, DeveloperName from MSD_CORE_HEQ_Portal_Setting__mdt where DeveloperName='MSD_CORE_Health_EQ_Portal'];
        String orgwideadd = heqSettings[0].MSD_CORE_HEQ_ORG_Wide_Address__c;
        
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        OrgWideEmailAddress[] owea = [SELECT Id FROM OrgWideEmailAddress WHERE Address = :orgwideadd LIMIT 1];
        if (!owea.isEmpty()) {
            email.setOrgWideEmailAddressId(owea[0].Id);
        }
        email.setToAddresses(emailAddresses);
        email.setSubject(subject);
        email.setHtmlBody(body);
        
        // Send email
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { email });
        
    }
    
    public static map<string, Map<String, String>> getTBTVariableSectionsMapping(){
        List<MSD_CORE_HEQ_Variable_Sections_Mapping__mdt> variableSectionMappingList = MSD_CORE_HEQ_Variable_Sections_Mapping__mdt.getAll().values();
        Map<String, Map<String, String>> tbtMap = new Map<String, Map<String, String>>();
        for(MSD_CORE_HEQ_Variable_Sections_Mapping__mdt variableSectionMapping : variableSectionMappingList){
            Map<String, String> variableSectionValuesMap = new Map<String, String>();
            
            variableSectionValuesMap.put('MSD_CORE_HEQ_Field_API_Name__c', variableSectionMapping.MSD_CORE_HEQ_Field_API_Name__c);
            variableSectionValuesMap.put('MSD_CORE_HEQ_Object_Name__c', variableSectionMapping.MSD_CORE_HEQ_Object_Name__c);
            variableSectionValuesMap.put('MSD_CORE_HEQ_Static_Text__c', variableSectionMapping.MSD_CORE_HEQ_Static_Text__c);
            variableSectionValuesMap.put('MSD_CORE_HEQ_Type__c', variableSectionMapping.MSD_CORE_HEQ_Type__c);
            variableSectionValuesMap.put('MSD_CORE_HEQ_RecId_API_Name__c', variableSectionMapping.MSD_CORE_HEQ_RecId_API_Name__c);
            
            tbtMap.put(variableSectionMapping.MSD_CORE_HEQ_Element_Name__c, variableSectionValuesMap);
        }
        
        return tbtMap;
    }
    
    public static map<id, ContentDocumentLink> getUserContentDocumentLinks(){
        Id userId = UserInfo.getUserId();
        Id userEntityId;
        
        user a = [SELECT AccountId, Profile.Name FROM User WHERE Id = :userId LIMIT 1];
        Id accountId = a.AccountId;
        
        if(a.Profile.Name == Label.MSD_CORE_HEQ_CustomerProfile){
            userEntityId = accountId;
        }else{
            userEntityId = userId;
        }
        
        Map<Id, ContentDocumentLink> mapUserCDL = new Map<Id, ContentDocumentLink>();
        
        List<ContentDocumentLink> documentLinks = new List<ContentDocumentLink>();
        
        documentLinks = [SELECT Id, ContentDocumentId 
                         FROM ContentDocumentLink 
                         WHERE LinkedEntityId = :userEntityId];
        
        for(ContentDocumentLink cdl: documentLinks){
            mapUserCDL.put(cdl.ContentDocumentId, cdl);
        }                                        
        return mapUserCDL;
    }

    public static void sendEmailsForShippedStatus(MSD_CORE_HEQ_Order__c order) {
        System.debug('sendEmailsForShippedStatus - Started for order: ' + order.Id);
        
        try {
            String sendemail = order.MSD_CORE_Requestor__r.Email;
            String formattedCreatedDate = order.CreatedDate.format('MM/dd/yyyy');
            String formattedLastModifiedDate = order.LastModifiedDate.format('MM/dd/yyyy');
            EmailTemplate aeTemplate = [
                SELECT Id, HtmlValue, Subject 
                FROM EmailTemplate 
                WHERE Name = 'HEQ Your order has been shipped email' 
                LIMIT 1
            ];
            System.debug('Fetched Email Template for CANCEL: ' + aeTemplate.Id);
            
            String emailBody = aeTemplate.HtmlValue;
            String aeAddress = '';
            String aeState = '';
            String aeZipCode = '';
            
            System.debug('### aeAddress List: ' + order.MSD_CORE_Requestor__r.Address);
            if (order.MSD_CORE_Requestor__r != null && order.MSD_CORE_Requestor__r.Address != null) {
                System.debug('### Entered');
                aeAddress = order.MSD_CORE_Requestor__r.Address.getStreet() != null ? order.MSD_CORE_Requestor__r.Address.getStreet() : '';
                aeState = order.MSD_CORE_Requestor__r.Address.getState() != null ? order.MSD_CORE_Requestor__r.Address.getState() : '';
                aeZipCode = order.MSD_CORE_Requestor__r.Address.getPostalCode() != null ? order.MSD_CORE_Requestor__r.Address.getPostalCode() : '';
            }
            System.debug('### aeAddress: ' + aeAddress);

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
                .replace('{address}', 
                    (order.MSD_CORE_HEQ_Address__r != null && order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_1__c != null 
                        ? order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_1__c 
                        : '') + ' ' +
                    (order.MSD_CORE_HEQ_Address__r != null && order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_2__c != null 
                        ? ' ' + order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_2__c 
                        : '')
                )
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

            // Initialize the HTML string for the entire table
            String emailHtml = '<table style="font-family: \'Invention\', sans-serif; width: 90%; margin-left:24px; margin-right:24px; border-collapse: collapse;">' +
                            '<tbody>' +
                            '<tr style="border-bottom: 2px solid;">' +
                            '<th style="padding: 8px; text-align: left;">Offer ID</th>' +
                            '<th style="padding: 8px; text-align: left;">Description</th>' +
                            '<th style="padding: 8px; text-align: left;">To Ship Quantity</th>' +
                            '</tr>';

            // Initialize the dynamic order items HTML content
            String orderItemsHtml = '';

            // Loop through the related items if there are any
            if (order.HEQ_Order_Items__r != null && order.HEQ_Order_Items__r.size() > 0) {
                // Loop through each related order item and build the HTML rows
                for (MSD_CORE_HEQ_Order_Items__c item : order.HEQ_Order_Items__r) {
                    // Replace null values with blank
                    String itemCode = (item.MSD_CORE_HEQ_ItemCode__c != null) ? item.MSD_CORE_HEQ_ItemCode__c : '';
                    String printFileName = (item.MSD_CORE_Print_File_Name__c != null) ? item.MSD_CORE_Print_File_Name__c : '';
                    String itemQuantity = (item.MSD_CORE_Item_Quantity__c != null) ? String.valueOf(item.MSD_CORE_Item_Quantity__c) : '';

                    // Build the HTML row for the item
                    orderItemsHtml += '<tr style="border-bottom: 2px solid #ddd;">';
                    orderItemsHtml += '<td style="font-family: \'Invention\'; padding: 8px;">' + itemCode + '</td>';
                    orderItemsHtml += '<td style="font-family: \'Invention\'; padding: 8px;">' + printFileName + '</td>';
                    orderItemsHtml += '<td style="text-align: right; padding: 8px;">' + itemQuantity + '</td>';
                    orderItemsHtml += '</tr>';
                }
            } else {
                // If there are no items, show a message
                orderItemsHtml += '<tr><td colspan="3" style="text-align: center; padding: 8px;">No Items</td></tr>';
            }

            // Close the table and insert the dynamically generated order items
            emailHtml += orderItemsHtml + '</tbody></table>';
            emailBody = emailBody.replace('{resourceList}', emailHtml);
            
            String formattedSubject = aeTemplate.Subject;
            formattedSubject = formattedSubject.replace('{orderNum}', order.MSD_CORE_Cust_Order_Number__c != null ? order.MSD_CORE_Cust_Order_Number__c : '');
            
            System.debug('Customized Email Body for CANCEL: ' + emailBody);
            System.debug('Customized Email Subject for CANCEL: ' + formattedSubject);
            
            MSD_CORE_HEQ_OrderStatusHandler.sendEmail(order, emailBody, formattedSubject, sendemail);
        } catch (Exception e) {
            System.debug('Error sending email for CANCEL status: ' + e.getMessage() + ' (Line: ' + e.getLineNumber() + ')');
        }
    }
}