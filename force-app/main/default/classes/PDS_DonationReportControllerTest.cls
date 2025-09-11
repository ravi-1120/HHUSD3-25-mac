/**
* @File Name : PDS_DonationReportControllerTest.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : September 1, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 1, 2025 |   | Initial Version
**/

@IsTest
public class PDS_DonationReportControllerTest {
    
    // Private mock class for SchedulableContext in test context
    private class MockSchedulableContext implements System.SchedulableContext {
        public String getJobId() { return '123456'; }
        public Id getTriggerId() { return UserInfo.getUserId(); } 
    }
    
    @IsTest
    static void testgenerateAndSendReports() {
        
        PDS_Donation_Request__c request = new PDS_Donation_Request__c(
            Name = 'A-1234',
            PDS_Donation_Request_Status__c = 'Draft'
        );
        insert request;
        
        Date lastMonthStart = Date.today().toStartOfMonth().addMonths(-1);
        Date thisMonthStart = Date.today().toStartOfMonth();
        
        List<PDS_Product_Line_Item__c> items = new List<PDS_Product_Line_Item__c>();
        items.add(new PDS_Product_Line_Item__c(
            PDS_Country__c = 'India',
            PDS_Donation_Request__c = request.Id,
            PDS_Ship_Date__c = lastMonthStart,
            PDS_Shipping_Status__c='Delivered'
        ));
        items.add(new PDS_Product_Line_Item__c(
            PDS_Country__c = 'France',
            PDS_Donation_Request__c = request.Id,
            PDS_Shipping_Status__c='Shipped'
        ));
        insert items;
        
        Test.startTest();
        
        // Properly pass the mock SchedulableContext
        PDS_DonationReportController ctrl = new PDS_DonationReportController();
        ctrl.execute(new MockSchedulableContext());
        
        PDS_DonationReportController.generateAndSendReports();
        Test.stopTest();
        
    }
    @testSetup
    static void setupData() {
        // Create Account, Product, Donation Request for lookup fields
        Account acc = new Account(Name = 'Test Account');
        insert acc;
        
        PDS_Donation_Request__c req = new PDS_Donation_Request__c(
            PDS_Region__c = 'LATAM',
            PDS_Country__c = 'India',
            PDS_Donation_Request_Status__c = 'Draft'
        );
        insert req;
        
        PDS_Product__c product = new PDS_Product__c(Name = 'Test Product');
        insert product;
        
        // Line Item
        PDS_Product_Line_Item__c lineItem = new PDS_Product_Line_Item__c(
            PDS_Donation_Request__c = req.Id,
            PDS_Product__c = product.Id,
            PDS_Quantity__c = 100,
            PDS_Quantity_Shipped__c = 75,
            PDS_Expiration_Date__c = Date.today().addDays(30),
            PDS_Shipping_Status__c='Shipped'
        );
        insert lineItem;
    }
    
    @isTest
    static void testBuildXLSContentFromMetadata() {
        // Query test line item
        List<PDS_Product_Line_Item__c> items = [
            SELECT Id, Name, PDS_Quantity__c, PDS_Quantity_Shipped__c, PDS_Expiration_Date__c,
            PDS_Donation_Request__r.PDS_Region__c, PDS_Donation_Request__r.PDS_Country__c
            FROM PDS_Product_Line_Item__c LIMIT 1
        ];
        
        // Fake metadata records
        List<MEDs_Reports_Field_Set__mdt> fieldDefs = new List<MEDs_Reports_Field_Set__mdt>{
            new MEDs_Reports_Field_Set__mdt(
                DeveloperName = 'Qty',
                Record_Type__c = 'DonationLine',
                Field_API_Name__c = 'PDS_Quantity__c',
                Field_Header__c = 'Quantity'
            ),
                new MEDs_Reports_Field_Set__mdt(
                    DeveloperName = 'Shipped',
                    Record_Type__c = 'DonationLine',
                    Field_API_Name__c = 'PDS_Quantity_Shipped__c',
                    Field_Header__c = 'Shipped Qty'
                ),
                new MEDs_Reports_Field_Set__mdt(
                    DeveloperName = 'Expiry',
                    Record_Type__c = 'DonationLine',
                    Field_API_Name__c = 'PDS_Expiration_Date__c',
                    Field_Header__c = 'Expiry Date'
                ),
                new MEDs_Reports_Field_Set__mdt(
                    DeveloperName = 'Region',
                    Record_Type__c = 'DonationLine',
                    Field_API_Name__c = 'PDS_Donation_Request__r.PDS_Region__c',
                    Field_Header__c = 'Region'
                )
                };
                    
                Test.startTest();
        		String html = PDS_DonationReportController.buildXLSContentFromMetadata(items, 'DonationLine', fieldDefs);
        		Test.stopTest();
        
        System.assert(html.contains('<table'), 'Table should exist');
        System.assert(html.contains('Quantity'), 'Quantity header should be present');
        System.assert(html.contains('Shipped Qty'), 'Shipped Qty header should be present');
        System.assert(html.contains('Expiry Date'), 'Expiry Date header should be present');
        System.assert(!html.contains('Region'), 'Region should be excluded');
        System.assert(html.contains('<td>100</td>'), 'Quantity value should be 100');
        System.assert(html.contains('<td>75</td>'), 'Quantity Shipped should be 75');
    }
    
    @isTest
    static void testGetFieldValue() {
        // Fetch a donation request with region
        PDS_Donation_Request__c req = [
            SELECT Id, PDS_Region__c 
            FROM PDS_Donation_Request__c 
            LIMIT 1
        ];
        
        // Fetch a product line item with relationship
        PDS_Product_Line_Item__c item = [
            SELECT Id, PDS_Quantity__c, PDS_Donation_Request__r.PDS_Region__c
            FROM PDS_Product_Line_Item__c 
            LIMIT 1
        ];
        
        // Direct field
        Object qty = PDS_DonationReportController.getFieldValue(item, 'PDS_Quantity__c');
        System.assertEquals(item.PDS_Quantity__c, qty, 'Quantity should be fetched correctly');
        
        // Related field
        Object region = PDS_DonationReportController.getFieldValue(item, 'PDS_Donation_Request__r.PDS_Region__c');
        System.assertEquals(req.PDS_Region__c, region, 'Region should be fetched from related object');
    }
    
    
    @isTest
    static void testFormatValue() {
        // Decimal (Quantity)
        String decStr = PDS_DonationReportController.formatValue(Decimal.valueOf(55), 'PDS_Quantity__c');
        System.assertEquals('55', decStr);
        
        // Date
        Date dt = Date.today();
        String dateStr = PDS_DonationReportController.formatValue(dt, 'PDS_Expiration_Date__c');
        System.assertEquals(dt.format(), dateStr);
        
        // DateTime
        DateTime dttm = DateTime.now();
        String dtmStr = PDS_DonationReportController.formatValue(dttm, 'CreatedDate');
        System.assertEquals(dttm.date().format(), dtmStr);
        
        // String field
        String strVal = PDS_DonationReportController.formatValue('Sample', 'Name');
        System.assertEquals('Sample', strVal);
        
        // Null value
        String nullVal = PDS_DonationReportController.formatValue(null, 'Name');
        System.assertEquals('', nullVal);
    }
    
}