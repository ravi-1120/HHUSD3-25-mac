/**
* @File Name : PDS_DonationReportController.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : July 1, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | July 1, 2025 |   | Initial Version
**/
public class PDS_DonationReportController implements Schedulable {
   public void execute(SchedulableContext sc) {
       generateAndSendReports();
   }
//public class PDS_DonationReportController{
    public static void generateAndSendReports() {
        Date today = Date.today();

        // Current month window
        Date thisMonthStart = today.toStartOfMonth();
        // Date nextMonthStart = today.toStartOfMonth().addMonths(1);
        Date lastMonthStart = thisMonthStart.addMonths(-1);
        System.debug('lastMonthStart'+lastMonthStart);

        // For email subject/label
        // DateTime dt = DateTime.newInstance(thisMonthStart.year(), thisMonthStart.month(), 1);
        DateTime dt = DateTime.newInstance(thisMonthStart.year(), lastMonthStart.month(), 1);
        String monthLabel = dt.format('MMMM yyyy', 'GMT');

        // Country → Region map
        Map<String, String> countryToRegion = new Map<String, String>();

        List<MSD_CORE_Country_Region_Mapping__mdt> mappings = [
            SELECT MSD_CORE_Country__c, MSD_CORE_Region__c, MSD_CORE_isActive__c, MSD_CORE_isIncluded__c 
            FROM MSD_CORE_Country_Region_Mapping__mdt
            WHERE MSD_CORE_isActive__c = true
            AND (MSD_CORE_isIncluded__c LIKE '%MEDs%')
        ];
        for (MSD_CORE_Country_Region_Mapping__mdt mapping : mappings) {
            if (String.isNotBlank(mapping.MSD_CORE_Country__c) && String.isNotBlank(mapping.MSD_CORE_Region__c)) {
                countryToRegion.put(mapping.MSD_CORE_Country__c, mapping.MSD_CORE_Region__c);
            }
        }

        // Field metadata
        List<MEDs_Reports_Field_Set__mdt> fieldDefs = [SELECT DeveloperName, Record_Type__c, Field_API_Name__c, Field_Header__c, Object_API_Name__c FROM MEDs_Reports_Field_Set__mdt];

        // Build field sets for MDP/MMOP and EDP
        Set<String> mdpmmopFields = new Set<String>{'Id'};
        Set<String> edpFields = new Set<String>{'Id'};
        for (MEDs_Reports_Field_Set__mdt def : fieldDefs) {
            for (String rt : def.Record_Type__c.split(',')) {
                String trimmedRt = rt.trim();
                if (trimmedRt == 'MDP' || trimmedRt == 'MMOP') {
                    if (String.isNotBlank(def.Field_API_Name__c)) {
                        mdpmmopFields.add(def.Field_API_Name__c.trim());
                    }
                } else if (trimmedRt == 'EDP') {
                    if (String.isNotBlank(def.Field_API_Name__c)) {
                        edpFields.add(def.Field_API_Name__c.trim());
                    }
                }
            }
        }

        // Dynamic SOQL for both types - filter by CreatedDate for current month
        // String mdpmmopQuery = 'SELECT ' + String.join(new List<String>(mdpmmopFields), ', ') +
        //     ' FROM PDS_Product_Line_Item__c WHERE PDS_Donation_Request__r.RecordType.DeveloperName IN (\'MDP\',\'MMOP\')' +
        //     ' AND PDS_Donation_Request__r.CreatedDate >= :thisMonthStart' +
        //     ' AND PDS_Donation_Request__r.CreatedDate < :nextMonthStart';

        // String edpQuery = 'SELECT ' + String.join(new List<String>(edpFields), ', ') +
        //     ' FROM PDS_Product_Line_Item__c WHERE PDS_Donation_Request__r.RecordType.DeveloperName = \'EDP\'' +
        //     ' AND PDS_Donation_Request__r.CreatedDate >= :thisMonthStart' +
        //     ' AND PDS_Donation_Request__r.CreatedDate < :nextMonthStart';

        // Dynamic SOQL for both types - filter by CreatedDate for previous month
        // String mdpmmopQuery = 'SELECT ' + String.join(new List<String>(mdpmmopFields), ', ') +
        //     ' FROM PDS_Product_Line_Item__c WHERE PDS_Donation_Request__r.RecordType.DeveloperName IN (\'MDP\',\'MMOP\')' +
        //     // ' AND PDS_Donation_Request__r.CreatedDate >= :lastMonthStart' +
        //     // ' AND PDS_Donation_Request__r.CreatedDate < :thisMonthStart';
        //     ' AND PDS_Ship_Date__c >= :lastMonthStart' +
        //     ' AND PDS_Ship_Date__c < :thisMonthStart';            

        // String edpQuery = 'SELECT ' + String.join(new List<String>(edpFields), ', ') +
        //     ' FROM PDS_Product_Line_Item__c WHERE PDS_Donation_Request__r.RecordType.DeveloperName = \'EDP\'' +
        //     ' AND PDS_Donation_Request__r.CreatedDate >= :lastMonthStart' +
        //     ' AND PDS_Donation_Request__r.CreatedDate < :thisMonthStart';


        // MDP/MMOP Query
        String mdpmmopQuery = 
            'SELECT ' + String.join(new List<String>(mdpmmopFields), ', ') +
            ' FROM PDS_Product_Line_Item__c' +
            ' WHERE PDS_Donation_Request__r.RecordType.DeveloperName IN (\'MDP\', \'MMOP\')' +
            ' AND LastModifiedDate >= :lastMonthStart' +
            ' AND LastModifiedDate < :thisMonthStart' +
            ' AND PDS_Shipping_Status__c IN (\'Delivered\', \'Shipped\')';

        // EDP Query
        String edpQuery = 
            'SELECT ' + String.join(new List<String>(edpFields), ', ') +
            ' FROM PDS_Product_Line_Item__c' +
            ' WHERE PDS_Donation_Request__r.RecordType.DeveloperName = \'EDP\'' +  
            ' AND PDS_Donation_Request__r.LastModifiedDate >= :lastMonthStart' +
            ' AND PDS_Donation_Request__r.LastModifiedDate < :thisMonthStart' +
            ' AND PDS_Donation_Request__r.PDS_Donation_Request_Status__c = \'Approved\'';


    //  // MDP/MMOP Query
    //     String mdpmmopQuery = 
    //         'SELECT ' + String.join(new List<String>(mdpmmopFields), ', ') +
    //         ' FROM PDS_Product_Line_Item__c' +
    //         ' WHERE PDS_Donation_Request__r.RecordType.DeveloperName IN (\'MDP\', \'MMOP\')' +
    //         ' AND LastModifiedDate >= :thisMonthStart' +
    //         ' AND LastModifiedDate < :nextMonthStart' +
    //         ' AND PDS_Shipping_Status__c IN (\'Delivered\', \'Shipped\')';

    //     // EDP Query
    //     String edpQuery = 
    //         'SELECT ' + String.join(new List<String>(edpFields), ', ') +
    //         ' FROM PDS_Product_Line_Item__c' +
    //         ' WHERE PDS_Donation_Request__r.RecordType.DeveloperName = \'EDP\'' +
    //         ' AND PDS_Donation_Request__r.LastModifiedDate >= :thisMonthStart' +
    //         ' AND PDS_Donation_Request__r.LastModifiedDate < :nextMonthStart' +
    //         ' AND PDS_Donation_Request__r.PDS_Donation_Request_Status__c = \'Approved\'';


        List<PDS_Product_Line_Item__c> mdpmmopItems = Database.query(mdpmmopQuery);
        List<PDS_Product_Line_Item__c> edpItems = Database.query(edpQuery);

        // Group items by Region
        Map<String, List<PDS_Product_Line_Item__c>> regionToMDPMMOP = new Map<String, List<PDS_Product_Line_Item__c>>();
        Map<String, List<PDS_Product_Line_Item__c>> regionToEDP = new Map<String, List<PDS_Product_Line_Item__c>>();

        for (PDS_Product_Line_Item__c item : mdpmmopItems) {
            System.debug('mdpmmopitem' +item);
            if (item.PDS_Donation_Request__r == null) continue;
            String region = countryToRegion.get(item.PDS_Country__c);
            System.debug('mdpmmopRegion' +region);
            if (String.isBlank(region)) continue;
            if (!regionToMDPMMOP.containsKey(region)) regionToMDPMMOP.put(region, new List<PDS_Product_Line_Item__c>());
            regionToMDPMMOP.get(region).add(item);
        }

        for (PDS_Product_Line_Item__c item : edpItems) {
            System.debug('edpItem' +item);
            if (item.PDS_Donation_Request__r == null) continue;
            // String region = item.PDS_Donation_Request__r.PDS_Region__c;
            String region = countryToRegion.get(item.PDS_Donation_Request__r.PDS_Country__c);
            System.debug('edpRegion' +region);
            if (String.isBlank(region)) continue;
            if (!regionToEDP.containsKey(region)) regionToEDP.put(region, new List<PDS_Product_Line_Item__c>());
            regionToEDP.get(region).add(item);
        }

        // Load Region → Email and Manager Name mappings
        Map<String, String> regionToEmail = new Map<String, String>();
        Map<String, String> regionToManagerName = new Map<String, String>();
        for (Entity__mdt mapping : [SELECT DeveloperName, Regional_Manager_Email__c, Regional_Manager_Name__c FROM Entity__mdt]) 
        {
            regionToEmail.put(mapping.DeveloperName, mapping.Regional_Manager_Email__c);
            regionToManagerName.put(mapping.DeveloperName, mapping.Regional_Manager_Name__c);
        }

        // OrgWide Email ID setup
        Id orgWideEmailId = null;
        List<PDS_Application_Setting__mdt> pdsSettings = [SELECT PDS_OrgWideEmailAddress__c FROM PDS_Application_Setting__mdt WHERE DeveloperName = 'MDP_Flow_Settings'];
        if (!pdsSettings.isEmpty()) {
            String orgWideEmail = pdsSettings[0].PDS_OrgWideEmailAddress__c;
            List<OrgWideEmailAddress> oweaList = [SELECT Id FROM OrgWideEmailAddress WHERE Address = :orgWideEmail LIMIT 1];
            if (!oweaList.isEmpty()) orgWideEmailId = oweaList[0].Id;
        }

        // Load email templates
        Map<String, String> templateMap = getEmailTemplates();
        List<Messaging.SingleEmailMessage> allEmails = new List<Messaging.SingleEmailMessage>();

        // Process each region independently for MDP/MMOP and EDP
        for (String region : regionToEmail.keySet()) {
            String recipientEmail = regionToEmail.get(region);
            String managerName = regionToManagerName.get(region);
            if (String.isBlank(recipientEmail) || String.isBlank(managerName)) continue;
            // if (String.isBlank(recipientEmail)) continue;
            // String managerName = regionToManagerName.containsKey(region) ? regionToManagerName.get(region) : 'Team';
            Boolean hasMDPMMOP = regionToMDPMMOP.containsKey(region) && !regionToMDPMMOP.get(region).isEmpty();
            Boolean hasEDP = regionToEDP.containsKey(region) && !regionToEDP.get(region).isEmpty();

            // --- MDP/MMOP ---
            if (hasMDPMMOP) {
                EmailContext ctxMDP = new EmailContext();
                ctxMDP.region = region;
                ctxMDP.recipientEmail = recipientEmail;
                ctxMDP.orgWideEmailId = orgWideEmailId;
                ctxMDP.managerName = managerName;
                ctxMDP.templateMap = templateMap;
                ctxMDP.templateKey = 'MEDs_Monthly_Report_to_RM_MDP_and_MMOP';
                ctxMDP.subject = 'SIS Monthly Donation Report - ' + monthLabel;
                ctxMDP.xlsContent = buildXLSContentFromMetadata(regionToMDPMMOP.get(region), 'MDP', fieldDefs);
                ctxMDP.fileNamePrefix = 'MDP_MMOP_Donation_Report_';
                sendDonationEmail(ctxMDP, allEmails, false);
            } else {
                EmailContext ctxNoMDP = new EmailContext();
                ctxNoMDP.region = region;
                ctxNoMDP.recipientEmail = recipientEmail;
                ctxNoMDP.orgWideEmailId = orgWideEmailId;
                ctxNoMDP.managerName = managerName;
                ctxNoMDP.templateMap = templateMap;
                ctxNoMDP.templateKey = 'MEDs_Monthly_Email_with_No_Data';
                ctxNoMDP.subject = 'SIS Monthly Donation Report - No MDP/MMOP Donations ' + region + '';
                ctxNoMDP.xlsContent = null;
                ctxNoMDP.fileNamePrefix = null;
                sendDonationEmail(ctxNoMDP, allEmails, true);
            }

            // --- EDP ---
            if (hasEDP) {
                EmailContext ctxEDP = new EmailContext();
                ctxEDP.region = region;
                ctxEDP.recipientEmail = recipientEmail;
                ctxEDP.orgWideEmailId = orgWideEmailId;
                ctxEDP.managerName = managerName;
                ctxEDP.templateMap = templateMap;
                ctxEDP.templateKey = 'MEDs_Monthly_Report_to_ED';
                ctxEDP.subject = 'SIS Monthly Donation Report - ' + monthLabel;
                ctxEDP.xlsContent = buildXLSContentFromMetadata(regionToEDP.get(region), 'EDP', fieldDefs);
                ctxEDP.fileNamePrefix = 'EDP_Donation_Report_';
                sendDonationEmail(ctxEDP, allEmails, false);
            } else {
                EmailContext ctxNoEDP = new EmailContext();
                ctxNoEDP.region = region;
                ctxNoEDP.recipientEmail = recipientEmail;
                ctxNoEDP.orgWideEmailId = orgWideEmailId;
                ctxNoEDP.managerName = managerName;
                ctxNoEDP.templateMap = templateMap;
                ctxNoEDP.templateKey = 'MEDs_Monthly_Email_with_No_Data';
                ctxNoEDP.subject = 'SIS Monthly Donation Report - No EDP Donations (' + region + ')';
                ctxNoEDP.xlsContent = null;
                ctxNoEDP.fileNamePrefix = null;
                sendDonationEmail(ctxNoEDP, allEmails, true);
            }
        }
        System.debug('Emails prepared to send: ' + allEmails.size());

        for (Messaging.SingleEmailMessage email : allEmails) {
            System.debug('Email to: ' + String.join(email.getToAddresses(), ', '));
        }
        // Send all emails
        if (!allEmails.isEmpty()) {
            Messaging.sendEmail(allEmails);
        }

    }

    // Send email for reports and no-data emails
    private static void sendDonationEmail(EmailContext ctx, List<Messaging.SingleEmailMessage> allEmails, Boolean noData) {
        Messaging.SingleEmailMessage msg = new Messaging.SingleEmailMessage();
        msg.setToAddresses(new List<String>{ctx.recipientEmail});
        msg.setSubject(ctx.subject);

        String emailBody = getEmailBody(ctx.templateKey, ctx.templateMap, ctx.region, ctx.managerName);
        msg.setHtmlBody(emailBody);

        if (!noData && !String.isBlank(ctx.xlsContent) && !String.isBlank(ctx.fileNamePrefix)) {
            Messaging.EmailFileAttachment file = new Messaging.EmailFileAttachment();
            // file.setFileName(ctx.fileNamePrefix + Date.today().format() + '.xls');
            Date todayDate = Date.today();
            file.setFileName(ctx.fileNamePrefix + todayDate.format().replace('/', '-') + '.xls');
            file.setBody(Blob.valueOf(ctx.xlsContent));
            msg.setFileAttachments(new List<Messaging.EmailFileAttachment>{file});
        }

        if (ctx.orgWideEmailId != null) {
            msg.setOrgWideEmailAddressId(ctx.orgWideEmailId);
        }

        allEmails.add(msg);
    }
    //get email templates
    private static Map<String, String> getEmailTemplates() {
        Map<String, String> templateMap = new Map<String, String>();
        List<EmailTemplate> templates = [
            SELECT Id, HtmlValue, DeveloperName 
            FROM EmailTemplate 
            WHERE DeveloperName IN ('MEDs_Monthly_Report_to_RM_MDP_and_MMOP', 'MEDs_Monthly_Report_to_ED', 'MEDs_Monthly_Email_with_No_Data')
        ];
        for (EmailTemplate et : templates) {
            String html = et.HtmlValue != null ? et.HtmlValue : '';
            templateMap.put(et.DeveloperName, html);
        }
        return templateMap;
    }

    // Build XLS file content as HTML table string
    public static String buildXLSContentFromMetadata(List<PDS_Product_Line_Item__c> items, String recordType, List<MEDs_Reports_Field_Set__mdt> allFieldDefs) {
        List<MEDs_Reports_Field_Set__mdt> fieldDefs = new List<MEDs_Reports_Field_Set__mdt>();
        for (MEDs_Reports_Field_Set__mdt def : allFieldDefs) {
            for (String rt : def.Record_Type__c.split(',')) {
                if (rt.trim() == recordType) {
                // Exclude the region field here
                if (def.Field_API_Name__c == 'PDS_Donation_Request__r.PDS_Region__c') {
                    continue; // skip adding this field to the report
                }
                    fieldDefs.add(def);
                    break;
                }
            }
        }

        String html = '<html><head><meta charset="UTF-8"></head><body><table border="1">';
        html += '<tr>';
        for (MEDs_Reports_Field_Set__mdt def : fieldDefs) {
            html += '<th>' + safe(def.Field_Header__c) + '</th>';
        }
        html += '</tr>';
        for (PDS_Product_Line_Item__c item : items) {
            html += '<tr>';
            for (MEDs_Reports_Field_Set__mdt def : fieldDefs) {
                Object value = getFieldValue(item, def.Field_API_Name__c);
                String displayValue = formatValue(value, def.Field_API_Name__c);
                html += '<td>' + safe(displayValue) + '</td>';
            }
            html += '</tr>';
        }
        html += '</table></body></html>';
        return html;
    }

    // Dynamic field getter
    public static Object getFieldValue(SObject item, String fieldPath) {
        try {
            List<String> parts = fieldPath.split('\\.');
            SObject current = item;
            for (Integer i = 0; i < parts.size() - 1; i++) {
                current = (SObject) current.getSObject(parts[i]);
                if (current == null) {
                    return null;
                }
            }
            return current.get(parts[parts.size() - 1]);
        } catch (Exception e) {
            System.debug('Error getting field value: ' + fieldPath + ' - ' + e.getMessage());
            return null;
        }
    }

    public static String formatValue(Object value, String fieldName) {
        if (value == null) return '';

        if (fieldName.endsWith('Quantity_Shipped__c') || fieldName.contains('Quantity__c')) {
            try {
                Decimal qty = (Decimal)value;
                return qty.setScale(0).format();
            } catch (Exception e) {
                return String.valueOf(value);
            }
        } else if (fieldName.contains('Date')) {
            try {
                if (value instanceof Date) {
                    return ((Date)value).format();
                } else if (value instanceof DateTime) {
                    return ((DateTime)value).date().format();
                } else {
                    return String.valueOf(value);
                }
            } catch (Exception e) {
                return String.valueOf(value);
            }
        } else {
            return String.valueOf(value);
        }
    }


    // Replace placeholders {0} and {1} in templates with manager name and region
    private static String getEmailBody(String templateKey, Map<String, String> templateMap, String region, String managerName) {
        String htmlTemplate = templateMap.get(templateKey);
        if (String.isBlank(htmlTemplate)) {
            return 'Error: Unable to load email template.';
        }
        return htmlTemplate.replace('{0}', managerName).replace('{1}', region);
    }

    // Escape HTML to prevent injection
    private static String safe(Object value) {
        return value == null ? '' : String.valueOf(value).escapeHtml4();
    }
    // Value object to pass email details cleanly
    public class EmailContext {
        public String region;
        public String recipientEmail;
        public Id orgWideEmailId;
        public String managerName;
        public Map<String, String> templateMap;
        public String templateKey;
        public String subject;
        public String xlsContent;     // null or blank for "no data" email
        public String fileNamePrefix; // null for "no data" email
    }
}