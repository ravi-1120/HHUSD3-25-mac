/**
* 	Class		:	MSD_CORE_HEQ_Failed_Order_RetryHandler.cls
*	Author		:	Ambadas Joshi (joshi.ambadas@merck.com)
* 	Purpose 	:	Print integration - Sync job for retrying Failed orders. 
This job will be scheduled based on pre-defined (configured) frequency like once daily.
* 	Date Creaed	:	20-Oct-2024
**/
public class MSD_CORE_HEQ_Failed_Order_RetryHandler implements DataBase.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{
    public string accessToken;
    public string serviceEndPointUrl;
    public List<Id> orderIdListFinal;
    public DateTime startDate;
    public DateTime endDate;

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
        /*if(startDate == NULL || enddate == NULL){
           Map<String, Date> mapDateRanges = getDateRange();
           startDate = mapDateRanges.get('start_date');
           endDate = mapDateRanges.get('end_date');
        }*/
        
        DateTime myDate = System.today().addDays(Integer.valueOf(System.label.MSD_CORE_HEQ_FailureRetryDays));
        system.debug('### myDate '+myDate);
        
        String query = 'SELECT Id FROM MSD_CORE_HEQ_Order__c WHERE MSD_CORE_Integration_Status__c IN (\'Failed\', \'Submitted\') and createddate >=:myDate ';
			
        system.debug('### query '+query);

        //String query = 'SELECT Id FROM MSD_CORE_HEQ_Order__c WHERE MSD_CORE_Integration_Status__c IN (\'Failed\', \'Submitted\')';
        /*if(startDate != NULL){
            query += ' AND CreatedDate > ' + startDate.format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'');
        }
         if(endDate != NULL){
            query += ' AND CreatedDate < ' + endDate.format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'');
        }*/

        if(Test.isRunningTest()){
            query += ' LIMIT 1';
        }
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<sObject> scope){
        List<MSD_CORE_HEQ_Order__c> lstOrdersToSync = (List<MSD_CORE_HEQ_Order__c>) scope;
        Map<Id, Object> mapOrderDetails = new Map<Id, Object>();
        for(MSD_CORE_HEQ_Order__c orderObj : lstOrdersToSync){
            MSD_CORE_HEQ_PrintOrderDataHandler.CalloutParameters params = new MSD_CORE_HEQ_PrintOrderDataHandler.CalloutParameters();
            params.accessToken = accessToken;
            params.isRetrieve = false;
            params.orderId = orderObj.Id;            
            params.serviceEndpointUrl = serviceEndpointUrl;
            Map<Id, Object> mapSingleOrderDetail = (Map<Id, Object>) MSD_CORE_HEQ_Print_IntegrationHandler.submitOrderCallout(params);
            mapOrderDetails.putAll(mapSingleOrderDetail);
        }
        system.debug('orderIdListFinal+++++++' +orderIdListFinal);
        //MSD_CORE_HEQ_Print_IntegrationHandler.updateOrderWithResponse(mapOrderDetails);
        list<MSD_CORE_HEQ_Order__c> orderList = new list<MSD_CORE_HEQ_Order__c>();
        for(Id orderId : mapOrderDetails.keySet()){
            MSD_CORE_HEQ_Order__c order = new MSD_CORE_HEQ_Order__c (Id = orderId);
            order.MSD_CORE_Order_Failure_Reason__c = '';
            //MSD_CORE_HEQ_PrintOrderDataHandler.RetrieveOrderDetails orderResponse = (MSD_CORE_HEQ_PrintOrderDataHandler.RetrieveOrderDetails) mapOrderDetails.get(orderId);
            MSD_CORE_HEQ_PrintOrderDataHandler.PrintOrderResponse orderResponse = (MSD_CORE_HEQ_PrintOrderDataHandler.PrintOrderResponse) mapOrderDetails.get(orderId);
            If(orderResponse != Null && orderResponse.status != Null && !orderResponse.status.equalsIgnoreCase('Success')){
                order.MSD_CORE_Integration_Status__c = 'Failed';
                if(orderResponse.errorMessage != Null){
                	order.MSD_CORE_Order_Failure_Reason__c = orderResponse.errorMessage;
                }
                else{
                    order.MSD_CORE_Order_Failure_Reason__c = 'Order could not be placed as order service did not return the expected response';
                }
            }            
            else{
                if(orderResponse.responseBody != NULL && orderResponse.responseBody.size()>0){
                    order.MSD_CORE_Integration_Status__c = 'Completed';
                    order.MSD_CORE_Order_Status__c = orderResponse.responseBody[0].currentOrderStatus;
                    order.Order_Placement_ID__c = String.valueOf(orderResponse.responseBody[0].orderEntryId);
                    order.MSD_CORE_Cust_Order_Number__c = orderResponse.responseBody[0].customerOrderNumber;
                    order.MSD_CORE_Order_Number__c = orderResponse.responseBody[0].orderNumber;
                }
				else{
                    order.MSD_CORE_Integration_Status__c = 'Failed';
                    order.MSD_CORE_Order_Failure_Reason__c = 'Order could not be placed as order service did not return the expected response';
                }                
            }
            orderList.add(order);
            orderIdListFinal.add(orderId);
        }
        if(!orderList.isEmpty()){
            Database.update(orderList, false);
        }
    }
    
    public void finish(Database.BatchableContext bc){
        //Emailing results
        MSD_CORE_HEQ_Utility.sendOrderProcessingEmail('Batch job for Failed Order Reprocessing Complete', orderIdListFinal);
    }
    
    public string getAccessToken(){
        Map<String, String> customSettingMap = MSD_CORE_HEQ_Utility.getCustomSettings('Hibbert_Integration');
        String accessToken = MSD_CORE_HEQ_AuthenticationHelper.generateAccessToken(customSettingMap);
        return accessToken;
    }
    
    public string getServiceEndPoint(){
        Map<String, String> customSettingMap = MSD_CORE_HEQ_Utility.getCustomSettings('Hibbert_Integration');
        String serviceEndpointUrl = customSettingMap.get('EndpointURL');
        serviceEndpointUrl += customSettingMap.get('placeOrderServiceSuffix');
        return serviceEndpointUrl;
    }

    /*public Map<String, Date> getDateRange(){
        Map<String, String> customSettingMap = MSD_CORE_HEQ_Utility.getCustomSettings('Hibbert_Integration');
        String startDate = customSettingMap.get('start_date');
        String endDate = customSettingMap.get('end_date');
        Map<String, Date> dateRangeMap = new Map<String, Date>();

        if(String.isNotBlank(startDate)){
            dateRangeMap.put('start_date', Date.valueOf(startDate));
        }
        
        if(String.isNotBlank(endDate)){
            dateRangeMap.put('end_date', Date.valueOf(endDate));
        }

        return dateRangeMap;
    }*/
}