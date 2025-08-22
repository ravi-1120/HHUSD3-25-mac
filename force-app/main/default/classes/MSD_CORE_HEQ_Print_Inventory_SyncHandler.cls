/**
* 	Class		:	MSD_CORE_HEQ_Print_Inventory_SyncHandler.cls
*	Author		:	Ambadas Joshi (joshi.ambadas@merck.com)
* 	Purpose 	:	Print integration - Sync job for retrieving and updating item inventory. 
*                   This job will be scheduled based on pre-defined (configured) frequency like once daily.
* 	Date Creaed	:	06-Nov-2024
*   Modified On :   19-Aug-2025
* 	Modified By	:	Ravi Modi (ravi.modi1@merck.com)
**/ 
public without sharing class MSD_CORE_HEQ_Print_Inventory_SyncHandler implements DataBase.Batchable<Integer>, Database.Stateful, Database.AllowsCallouts {
    
    public string accessToken;
    public string serviceEndPointUrl;
    public Integer insertedRecordsCount;
    public Integer updatedRecordsCount;
    public Integer failedRecordsCount;
    public List<MSD_CORE_HEQ_PrintOrderDataHandler.Item> allItems = new List<MSD_CORE_HEQ_PrintOrderDataHandler.Item>();
    Public List<MSD_CORE_HEQ_LoggerEvent__e> loggereventlist = new List<MSD_CORE_HEQ_LoggerEvent__e>();
    
    public Iterable<Integer> start(Database.BatchableContext bc){
        if(String.isEmpty(accessToken)){
            accessToken = getAccessToken();
        }
        if(String.isEmpty(serviceEndPointUrl)){
            serviceEndPointUrl = getServiceEndPoint();
        }
        if(insertedRecordsCount == null){
            insertedRecordsCount = 0;
        }
        if(updatedRecordsCount == null){
            updatedRecordsCount = 0;
        }
        if(failedRecordsCount == null){
            failedRecordsCount = 0;
        }
            
        MSD_CORE_HEQ_PrintOrderDataHandler.CalloutParameters params = new MSD_CORE_HEQ_PrintOrderDataHandler.CalloutParameters();
        params.accessToken = accessToken;     
        params.serviceEndpointUrl = serviceEndpointUrl;

        MSD_CORE_HEQ_PrintOrderDataHandler handler = new MSD_CORE_HEQ_PrintOrderDataHandler();
        MSD_CORE_HEQ_PrintOrderDataHandler.InventoryListRequest inventoryRequest = handler.createInventoryListRequest(accessToken, null, null, null);
        MSD_CORE_HEQ_PrintOrderDataHandler.Items firstPageitems = MSD_CORE_HEQ_Print_IntegrationHandler.inventoryListCallout(params, inventoryRequest);
        System.debug('firstPageitems>>>>'+firstPageitems);

        Integer currentPage = firstPageitems.pagination.page;
        Integer pageSize = firstPageitems.pagination.pageSize;
        Integer totalItems = firstPageitems.pagination.totalItems;

        if (firstPageitems != null && firstPageitems.Items != null) {
            allItems.addAll(firstPageitems.Items);
        }

        List<Integer> pages = new List<Integer>();
        if(pageSize > 1){
            for (Integer i = 1; i < pageSize; i++) {
                pages.add(i);
            }
        }

        return pages;
    }
    
    // public void execute(Database.BatchableContext bc, List<MSD_CORE_HEQ_PrintOrderDataHandler.Item> scope) {
    //     List<MSD_CORE_HEQ_Inventory_Item_Mapping__c> itemMappingList = new List<MSD_CORE_HEQ_Inventory_Item_Mapping__c>();
        
    //     system.debug('Size --->>'+scope.size());
        
    //     for(MSD_CORE_HEQ_PrintOrderDataHandler.Item item : scope){                
    //         MSD_CORE_HEQ_Inventory_Item_Mapping__c mapping = new MSD_CORE_HEQ_Inventory_Item_Mapping__c();
    //         mapping.MSD_CORE_Item_Code__c = (string)item.itemCode;
    //         mapping.MSD_CORE_Item_ID__c = String.valueOf(item.itemId);
    //         mapping.MSD_CORE_Item_Alias__c = String.valueOf(item.itemAlias);            
    //         mapping.MSD_CORE_Description__c = String.valueOf(item.description);	
    //         mapping.MSD_CORE_Long_Description__c = String.valueOf(item.longDescription);
    //         mapping.MSD_CORE_NetAvailableBalance__c = Integer.valueOf(item.netAvailableBalance);	
    //         mapping.MSD_CORE_MaximumQuantity__c = Integer.valueOf(item.maximumQuantity);
    //         mapping.MSD_CORE_ActivationDate__c = String.valueOf(item.activationDate);	
    //         mapping.MSD_CORE_ItemStatus__c = boolean.valueOf(item.itemStatus);
    //         mapping.MSD_CORE_ddrFlag__c = boolean.valueOf(item.ddrFlag);
    //         mapping.MSD_CORE_ddrZeroFlag__c = boolean.valueOf(item.ddrZeroFlag);
    //         mapping.MSD_CORE_NetAvailableBalanceHICC__c = Integer.valueOf(item.netAvailableBalanceHICC);	
    //         mapping.MSD_CORE_NetAvailableBalanceHIRV__c = Integer.valueOf(item.netAvailableBalanceHIRV);	
    //         mapping.MSD_CORE_NetAvailableBalanceHIDL__c = Integer.valueOf(item.netAvailableBalanceHIDL);	
    //         mapping.MSD_CORE_NetAvailableBalanceHIDN__c = Integer.valueOf(item.netAvailableBalanceHIDN);	
    //         mapping.MSD_CORE_ExpirationDate__c = String.valueOf(item.expirationDate);
    //         mapping.MSD_CORE_Attribute01__c = String.valueOf(item.attribute01);
    //         mapping.MSD_CORE_Unique_Id__c = mapping.MSD_CORE_Item_Code__c + '#' + mapping.MSD_CORE_Item_ID__c;	

    //         MSD_CORE_HEQ_PrintOrderDataHandler.AttributeMapping attributeMapping = new MSD_CORE_HEQ_PrintOrderDataHandler.AttributeMapping();
    //         attributeMapping.attribute01 = item.attribute01;
            
    //         itemMappingList.add(mapping);
    //     }
        
    //     List<Database.upsertResult> results = database.upsert(itemMappingList, MSD_CORE_HEQ_Inventory_Item_Mapping__c.Fields.MSD_CORE_Unique_Id__c, false);
    //     for(Integer index = 0; index < results.size(); index++) {
    //         if(results[index].isSuccess()) {
    //             if(results[index].isCreated()) {
    //                 insertedRecordsCount++;
    //             } else {
    //                 updatedRecordsCount++;
    //             }
    //         }
    //         else{
    //             failedRecordsCount++;
    //         }
    //     }
    // }

    public void execute(Database.BatchableContext bc, List<Integer> scope) {
        
        Integer readTimeoutValue = Integer.valueOf(System.Label.MSD_CORE_HEQ_Hibbert_API_Call_Time);

        MSD_CORE_HEQ_PrintOrderDataHandler handler = new MSD_CORE_HEQ_PrintOrderDataHandler();

        try{
            for (Integer pageNumber : scope) {
    
                MSD_CORE_HEQ_PrintOrderDataHandler.InventoryListRequest nextRequest = handler.createInventoryListRequest(accessToken, null, null, String.valueOf(pageNumber));
                
                String reqBody = JSON.serialize(nextRequest);
    
                HttpRequest req = prepareRequest(serviceEndPointUrl, reqBody, accessToken, readTimeoutValue);
                Http http = new Http();
                HttpResponse resp = http.send(req);
    
                if (resp != null && resp.getStatusCode() == 200) {
                    MSD_CORE_HEQ_PrintOrderDataHandler.Items pageItems = (MSD_CORE_HEQ_PrintOrderDataHandler.Items) JSON.deserialize(resp.getBody(), MSD_CORE_HEQ_PrintOrderDataHandler.Items.class);
                    System.debug('pageItems>>>'+pageItems);
                    if (pageItems != null && pageItems.Items != null) {
                        allItems.addAll(pageItems.Items);
                    }
                } else if(resp.getStatusCode() == 401) {

                    accessToken = getAccessToken();

                    MSD_CORE_HEQ_PrintOrderDataHandler.InventoryListRequest nextRequest1 = handler.createInventoryListRequest(accessToken, null, null, String.valueOf(pageNumber));
                
                    String reqBody1 = JSON.serialize(nextRequest1);
        
                    HttpRequest req1 = prepareRequest(serviceEndPointUrl, reqBody1, accessToken, readTimeoutValue);
                    Http http1 = new Http();
                    HttpResponse resp1 = http1.send(req1);
        
                    if (resp1 != null && resp1.getStatusCode() == 200) {
                        MSD_CORE_HEQ_PrintOrderDataHandler.Items pageItems1 = (MSD_CORE_HEQ_PrintOrderDataHandler.Items) JSON.deserialize(resp1.getBody(), MSD_CORE_HEQ_PrintOrderDataHandler.Items.class);
                        System.debug('pageItems1>>>>>'+pageItems1);
                        if (pageItems1 != null && pageItems1.Items != null) {
                            allItems.addAll(pageItems1.Items);
                        }
                    }
                    

                    MSD_CORE_HEQ_LoggerEvent__e loggerevnt = new MSD_CORE_HEQ_LoggerEvent__e();
                    loggerevnt.MSD_CORE_Functionality__c = 'Print';
                    loggerevnt.MSD_CORE_Log_Type_c__c = 'Error';
                    loggerevnt.MSD_CORE_Status__c = 'Failed';
                    loggerevnt.MSD_CORE_Payload__c = 'Error in Inventory SyncHandler 401 Error::>'+ resp.getBody() +'--' +resp.getStatusCode();
                    loggerevnt.MSD_CORE_Integration_System__c = 'MSD_CORE_HEQ_Print_Inventory_SyncHandler.Execute';
                    loggereventlist.add(loggerevnt);
                } else {
    
                    failedRecordsCount++;
                    
                    MSD_CORE_HEQ_LoggerEvent__e loggerevnt1 = new MSD_CORE_HEQ_LoggerEvent__e();
                    loggerevnt1.MSD_CORE_Functionality__c = 'Print';
                    loggerevnt1.MSD_CORE_Log_Type_c__c = 'Error';
                    loggerevnt1.MSD_CORE_Status__c = 'Failed';
                    loggerevnt1.MSD_CORE_Payload__c = 'Error in Inventory SyncHandler::>'+ resp.getBody();
                    loggerevnt1.MSD_CORE_Integration_System__c = 'MSD_CORE_HEQ_Print_Inventory_SyncHandler.Execute';
                    loggereventlist.add(loggerevnt1);
                }
                System.debug('allItems>>>'+allItems);
            }
        } catch(Exception e){
            MSD_CORE_HEQ_LoggerEvent__e loggerevnt2 = new MSD_CORE_HEQ_LoggerEvent__e();
            loggerevnt2.MSD_CORE_Functionality__c = 'Print';
            loggerevnt2.MSD_CORE_Log_Type_c__c = 'Error';
            loggerevnt2.MSD_CORE_Status__c = 'Failed';
            loggerevnt2.MSD_CORE_Payload__c = 'Error in Inventory SyncHandler catch::>'+ e.getMessage() + '-----' +e.getLineNumber();
            loggerevnt2.MSD_CORE_Integration_System__c = 'MSD_CORE_HEQ_Print_Inventory_SyncHandler.Execute';
            loggereventlist.add(loggerevnt2);
        }

    }
    
    public void finish(Database.BatchableContext bc){

        List<MSD_CORE_HEQ_Inventory_Item_Mapping__c> itemMappingList = new List<MSD_CORE_HEQ_Inventory_Item_Mapping__c>();

        for (MSD_CORE_HEQ_PrintOrderDataHandler.Item item : allItems) {
            MSD_CORE_HEQ_Inventory_Item_Mapping__c mapping = new MSD_CORE_HEQ_Inventory_Item_Mapping__c();
            mapping.MSD_CORE_Item_Code__c = item.itemCode;
            mapping.MSD_CORE_Item_ID__c = String.valueOf(item.itemId);
            mapping.MSD_CORE_Item_Alias__c = String.valueOf(item.itemAlias);            
            mapping.MSD_CORE_Description__c = String.valueOf(item.description);	
            mapping.MSD_CORE_Long_Description__c = String.valueOf(item.longDescription);
            mapping.MSD_CORE_NetAvailableBalance__c = Integer.valueOf(item.netAvailableBalance);	
            mapping.MSD_CORE_MaximumQuantity__c = Integer.valueOf(item.maximumQuantity);
            mapping.MSD_CORE_ActivationDate__c = item.activationDate;	
            mapping.MSD_CORE_ItemStatus__c = item.itemStatus;
            mapping.MSD_CORE_ddrFlag__c = item.ddrFlag;
            mapping.MSD_CORE_ddrZeroFlag__c = item.ddrZeroFlag;
            mapping.MSD_CORE_NetAvailableBalanceHICC__c = Integer.valueOf(item.netAvailableBalanceHICC);	
            mapping.MSD_CORE_NetAvailableBalanceHIRV__c = Integer.valueOf(item.netAvailableBalanceHIRV);	
            mapping.MSD_CORE_NetAvailableBalanceHIDL__c = Integer.valueOf(item.netAvailableBalanceHIDL);	
            mapping.MSD_CORE_NetAvailableBalanceHIDN__c = Integer.valueOf(item.netAvailableBalanceHIDN);	
            mapping.MSD_CORE_ExpirationDate__c = item.expirationDate;
            mapping.MSD_CORE_Attribute01__c = item.attribute01;
            mapping.MSD_CORE_Unique_Id__c = mapping.MSD_CORE_Item_Code__c + '#' + mapping.MSD_CORE_Item_ID__c;	
            itemMappingList.add(mapping);
        }

        if (!itemMappingList.isEmpty()) {
            List<Database.UpsertResult> results = Database.upsert(
                itemMappingList, 
                MSD_CORE_HEQ_Inventory_Item_Mapping__c.Fields.MSD_CORE_Unique_Id__c, 
                false
            );

            for (Database.UpsertResult r : results) {
                if (r.isSuccess()) {
                    if (r.isCreated()) {
                        insertedRecordsCount++;
                    } else {
                        updatedRecordsCount++;
                    }
                } else {
                    failedRecordsCount++;

                    // MSD_CORE_HEQ_LoggerEvent__e loggerevnt = new MSD_CORE_HEQ_LoggerEvent__e();
                    // loggerevnt.MSD_CORE_Functionality__c = 'Print';
                    // loggerevnt.MSD_CORE_Log_Type_c__c = 'Error';
                    // loggerevnt.MSD_CORE_Status__c = 'Failed';
                    // loggerevnt.MSD_CORE_Payload__c = 'Error in Inventory SyncHandler Finish method::>';
                    // loggerevnt.MSD_CORE_Integration_System__c = 'MSD_CORE_HEQ_Print_Inventory_SyncHandler.Finish ::';
                    // loggereventlist.add(loggerevnt);

                    for (Database.Error err : r.getErrors()) {
                        String errorMessage = 'Status Code: ' + err.getStatusCode() +
                                            ', Message: ' + err.getMessage() +
                                            (err.getFields() != null && err.getFields().size() > 0 ? 
                                                ', Fields: ' + String.join(err.getFields(), ', ') : '');

                        MSD_CORE_HEQ_LoggerEvent__e loggerevnt = new MSD_CORE_HEQ_LoggerEvent__e();
                        loggerevnt.MSD_CORE_Functionality__c = 'Print';
                        loggerevnt.MSD_CORE_Log_Type_c__c = 'Error';
                        loggerevnt.MSD_CORE_Status__c = 'Failed';
                        loggerevnt.MSD_CORE_Payload__c = 'Error in Inventory SyncHandler Finish method:::> ' + errorMessage;
                        loggerevnt.MSD_CORE_Integration_System__c = 'MSD_CORE_HEQ_Print_Inventory_SyncHandler.Finish';
                        loggereventlist.add(loggerevnt);
                    }
                }
            }
        }
        
        List<Database.SaveResult> result = EventBus.publish(loggereventlist);

        /*Send details in email*/
        String emailSubject = 'Print Inventory Sync batch job completed';
        String body = 'The Print Inventory Sync batch job has completed processing. Details below:<br><br>';      
        body += '<table style="border: 1px solid black; border-collapse: collapse; width: 50%; text-align: left;">' ;
        body += '<tr style="background-color: #ffffff;">';
        body += '<th style="border: 1px solid black; padding: 5px;">Created</th>';
        body += '<th style="border: 1px solid black; padding: 5px;">Updated</th>';
        body += '<th style="border: 1px solid black; padding: 5px;">Failed</th>';
        body += '</tr>';
        body += '<tr>';
        body += '<td style="border: 1px solid black; padding: 5px;">' + insertedRecordsCount + '</td>';  
        body += '<td style="border: 1px solid black; padding: 5px;">' + updatedRecordsCount + '</td>';  
        body += '<td style="border: 1px solid black; padding: 5px;">' + failedRecordsCount + '</td>';        
        body += '</tr>';
        body += '</table>';

        MSD_CORE_HEQ_Utility.sendEmail(body, emailSubject, new String[] { 'ravi.modi1@merck.com' });
    }
    
    public string getAccessToken(){
        Map<String, String> customSettingMap = MSD_CORE_HEQ_Utility.getCustomSettings('Hibbert_Integration');
        String accessToken = MSD_CORE_HEQ_AuthenticationHelper.generateAccessToken(customSettingMap);
        return accessToken;
    }
    
    public string getServiceEndPoint(){
        Map<String, String> customSettingMap = MSD_CORE_HEQ_Utility.getCustomSettings('Hibbert_Integration');
        String serviceEndpointUrl = customSettingMap.get('inventoryServiceEndpoint');
        serviceEndpointUrl += customSettingMap.get('inventoryServiceSuffix');
        return serviceEndpointUrl;
    }

    private static HttpRequest prepareRequest(String endpoint, String body, String token, Integer timeout) {
        HttpRequest req = new HttpRequest();
        req.setTimeout(timeout);
        req.setEndpoint(endpoint);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('jwtToken', token);
        req.setHeader('Accept', 'application/json');
        req.setBody(body);
        return req;
    }
    
}