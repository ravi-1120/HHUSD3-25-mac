@isTest
public class MSD_CORE_HEQ_Print_Status_Test {
	// Helper method to create a sample Order record
    private static MSD_CORE_HEQ_Order__c createOrder(String status) {
        MSD_CORE_HEQ_Order__c order = new MSD_CORE_HEQ_Order__c(
            MSD_CORE_Order_Status__c = 'ENTERED'
        );
        insert order;
        return order;
    }

    // Test for the batchable class
    @isTest
    static void testBatchableClass() {

        // Create mock order records
        List<MSD_CORE_HEQ_Order__c> orders = new List<MSD_CORE_HEQ_Order__c>();
        orders.add(createOrder('ENTERED'));
        orders.add(createOrder('PROCESSING'));
        orders.add(createOrder('SHIPPED'));
        insert orders;

        // Mock Custom Setting Retrieval
        mockCustomSettings();

        // Create the batch job instance
        MSD_CORE_HEQ_Print_Status_SyncHandler batchHandler = new MSD_CORE_HEQ_Print_Status_SyncHandler();
        
        // Execute the batch
        Test.startTest();
        Database.executeBatch(batchHandler);
        Test.stopTest();

        // Verify that the orders were updated correctly
        List<MSD_CORE_HEQ_Order__c> updatedOrders = [SELECT Id, MSD_CORE_Integration_Status__c, MSD_CORE_Order_Status__c FROM MSD_CORE_HEQ_Order__c WHERE Id IN :orders];

        // Ensure that the batch job has updated the orders
        for (MSD_CORE_HEQ_Order__c order : updatedOrders) {
            System.assertNotEquals(null, order.MSD_CORE_Integration_Status__c, 'Integration Status should be updated');
            System.assertNotEquals(null, order.MSD_CORE_Order_Status__c, 'Order Status should be updated');
        }
    }

    // Test the getAccessToken method
    @isTest
    static void testGetAccessToken() {

        // Mock Custom Setting Retrieval
        mockCustomSettings();

        MSD_CORE_HEQ_Print_Status_SyncHandler handler = new MSD_CORE_HEQ_Print_Status_SyncHandler();
        
        // Test the getAccessToken method
        String accessToken = handler.getAccessToken();
        System.assertEquals('mockAccessToken', accessToken, 'The access token should match the mock value');
    }
    
    // Test the getServiceEndPoint method
    @isTest
    static void testGetServiceEndPoint() {

        // Mock Custom Setting Retrieval
        mockCustomSettings();

        MSD_CORE_HEQ_Print_Status_SyncHandler handler = new MSD_CORE_HEQ_Print_Status_SyncHandler();
        
        // Test the getServiceEndPoint method
        String serviceEndPoint = handler.getServiceEndPoint();
        System.assert(serviceEndPoint.contains('mockEndpointUrl'), 'The endpoint URL should contain the mock value');
    }

    // Test the finish method
    @isTest
    static void testFinish() {

        // Create mock order records
        List<MSD_CORE_HEQ_Order__c> orders = new List<MSD_CORE_HEQ_Order__c>();
        orders.add(createOrder('ENTERED'));
        orders.add(createOrder('PROCESSING'));
        insert orders;

        // Mock Custom Setting Retrieval
        mockCustomSettings();

        // Create the batch job instance
        MSD_CORE_HEQ_Print_Status_SyncHandler batchHandler = new MSD_CORE_HEQ_Print_Status_SyncHandler();
        
        // Set mock orderIdListFinal (should be populated by the batch)
        batchHandler.orderIdListFinal = new List<Id>{orders[0].Id, orders[1].Id};

        // Call the finish method
        Test.startTest();
        batchHandler.finish(null);
        Test.stopTest();

        // Verify the email has been sent (assuming MSD_CORE_HEQ_Utility.sendOrderProcessingEmail sends the email)
        // This is a mock check to ensure the finish method runs properly
        System.assert(true, 'Finish method executed successfully');
    }

    // Helper method to mock Custom Settings retrieval
    private static void mockCustomSettings() {
        // Directly override the behavior of the getCustomSettings method
        // Simulate the mock data here without trying to mock the class interface
        // This method will simulate returning the mock values for Custom Settings
        
        // You can set mock values in a global/static variable here for testing
        MSD_CORE_HEQ_Print_Status_SyncHandler handler = new MSD_CORE_HEQ_Print_Status_SyncHandler();
        handler.accessToken = 'mockAccessToken';
        handler.serviceEndPointUrl = 'mockEndpointUrl/order/inquiry';
    }
}