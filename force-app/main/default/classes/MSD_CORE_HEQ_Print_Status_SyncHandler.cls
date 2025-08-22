/**
* 	Class		:	MSD_CORE_HEQ_Print_Status_SyncHandler.cls
*	Author		:	Ambadas Joshi (joshi.ambadas@merck.com)
* 	Purpose 	:	Print integration - Sync job for retrieving and updating status of given orders. 
This job will be scheduled based on pre-defined (configured) frequency like once daily.
* 	Date Creaed	:	20-Oct-2024
* 
**/ 
public class MSD_CORE_HEQ_Print_Status_SyncHandler implements DataBase.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{
    public string accessToken;
    public string serviceEndPointUrl;
    public List<Id> orderIdListFinal;
    public Database.QueryLocator start(Database.BatchableContext bc){
        if(String.isEmpty(accessToken)){
            accessToken = getAccessToken();
        }
        if(String.isEmpty(serviceEndPointUrl)){
            serviceEndPointUrl = getServiceEndPoint();
        }
        if(orderIdListFinal == Null || orderIdListFinal.size() < 1){
            orderIdListFinal = new List<Id>();  
        }
       	String query = 'SELECT Id FROM MSD_CORE_HEQ_Order__c WHERE MSD_CORE_Integration_Status__c = \'Completed\' AND MSD_CORE_Order_Status__c NOT IN (\'SHIPPED\', \'CANCEL\')';
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<sObject> scope){
        List<MSD_CORE_HEQ_Order__c> lstOrdersToSync = (List<MSD_CORE_HEQ_Order__c>) scope;
        Map<Id, Object> mapOrderDetails = new Map<Id, Object>();
        for(MSD_CORE_HEQ_Order__c orderObj : lstOrdersToSync){
            MSD_CORE_HEQ_PrintOrderDataHandler.CalloutParameters params = new MSD_CORE_HEQ_PrintOrderDataHandler.CalloutParameters();
            params.accessToken = accessToken;
            params.isRetrieve = true;
            params.orderId = orderObj.Id;
            params.serviceEndpointUrl = serviceEndpointUrl;
            Map<Id, Object> mapSingleOrderDetail = (Map<Id, Object>) MSD_CORE_HEQ_Print_IntegrationHandler.submitOrderCallout(params);
            mapOrderDetails.putAll(mapSingleOrderDetail);
        }
        //MSD_CORE_HEQ_Print_IntegrationHandler.updateOrderWithResponse(mapOrderDetails);
        list<MSD_CORE_HEQ_Order__c> orderList = new list<MSD_CORE_HEQ_Order__c>();
        for(Id orderId : mapOrderDetails.keySet()){
            MSD_CORE_HEQ_Order__c order = new MSD_CORE_HEQ_Order__c (Id = orderId);
            order.MSD_CORE_Order_Failure_Reason__c = '';
            MSD_CORE_HEQ_PrintOrderDataHandler.RetrieveOrderDetails orderResponse = (MSD_CORE_HEQ_PrintOrderDataHandler.RetrieveOrderDetails)mapOrderDetails.get(orderId);
            If(!orderResponse.status.equalsIgnoreCase('Success')){
                order.MSD_CORE_Integration_Status__c = 'Failed';
                order.MSD_CORE_Order_Failure_Reason__c = orderResponse.errorMessage;
            }
            else{
                order.MSD_CORE_Integration_Status__c = 'Completed';
                order.MSD_CORE_Order_Status__c = orderResponse.responseBody.currentOrderStatus;
                order.Order_Placement_ID__c = String.valueOf(orderResponse.responseBody.orderEntryId);
                order.MSD_CORE_Cust_Order_Number__c = orderResponse.responseBody.customerOrderNumber;
                order.MSD_CORE_Order_Number__c = orderResponse.responseBody.orderNumber;
                order.MSD_CORE_Order_Shipped_Date__c = orderResponse.responseBody.shippedDate;
                if(orderResponse.responseBody.shipmentList != NULL && orderResponse.responseBody.shipmentList.size() > 0){
                    order.MSD_CORE_HEQ_Carrier__c = orderResponse.responseBody.shipmentList[0].carrierCode;
                    order.MSD_CORE_HEQ_Tracking_Number__c = orderResponse.responseBody.shipmentList[0].trackNo;
                }                
                order.MSD_CORE_CreatedDate__c = orderResponse.responseBody.createdOn;
                order.MSD_CORE_CreatedBy__c = String.valueOf(orderResponse.responseBody.createdBy);                
                order.MSD_CORE_OrderType__c = orderResponse.responseBody.orderType;
                order.MSD_CORE_OrderedDate__c = orderResponse.responseBody.orderedDate;
                order.MSD_CORE_OrderEntryId__c = String.valueOf(orderResponse.responseBody.orderEntryId);                
                order.MSD_CORE_UpdatedBy__c = String.valueOf(orderResponse.responseBody.updatedBy);
                order.MSD_CORE_UpdatedOn__c = orderResponse.responseBody.updatedOn;
                MSD_CORE_HEQ_Order_Additional_Info__c additionalInfo = MSD_CORE_HEQ_PrintOrderDataHandler.createAdditionalOrderInfo(orderResponse.responseBody.additionalInfo);
                additionalInfo.MSD_Core_HEQ_Order__c = order.Id;       
            }
            orderList.add(order);
            orderIdListFinal.add(orderId);
        }
        if(!orderList.isEmpty()){
            Database.update(orderList, false);
        }
    }
    
    public void finish(Database.BatchableContext BC) {
        // Email content
        MSD_CORE_HEQ_Utility.sendOrderProcessingEmail('Batch job for Status Sync is Complete', orderIdListFinal);
    }
    
    
    public string getAccessToken(){
        Map<String, String> customSettingMap = MSD_CORE_HEQ_Utility.getCustomSettings('Hibbert_Integration');
        String accessToken = MSD_CORE_HEQ_AuthenticationHelper.generateAccessToken(customSettingMap);
        return accessToken;
    }
    
    public string getServiceEndPoint(){
        Map<String, String> customSettingMap = MSD_CORE_HEQ_Utility.getCustomSettings('Hibbert_Integration');
        String serviceEndpointUrl = customSettingMap.get('EndpointURL');
        serviceEndpointUrl += customSettingMap.get('orderInquiryServiceSuffix');
        return serviceEndpointUrl;
    }

}