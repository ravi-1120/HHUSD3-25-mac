/*
* Class		    : 	MSD_CORE_HEQ_Print_IntegrationHandler
* Author		:	Ambadas Joshi (joshi.ambadas@merck.com)
* Purpose		: 	This class handles the API integration with Hibbert (print vendor)
* Date Created	:	03-Oct-2024
*/
public without Sharing class MSD_CORE_HEQ_Print_IntegrationHandler 
{ 
    @AuraEnabled  @future(callout=true)
    public static void submitOrder(List<Id> lstOrderId){
        try {
            Map<String, String> customSettingMap = MSD_CORE_HEQ_Utility.getCustomSettings('Hibbert_Integration');
            String accessToken = MSD_CORE_HEQ_AuthenticationHelper.generateAccessToken(customSettingMap);
            String serviceEndpointUrl = customSettingMap.get('EndpointURL');
            String placeOrderServiceSuffix = customSettingMap.get('placeOrderServiceSuffix');
            Map<Id, object> mapOrderDetails = new Map<Id, object>();
            for(Id orderId : lstOrderId){
                MSD_CORE_HEQ_PrintOrderDataHandler.CalloutParameters params = new MSD_CORE_HEQ_PrintOrderDataHandler.CalloutParameters();        
                params.accessToken = accessToken;   
                params.isRetrieve = false;
                params.orderId = orderId;
                params.serviceEndpointUrl = serviceEndpointUrl + placeOrderServiceSuffix;
                Map<Id, object> mapSingleOrderDetail = ( Map<Id, object>)submitOrderCallout(params);
                mapOrderDetails.putAll(mapSingleOrderDetail);
            }
            updateOrderWithResponse(mapOrderDetails);
        } catch(Exception e) {
            
            MSD_CORE_HEQ_LoggerEvent__e loggerevnt = new MSD_CORE_HEQ_LoggerEvent__e();
            loggerevnt.MSD_CORE_Functionality__c = 'Print';
            loggerevnt.MSD_CORE_Log_Type_c__c = 'Error';
            loggerevnt.MSD_CORE_Status__c = 'Failed';
            loggerevnt.MSD_CORE_Payload__c = 'Error in submitOrder::>'+ e.getMessage() + '---' + e.getLineNumber();
            loggerevnt.MSD_CORE_Integration_System__c = 'MSD_CORE_HEQ_Print_IntegrationHandler.submitOrder';

            Database.SaveResult result = EventBus.publish(loggerevnt);
            System.debug('Error in SubmitOrder>>>'+e.getMessage()+'--'+e.getLineNumber());
        }
    }
    
    public static Map<Id, object> submitOrderCallout(MSD_CORE_HEQ_PrintOrderDataHandler.CalloutParameters params){

        String requestBody = createRequest(params.orderId, params.accessToken);
        HttpRequest req = new HttpRequest();
        Integer readTimeoutValue = Integer.valueOf(System.Label.MSD_CORE_HEQ_Hibbert_API_Call_Time);
        req.setTimeout(readTimeoutValue);
        req.setEndpoint(params.serviceEndpointUrl);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Accept', 'application/json');
        if(String.isNotBlank(params.accessToken)){
            req.setHeader('jwtToken', params.accessToken);
        }
        system.debug('requestBody>>>>' + requestBody);
        req.setBody(requestBody);
            
        MSD_CORE_HEQ_LoggerEvent__e loggerevnt = new MSD_CORE_HEQ_LoggerEvent__e();
        loggerevnt.MSD_CORE_Functionality__c = 'Print';
        loggerevnt.MSD_CORE_Log_Type_c__c = 'Request';
        loggerevnt.MSD_CORE_Status__c = 'In Progress';
        loggerevnt.MSD_CORE_Payload__c = 'Request Body: ' + requestBody;
        loggerevnt.MSD_CORE_Integration_System__c = 'MSD_CORE_HEQ_Print_IntegrationHandler.submitOrderCallout';

        List<MSD_CORE_HEQ_LoggerEvent__e> loggerevntList = new List<MSD_CORE_HEQ_LoggerEvent__e>();
        loggerevntList.add(loggerevnt);

        
        Http http = new Http();            
        HttpResponse response;
        Map<Id, object> mapPrintReponse = new Map<Id, object>();
        MSD_CORE_HEQ_PrintOrderDataHandler.RetrieveOrderDetails retrieveOrderDetails = new MSD_CORE_HEQ_PrintOrderDataHandler.RetrieveOrderDetails();            
        MSD_CORE_HEQ_PrintOrderDataHandler.PrintOrderResponse printOrderResp = new MSD_CORE_HEQ_PrintOrderDataHandler.PrintOrderResponse();
        try {
            response = http.send(req);
            system.debug('RAW RESPONSE' + response.getBody());
            system.debug('RAW RESPONSE' + response);
            if(response != null){
                system.debug('response.getStatusCode()...' +response.getStatusCode());
                if (response.getStatusCode() != 200){
                    String errorMessage = 'The status code returned was not expected: ' + response.getStatusCode() + ' - ' + response.getStatus() + ' - ' + response.getBody();
                    if(params.isRetrieve){
                        retrieveOrderDetails.status = 'Failed';
                        retrieveOrderDetails.errorMessage = errorMessage;
                        mapPrintReponse.put(params.orderId, retrieveOrderDetails);
                    }
                    else{
                        printOrderResp.status = 'Failed';
                        printOrderResp.errorMessage = errorMessage;
                        mapPrintReponse.put(params.orderId, printOrderResp);
                    }
                    
                }
                else {
                    if(params.isRetrieve){
                        retrieveOrderDetails = (MSD_CORE_HEQ_PrintOrderDataHandler.RetrieveOrderDetails)JSON.deserialize(response.getBody(), MSD_CORE_HEQ_PrintOrderDataHandler.RetrieveOrderDetails.class);
                        mapPrintReponse.put(params.orderId, retrieveOrderDetails);
                    }
                    else{
                        map<string, object> rawResponseMap = (map<string, object>)JSON.deserializeUntyped(response.getBody());
                        if(rawResponseMap != NULL && !rawResponseMap.isEmpty()){
                            printOrderResp = (MSD_CORE_HEQ_PrintOrderDataHandler.PrintOrderResponse)JSON.deserialize(JSON.serialize(rawResponseMap), MSD_CORE_HEQ_PrintOrderDataHandler.PrintOrderResponse.class);
                            System.debug('printOrderResp>>>'+printOrderResp);
                        }
                       
                        mapPrintReponse.put(params.orderId, printOrderResp);
                    }
                }
                MSD_CORE_HEQ_LoggerEvent__e loggerevntresponse = new MSD_CORE_HEQ_LoggerEvent__e();
                loggerevntresponse.MSD_CORE_Functionality__c = 'Print';
                loggerevntresponse.MSD_CORE_Log_Type_c__c = 'Response';
                loggerevntresponse.MSD_CORE_Status__c = 'Success';
                loggerevntresponse.MSD_CORE_Payload__c = 'Response Body: ' + response.getBody();
                loggerevntresponse.MSD_CORE_Integration_System__c = 'MSD_CORE_HEQ_Print_IntegrationHandler.submitOrderCallout';
                loggerevntList.add(loggerevntresponse);
            }
        }
        catch (Exception e) {
            string exceptionMsg = 'FAILURE REASON: ' + e.getMessage() + ' STACKTRACE: ' + e.getStackTraceString();
            if(params.isRetrieve){
                retrieveOrderDetails.status = 'Failed';
                retrieveOrderDetails.errorMessage = exceptionMsg;
                mapPrintReponse.put(params.orderId, retrieveOrderDetails);
            }
            else{
                printOrderResp.status = 'Failed';
                printOrderResp.errorMessage = exceptionMsg;
                mapPrintReponse.put(params.orderId, printOrderResp);
            }
            
            MSD_CORE_HEQ_LoggerEvent__e errorloggerevnt = new MSD_CORE_HEQ_LoggerEvent__e();
            errorloggerevnt.MSD_CORE_Functionality__c = 'Print';
            errorloggerevnt.MSD_CORE_Log_Type_c__c = 'Error';
            errorloggerevnt.MSD_CORE_Status__c = 'Failed';
            errorloggerevnt.MSD_CORE_Payload__c = 'Error in submitOrderCallout::>'+ e.getMessage() + '---' + e.getLineNumber();
            errorloggerevnt.MSD_CORE_Integration_System__c = 'MSD_CORE_HEQ_Print_IntegrationHandler.submitOrderCallout';
            loggerevntList.add(errorloggerevnt);
        }
        List<Database.SaveResult> result = EventBus.publish(loggerevntList);
        system.debug('mapPrintReponse...'+mapPrintReponse);
        return mapPrintReponse;
    }

    public static MSD_CORE_HEQ_PrintOrderDataHandler.Items inventoryListCallout(MSD_CORE_HEQ_PrintOrderDataHandler.CalloutParameters params, MSD_CORE_HEQ_PrintOrderDataHandler.InventoryListRequest inventoryRequest){
     
        String requestBody = JSON.serialize(inventoryRequest);
        system.debug('requestBody-------->>>'+ requestBody);
        system.debug('params endpoint-------->>>'+params.serviceEndpointUrl );
        system.debug('params accessToken-------->>>'+params.accessToken );
        HttpRequest req = new HttpRequest();
        Integer readTimeoutValue = Integer.valueOf(System.Label.MSD_CORE_HEQ_Hibbert_API_Call_Time);
        req.setTimeout(readTimeoutValue);
        req.setEndpoint(params.serviceEndpointUrl);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('jwtToken', params.accessToken);
        req.setHeader('Accept', 'application/json');
        req.setBody(requestBody);
        Http http = new Http();            
        HttpResponse response;
        MSD_CORE_HEQ_PrintOrderDataHandler.Items inventoryListResponse = new MSD_CORE_HEQ_PrintOrderDataHandler.Items();           
        try {
            system.debug('req-------->>>'+ req);
            response = http.send(req);
            system.debug('RAW RESPONSE' + response.getBody());
            system.debug('RAW RESPONSE' + response);
            if(response != null)
            {
                if (response.getStatusCode() != 200){
                    String errorMessage = 'The status code returned was not expected: ' + response.getStatusCode() + ' - ' + response.getStatus() + ' - ' + response.getBody();
                    throw new GenericException(errorMessage);
                }
                else{
                    inventoryListResponse = (MSD_CORE_HEQ_PrintOrderDataHandler.Items)JSON.deserialize(response.getBody(), MSD_CORE_HEQ_PrintOrderDataHandler.Items.class);
                }
            }
        }
        catch (Exception e) {
            // printOrderResp.status = 'Failed';
            // printOrderResp.errorMessage = 'FAILURE REASON: ' + e.getMessage() + ' STACKTRACE: ' + e.getStackTraceString();
            // //updateOrderWithResponse(printOrderResp, orderId);
            // mapPrintReponse.put(params.orderId, printOrderResp);
            
            MSD_CORE_HEQ_LoggerEvent__e loggerevnt = new MSD_CORE_HEQ_LoggerEvent__e();
            loggerevnt.MSD_CORE_Functionality__c = 'Print';
            loggerevnt.MSD_CORE_Log_Type_c__c = 'Error';
            loggerevnt.MSD_CORE_Status__c = 'Failed';
            loggerevnt.MSD_CORE_Payload__c = 'Error in inventoryListCallout::>'+ e.getMessage() + '---' + e.getLineNumber();
            loggerevnt.MSD_CORE_Integration_System__c = 'MSD_CORE_HEQ_Print_IntegrationHandler.inventoryListCallout';

            Database.SaveResult result = EventBus.publish(loggerevnt);
            throw e;
        }
        return inventoryListResponse;
    }
    
    public static string createRequest(Id orderId, string accessToken){
        MSD_CORE_HEQ_PrintOrderDataHandler printHandler = new MSD_CORE_HEQ_PrintOrderDataHandler();
        MSD_CORE_HEQ_Order__c order;
        string request = '';
        if(accessToken != null){
            order = [SELECT Id, Name, MSD_CORE_Customer__c, MSD_CORE_Cust_Order_Number__c, MSD_CORE_Order_Status__c, MSD_CORE_Requestor__c, MSD_CORE_Account__r.MSD_CORE_HEQ_Email__c, MSD_CORE_Account__r.FirstName, MSD_CORE_Account__r.LastName,
                     (SELECT Id, Name, MSD_CORE_HEQ_ItemCode__c, MSD_CORE_Item_ID__c, MSD_CORE_Item_Quantity__c, 
                      MSD_CORE_Print_File_Name__c, MSD_CORE_Resource_Id__c, MSD_CORE_Customization_Id__c, MSD_CORE_Print_Ready_File__c  From HEQ_Order_Items__r), MSD_CORE_Customer__r.Email,
                     MSD_CORE_Customer__r.FirstName, MSD_CORE_Customer__r.LastName, MSD_CORE_Customer__r.Phone, MSD_CORE_Customer__r.MobilePhone,MSD_CORE_Requestor__r.Email,
                     MSD_CORE_Requestor__r.FirstName, MSD_CORE_Requestor__r.LastName, MSD_CORE_Requestor__r.Phone, MSD_CORE_Requestor__r.MobilePhone,
                     MSD_CORE_HEQ_Address__r.Id, MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_1__c, MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_2__c, MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_3__c,
                     MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Zip_Code__c, MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_State__c, MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Street__c, 
                     MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_City__c, MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Country__c 
                     FROM MSD_CORE_HEQ_Order__c WHERE Id =: orderId AND MSD_CORE_Order_Status__c != 'T&C acceptance pending'];
            // MSD_CORE_HEQ_PrintOrderDataHandler.PrintOrderRequestForS3 printRequest = printHandler.createPlaceOrderRequest(order, accessToken);
            MSD_CORE_HEQ_PrintOrderDataHandler.PrintOrderRequest printRequest = printHandler.createPlaceOrderRequest(order);
            System.debug('Before ->' + Limits.getHeapSize());
            request = JSON.serialize(printRequest);
            System.debug('After ->' + Limits.getHeapSize());
        }
        else{
            order = [SELECT Id, MSD_CORE_Cust_Order_Number__c FROM MSD_CORE_HEQ_Order__c WHERE Id =: orderId];
            MSD_CORE_HEQ_PrintOrderDataHandler.RetrieveOrderRequest retrieveRequest = printHandler.createRetrieveOrderRequest(order);
            request = JSON.serialize(retrieveRequest);
        }
        
        return request;
    }
    
    public static void updateOrderWithResponse (map<Id, object> orderResponseMap){
        list<MSD_CORE_HEQ_Order__c> orderList = new list<MSD_CORE_HEQ_Order__c>();
        for(Id orderId : orderResponseMap.keySet()){
            MSD_CORE_HEQ_Order__c order = new MSD_CORE_HEQ_Order__c (Id = orderId);
            order.MSD_CORE_Order_Failure_Reason__c = '';
            system.debug('orderResponseMap map...'+orderResponseMap);
            MSD_CORE_HEQ_PrintOrderDataHandler.PrintOrderResponse orderResponse = (MSD_CORE_HEQ_PrintOrderDataHandler.PrintOrderResponse)orderResponseMap.get(orderId);
            system.debug('orderResponse--->>'+orderResponse);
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
                if(orderResponse.responseBody != NULL && orderResponse.responseBody.size() > 0){
                    system.debug('order--->>'+order);
                    order.MSD_CORE_Integration_Status__c = 'Completed';
                    order.MSD_CORE_Order_Status__c = orderResponse.responseBody[0].currentOrderStatus;
                    order.Order_Placement_ID__c = String.valueOf(orderResponse.responseBody[0].orderEntryId);
                    order.MSD_CORE_Cust_Order_Number__c = orderResponse.responseBody[0].customerOrderNumber;
                    order.MSD_CORE_Order_Number__c = orderResponse.responseBody[0].orderNumber;
                    order.MSD_CORE_Order_Shipped_Date__c = orderResponse.responseBody[0].shippedDate;
                    if(orderResponse.responseBody[0].shipmentList!= NULL && orderResponse.responseBody[0].shipmentList.size() > 0){
                        order.MSD_CORE_HEQ_Carrier__c = orderResponse.responseBody[0].shipmentList[0].carrierCode;
                        order.MSD_CORE_HEQ_Tracking_Number__c = orderResponse.responseBody[0].shipmentList[0].trackNo;
                    }
                    order.MSD_CORE_CreatedDate__c = orderResponse.responseBody[0].createdOn;
                    order.MSD_CORE_CreatedBy__c = String.valueOf(orderResponse.responseBody[0].createdBy);
                    //order.MSD_CORE_Customer__c = orderResponse.responseBody[0].orderNumber;
                    order.MSD_CORE_OrderType__c = orderResponse.responseBody[0].orderType;
                    order.MSD_CORE_OrderedDate__c = orderResponse.responseBody[0].orderedDate;
                    order.MSD_CORE_OrderEntryId__c = String.valueOf(orderResponse.responseBody[0].orderEntryId);
                    //order.MSD_CORE_Requestor__c = orderResponse.responseBody[0].orderNumber;                
                    order.MSD_CORE_UpdatedBy__c = String.valueOf(orderResponse.responseBody[0].updatedBy);
                    order.MSD_CORE_UpdatedOn__c = orderResponse.responseBody[0].updatedOn;
                    MSD_CORE_HEQ_Order_Additional_Info__c additionalInfo = MSD_CORE_HEQ_PrintOrderDataHandler.createAdditionalOrderInfo(orderResponse.responseBody[0].additionalInfo);
                    additionalInfo.MSD_Core_HEQ_Order__c = order.Id;    
                }
                else{
                    order.MSD_CORE_Integration_Status__c = 'Failed';
                    order.MSD_CORE_Order_Failure_Reason__c = 'Order could not be placed as order service did not return the expected response';
                }
                       
            }
            orderList.add(order);
        }
        if(!orderList.isEmpty()){
            Database.update(orderList, false);
        }
        
    }    
    
}