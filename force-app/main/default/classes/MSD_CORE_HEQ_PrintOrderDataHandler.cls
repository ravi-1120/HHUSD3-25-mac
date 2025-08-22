/**
* 	Class		:	MSD_CORE_HEQ_PrintOrderDataHandler.cls
*	Author		:	Ambadas Joshi (joshi.ambadas@merck.com)
* 	Purpose 	:	Request and response handler for the Print order integration
* 	Date Creaed	:	05-Oct-2024
* 
**/ 

public Without Sharing class MSD_CORE_HEQ_PrintOrderDataHandler {
    public class PrintOrderRequest{
        public String customerOrderNumber;
        public String attribute1;
        public PrintOrderItemRequest[] allItems;
        public String serviceType;
        public String customerNumber;
        public String wmsWarehouseId;
        public String billToAddress1;
        public String billToCity;
        public String billToCountry;
        public String billToEmailAddress;
        public String billToFirstName;
        public String billToLastName;
        public String billToZipCode;
        public String billToState;  
        public PrintOrderItemRequest[] orderItems;        
        public String shipToAddress1;
        public String shipToCity;
        public String shipToCountry;
        public String shipToEmailAddress;
        public String shipToFirstName;
        public String shipToHomePhone;
        public String shipToLastName;
        public String shipToPhone;
        public String shipToZipCode;
        public String shipToState;
    }

    public class PrintOrderRequestForS3{
        public String customerOrderNumber;
        public String accessToken;
        public String attribute1;
        public PrintOrderItemRequest[] allItems;
        public String serviceType;
        public String customerNumber;
        public String wmsWarehouseId;
        public String billToAddress1;
        public String billToCity;
        public String billToCountry;
        public String billToEmailAddress;
        public String billToFirstName;
        public String billToLastName;
        public String billToZipCode;
        public String billToState;  
        public PrintOrderItemRequest[] orderItems;        
        public String shipToAddress1;
        public String shipToCity;
        public String shipToCountry;
        public String shipToEmailAddress;
        public String shipToFirstName;
        public String shipToHomePhone;
        public String shipToLastName;
        public String shipToPhone;
        public String shipToZipCode;
        public String shipToState;
    }
    
    public class PrintOrderItemRequest {
        public Integer itemQty;	
        public String itemId;
        public String itemCode;
        public String printFileName;	
        // public String printFileContent;	
        public String printFileUrl;	
        public String sequenceID;
    }

    public class PrintOrderResponse{
        public String status;	//success
        public List<RetrieveOrderDetailsResponse> responseBody;
        public String errorMessage;
    }
    
    public class RetrieveOrderDetails{
        public String status;	//success
        public RetrieveOrderDetailsResponse responseBody;
        public String errorMessage;
    }
    
    Public class RetrieveOrderRequest{
        public String customerOrderNumber;
    }
    
    public class RetrieveOrderDetailsResponse {
        public Integer orderEntryId;
        public String customerOrderNumber;
        public String orderNumber;
        public String currentOrderStatus;
        public String orderType;
        public String orderedDate;
        public String createdOn;
        public Integer createdBy;
        public Integer updatedBy;
        public String updatedOn;
        public OrderAdditionalInfo additionalInfo;
        public allItems[] allItems;
        public String wmsWarehouseId;
        public String serviceType;
        public String billToFirstName;
        public String billToLastName;
        public String billToAddress1;
        public String billToAddress2;
        public String billToCity;
        public String billToState;
        public String billToCountry;
        public String billToZipCode;
        public String billToCompanyName;
        public String billToEmailAddress;
        public String shipToFirstName;
        public String shipToLastName;
        public String shipToAddress1;
        public String shipToAddress2;
        public String shipToCity;
        public String shipToState;
        public String shipToCountry;
        public String shipToZipCode;
        public String shipToCompanyName;
        public String shipToEmailAddress;
        public String shipToPhone;
        public String shippedDate;
        public String carrierCode;
        public String trackNo;
        public shipmentList[] shipmentList;
    }
    
    public class OrderAdditionalInfo {
        public Integer orderAddlInfoId;
        public Integer createdBy;
        public String createdOn;
        public String updatedBy;
        public String updatedOn;
        public String shippingAmount;
        public String discountAmount;
        public String participantId;
        public String paymentDetail;
        public String coupon;
        public String couponCode;
        public String salesPrice;
        public String salesTax;
        public String salesTotal;
        public String shipping;
        public String subTotal;
        public String total;
        public String orderPlacedDate;
        public String orderReleasedDate;
    }
    
    public class AllItems {
        public Integer orderEntryLineId;
        public Integer itemId;
        public String itemNumber;
        public Integer itemQty;	
        public String lineNumber;
        public Integer warehouseId;
        public Integer warehouseNumber;
        public String warehouseName;
        public String wmsWarehouseId;
    }
    
    public class ShipmentList {
        public String cartonId;
        public String trackNo;
        public String carrierCode;
        public String serviceLevel;	
        public String shipWgt;	
        public String grossWgt;
        public String totalCharge;
        public String packageType;
        public String packDate;
        public String meterNum;
        public orderLines[] lines;
    }
    
    public class OrderLines {
        public String itemNumber;
        public Integer shippedQuantity;
        public String lotNumber;
        public String shippedUOM;
    }
    
    public class CalloutParameters{
        public Id orderId;
        public string serviceEndpointUrl;
        public string accessToken;
        public string accessTokenForS3;
        public Boolean isRetrieve;
        public string s3Endpoint;
        public string x_Merck_APIKey;
        public string idp;
        public string authorization;
    }

    Public Class InventoryListRequest{
        public String companyNumber;
        public String token;
        public String itemAlias;
        public String attribute1;
        public String attribute2;
        public String attribute3;
        public String attribute4;
        public String attribute5;
        public String attribute6;
        public String attribute7;
        public String attribute8;
        public String attribute9;
        public String attribute10;
        public String page;
    }

    Public Class Attribute{
        public String attribute1;
        public String attribute2;
        public String attribute3;
        public String attribute4;
        public String attribute5;
        public String attribute6;
        public String attribute7;
        public String attribute8;
        public String attribute9;
        public String attribute10;
    }

    Public Class Item {
		public Integer itemId;	
		public String itemCode;	
		public String itemAlias;
		public String description;	
		public String longDescription;
		public Integer netAvailableBalance;	
		public Integer maximumQuantity;
		public String activationDate;	
		public boolean itemStatus;
		public boolean ddrFlag;
		public boolean ddrZeroFlag;
		public Integer netAvailableBalanceHICC;	
		public Integer netAvailableBalanceHIRV;	
		public Integer netAvailableBalanceHIDL;	
		public Integer netAvailableBalanceHIDN;	
		public String expirationDate;		
		Public String attribute01;
        Public String attribute02;
        Public String attribute03;
        Public String attribute04;
        Public String attribute05;
        Public String attribute06;
        Public String attribute07;
        Public String attribute08;
        Public String attribute09;
        Public String attribute10;
        Public AttributeMapping attributeMapping;
        Public Pagination pagination;
	}

    Public Class Items{
        Public List<Item> Items;
        Public Pagination pagination;
    }

    Public Class AttributeMapping {
        Public String attribute01;
        Public String attribute02;
        Public String attribute03;
        Public String attribute04;
        Public String attribute05;
        Public String attribute06;
        Public String attribute07;
        Public String attribute08;
        Public String attribute09;
        Public String attribute10;
    }

    Public class Pagination {
		public Integer pageSize;
		public Integer page;
		public Integer totalItems;
	}
    
    Public PrintOrderRequest createPlaceOrderRequest(MSD_CORE_HEQ_Order__c order){
        PrintOrderRequest printRequest = new PrintOrderRequest();
        printRequest.customerOrderNumber = Label.MSD_CORE_HEQ_Customer_Order_Start_Number + order.Name.split('-')[1];
        printRequest.attribute1 = Label.MSD_CORE_HEQ_ID;
        printRequest.allItems = getOrderItems(order);
        printRequest.serviceType = MSD_CORE_HEQ_Utility.runningInASandbox ? Label.MSD_CORE_HEQ_Service_Type_For_Test : Label.MSD_CORE_HEQ_Service_Type;
        printRequest.customerNumber = Label.MSD_CORE_HEQ_Customer_Number;
        printRequest.wmsWarehouseId = '';
        string billingAddress = '';
        if(String.isNotBlank(order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_1__c)){
            billingAddress += order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_1__c + ' ';
        }
        if(String.isNotBlank(order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_2__c)){
            billingAddress += order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_2__c + ' ';
        }
        if(String.isNotBlank(order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_3__c)){
            billingAddress += order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_3__c;
        }
        
        printRequest.billToAddress1 = billingAddress.trim();
        printRequest.billToCity = order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_City__c;
        printRequest.billToCountry = Label.MSD_CORE_HEQ_Default_Country_For_Print;
        printRequest.billToEmailAddress = order.MSD_CORE_Requestor__r != NULL ? order.MSD_CORE_Requestor__r.Email : ''; 
        printRequest.billToFirstName = order.MSD_CORE_Requestor__r != NULL ? order.MSD_CORE_Requestor__r.FirstName : ''; 
        printRequest.billToLastName = order.MSD_CORE_Requestor__r != NULL ? order.MSD_CORE_Requestor__r.LastName : ''; 
        printRequest.billToZipCode = order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Zip_Code__c;
        printRequest.billToState = order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_State__c;  
        printRequest.orderItems = getOrderItems(order);
        printRequest.shipToAddress1 = billingAddress.trim();
        printRequest.shipToCity = order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_City__c;
        printRequest.shipToCountry = Label.MSD_CORE_HEQ_Default_Country_For_Print;
        printRequest.shipToEmailAddress = order.MSD_CORE_Customer__r !=NULL ?order.MSD_CORE_Customer__r.Email:order.MSD_CORE_Account__r.MSD_CORE_HEQ_Email__c; // order.MSD_CORE_Customer__r.Email;
        printRequest.shipToFirstName = order.MSD_CORE_Customer__r !=NULL ?order.MSD_CORE_Customer__r.FirstName:order.MSD_CORE_Account__r.FirstName;
        printRequest.shipToHomePhone = Label.MSD_CORE_HEQ_Phone_Print;     
        printRequest.shipToLastName = order.MSD_CORE_Customer__r !=NULL ?order.MSD_CORE_Customer__r.LastName:order.MSD_CORE_Account__r.LastName;// order.MSD_CORE_Customer__r.LastName;
        printRequest.shipToPhone = Label.MSD_CORE_HEQ_Phone_Print;
        printRequest.shipToZipCode = order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Zip_Code__c;
        printRequest.shipToState = order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_State__c; 
        
        return printRequest;
    }

    Public PrintOrderRequestForS3 createPlaceOrderRequest(MSD_CORE_HEQ_Order__c order, string accessToken){
        PrintOrderRequestForS3 printRequest = new PrintOrderRequestForS3();
        printRequest.accessToken = accessToken;
        printRequest.customerOrderNumber= Label.MSD_CORE_HEQ_Customer_Order_Start_Number + order.Name.split('-')[1];
        printRequest.attribute1 = Label.MSD_CORE_HEQ_ID;
        printRequest.allItems = getOrderItems(order);
        printRequest.serviceType = MSD_CORE_HEQ_Utility.runningInASandbox ? Label.MSD_CORE_HEQ_Service_Type_For_Test : Label.MSD_CORE_HEQ_Service_Type;
        printRequest.customerNumber = Label.MSD_CORE_HEQ_Customer_Number;
        printRequest.wmsWarehouseId = '';
        string billingAddress = '';
        if(String.isNotBlank(order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_1__c)){
            billingAddress += order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_1__c + ' ';
        }
        if(String.isNotBlank(order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_2__c)){
            billingAddress += order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_2__c + ' ';
        }
        if(String.isNotBlank(order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_3__c)){
            billingAddress += order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Address_3__c;
        }
        printRequest.billToAddress1 = billingAddress.trim();
        printRequest.billToCity = order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_City__c;
        printRequest.billToCountry = Label.MSD_CORE_HEQ_Default_Country_For_Print;
        printRequest.billToEmailAddress = order.MSD_CORE_Requestor__r != NULL ? order.MSD_CORE_Requestor__r.Email : ''; 
        printRequest.billToFirstName = order.MSD_CORE_Requestor__r != NULL ? order.MSD_CORE_Requestor__r.FirstName : ''; 
        printRequest.billToLastName = order.MSD_CORE_Requestor__r != NULL ? order.MSD_CORE_Requestor__r.LastName : '';
        printRequest.billToZipCode = order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Zip_Code__c;
        printRequest.billToState = order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_State__c;  
        printRequest.orderItems = getOrderItems(order);
        printRequest.shipToAddress1 = billingAddress.trim();
        printRequest.shipToCity = order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_City__c;
        printRequest.shipToCountry = Label.MSD_CORE_HEQ_Default_Country_For_Print;
        printRequest.shipToEmailAddress = order.MSD_CORE_Customer__r !=NULL ?order.MSD_CORE_Customer__r.Email:order.MSD_CORE_Account__r.MSD_CORE_HEQ_Email__c; // order.MSD_CORE_Customer__r.Email;
        printRequest.shipToFirstName = order.MSD_CORE_Customer__r !=NULL ?order.MSD_CORE_Customer__r.FirstName:order.MSD_CORE_Account__r.FirstName;
        printRequest.shipToHomePhone = Label.MSD_CORE_HEQ_Phone_Print;     
        printRequest.shipToLastName = order.MSD_CORE_Customer__r !=NULL ?order.MSD_CORE_Customer__r.LastName:order.MSD_CORE_Account__r.LastName;// order.MSD_CORE_Customer__r.LastName;
        printRequest.shipToPhone = Label.MSD_CORE_HEQ_Phone_Print;
        printRequest.shipToZipCode = order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_Zip_Code__c;
        printRequest.shipToState = order.MSD_CORE_HEQ_Address__r.MSD_CORE_HEQ_State__c; 
        
        return printRequest;
    }
    
    Public RetrieveOrderRequest createRetrieveOrderRequest(MSD_CORE_HEQ_Order__c order){
        
        RetrieveOrderRequest retrieveOrderRequest = new RetrieveOrderRequest();
        retrieveOrderRequest.customerOrderNumber = order.MSD_CORE_Cust_Order_Number__c;
        
        return retrieveOrderRequest;
    }
    
    Public InventoryListRequest createInventoryListRequest(String token, String itemAlias, Attribute attribute, String page){
        InventoryListRequest inventoryListRequest = new InventoryListRequest();

        inventoryListRequest.token = token;
        inventoryListRequest.companyNumber = Label.MSD_CORE_HEQ_Customer_Number;
        inventoryListRequest.itemAlias = itemAlias;
        inventoryListRequest.attribute1 = (attribute != NULL && attribute.attribute1 != Null) ? attribute.attribute1 : NULL;
        inventoryListRequest.attribute2 = (attribute != NULL && attribute.attribute2 != Null) ? attribute.attribute2 : NULL;
        inventoryListRequest.attribute3 = (attribute != NULL && attribute.attribute3 != Null) ? attribute.attribute3 : NULL;
        inventoryListRequest.attribute4 = (attribute != NULL && attribute.attribute4 != Null) ? attribute.attribute4 : NULL;
        inventoryListRequest.attribute5 = (attribute != NULL && attribute.attribute5 != Null) ? attribute.attribute5 : NULL;
        inventoryListRequest.attribute6 = (attribute != NULL && attribute.attribute6 != Null) ? attribute.attribute6 : NULL;
        inventoryListRequest.attribute7 = (attribute != NULL && attribute.attribute7 != Null) ? attribute.attribute7 : NULL;
        inventoryListRequest.attribute8 = (attribute != NULL && attribute.attribute8 != Null) ? attribute.attribute8 : NULL;
        inventoryListRequest.attribute9 = (attribute != NULL && attribute.attribute9 != Null) ? attribute.attribute9 : NULL;
        inventoryListRequest.attribute10 = (attribute != NULL && attribute.attribute10 != Null) ? attribute.attribute10 : NULL;
        inventoryListRequest.page = page != NULL ? page : NULL;

        return inventoryListRequest;
    }

    public List<PrintOrderItemRequest> getOrderItems(MSD_CORE_HEQ_Order__c order){
        List<PrintOrderItemRequest> orderItems = new List<PrintOrderItemRequest>();
        
        for(MSD_CORE_HEQ_Order_Items__c heqOrderItem : order.HEQ_Order_Items__r){
            PrintOrderItemRequest orderItem = new PrintOrderItemRequest();
            
            orderItem.itemCode = heqOrderItem.MSD_CORE_HEQ_ItemCode__c;
            orderItem.itemId = getItemIdFromCode(heqOrderItem.MSD_CORE_HEQ_ItemCode__c);  
            orderItem.sequenceID = heqOrderItem.MSD_CORE_Customization_Id__c;
            orderItem.printFileName = heqOrderItem.MSD_CORE_Print_File_Name__c.replaceAll('/', '_') + '.pdf';        
            orderItem.itemQty = Integer.valueOf(heqOrderItem.MSD_CORE_Item_Quantity__c);  
            orderItem.printFileUrl = heqOrderItem.MSD_CORE_Print_Ready_File__c;
            orderItems.add(orderItem);
        }
        
        return orderItems;        
    }
    
    public static Blob getFileAsBlobForPrint(Id resourceId){
        List<ContentVersion> file = [SELECT Title, MSD_CORE_HEQ_Customization_Id__c, VersionData 
                                    FROM ContentVersion WHERE Id =: resourceId AND IsLatest = TRUE AND IsMajorVersion = TRUE];
        if(file == NULL || file.size() < 1){
            throw new GenericException('File Content not found for the given resource Id');
        }
        return file[0].VersionData;
    }
    
    Public String getDownloadLink(Id resourceId){
        List<ContentDistribution> contentDist = [SELECT Id, DistributionPublicUrl, ContentDownloadUrl FROM ContentDistribution WHERE ContentVersionId =: resourceId];
        if(contentDist != NULL && contentDist.size() > 1){
            return contentDist[0].ContentDownloadUrl;
        }
        return MSD_CORE_HEQ_Utility.createContentDistributionLink(resourceId, 1);
    }

    public static String getItemIdFromCode(String itemCode){
        List<MSD_CORE_HEQ_Inventory_Item_Mapping__c> inventoryList = [SELECT MSD_CORE_Item_Id__c FROM 
                                                                        MSD_CORE_HEQ_Inventory_Item_Mapping__c 
                                                                        WHERE MSD_CORE_Item_Code__c =: itemCode];
        System.debug('### inventoryList '+inventoryList);
        System.debug('### inventoryList size '+inventoryList.size());
        if(inventoryList != NULL && inventoryList.size() > 0){
            return inventoryList[0].MSD_CORE_Item_Id__c;
        }else{
            return null;
        }
       
    }

    public static List<MSD_CORE_HEQ_Order_Items__c> createOrderItem(MSD_CORE_HEQ_PrintOrderDataHandler.RetrieveOrderDetailsResponse orderDetail){
        List<MSD_CORE_HEQ_Order_Items__c> objOrderItemList = new List<MSD_CORE_HEQ_Order_Items__c>();
        for(MSD_CORE_HEQ_PrintOrderDataHandler.allItems objRespOrderItem : orderDetail.allItems){
            MSD_CORE_HEQ_Order_Items__c objOrderItem = new MSD_CORE_HEQ_Order_Items__c();
            objOrderItem.MSD_CORE_Item_ID__c = Decimal.valueOf(objRespOrderItem.itemId);
            objOrderItem.MSD_CORE_WarehouseId__c = String.valueOf(objRespOrderItem.warehouseId);
            objOrderItem.MSD_CORE_WarehouseName__c = objRespOrderItem.warehouseName;
            objOrderItem.MSD_CORE_WarehouseNumber__c = String.valueOf(objRespOrderItem.warehouseNumber);
            objOrderItem.MSD_CORE_Wms_WarehouseId__c = objRespOrderItem.wmsWarehouseId;
            objOrderItem.MSD_CORE_Item_Quantity__c = Decimal.valueOf(objRespOrderItem.itemQty);
            objOrderItem.MSD_CORE_LineNumber__c = objRespOrderItem.lineNumber; 
            objOrderItem.MSD_CORE_OrderEntryLineId__c = String.valueOf(objRespOrderItem.orderEntryLineId);
            
            objOrderItemList.add(objOrderItem);
        }
        return objOrderItemList;
    }

    public static MSD_CORE_HEQ_Order_Additional_Info__c createAdditionalOrderInfo(MSD_CORE_HEQ_PrintOrderDataHandler.OrderAdditionalInfo additionalInfo){
        MSD_CORE_HEQ_Order_Additional_Info__c addtionalInfoObj = new MSD_CORE_HEQ_Order_Additional_Info__c();
        if(additionalInfo != NULL){
        addtionalInfoObj.MSD_CORE_Coupon__c = additionalInfo.coupon;
        addtionalInfoObj.MSD_CORE_CouponCode__c = additionalInfo.couponCode;
        addtionalInfoObj.MSD_CORE_Created_By__c = String.valueOf(additionalInfo.createdBy);
        addtionalInfoObj.MSD_CORE_Created_on__c = additionalInfo.createdOn;
        addtionalInfoObj.MSD_CORE_DiscountAmount__c = additionalInfo.discountAmount;
        addtionalInfoObj.MSD_CORE_OrderAddlInfoId__c = String.valueOf(additionalInfo.orderAddlInfoId);
        addtionalInfoObj.MSD_CORE_OrderPlacedDate__c = additionalInfo.orderPlacedDate;
        addtionalInfoObj.OrderReleasedDate__c = additionalInfo.orderReleasedDate;
        addtionalInfoObj.MSD_CORE_ParticipantId__c = additionalInfo.participantId;
        addtionalInfoObj.MSD_CORE_PaymentDetail__c = additionalInfo.paymentDetail;
        addtionalInfoObj.MSD_CORE_SalesTax__c = additionalInfo.salesTax;
        addtionalInfoObj.MSD_CORE_SalesTotal__c = additionalInfo.salesTotal;
        addtionalInfoObj.MSD_CORE_SalesPrice__c = additionalInfo.salesPrice;
        addtionalInfoObj.MSD_CORE_Shipping__c = additionalInfo.shipping;
        addtionalInfoObj.MSD_CORE_ShippingAmount__c = additionalInfo.shippingAmount;
        addtionalInfoObj.MSD_CORE_SubTotal__c = additionalInfo.subTotal;
        addtionalInfoObj.MSD_CORE_Total__c = additionalInfo.total;
        addtionalInfoObj.MSD_CORE_Updated_By__c = additionalInfo.updatedBy;
        addtionalInfoObj.MSD_CORE_Updated_On__c = additionalInfo.updatedOn;
		}
        return addtionalInfoObj;
    
    }

    public static List<MSD_CORE_HEQ_ShipmentList__c> createShipmentList(List<MSD_CORE_HEQ_PrintOrderDataHandler.ShipmentList> responseShipmentList){
        List<MSD_CORE_HEQ_ShipmentList__c> shipmentList = new List<MSD_CORE_HEQ_ShipmentList__c>();
        for(MSD_CORE_HEQ_PrintOrderDataHandler.ShipmentList responseShipment : responseShipmentList){
            MSD_CORE_HEQ_ShipmentList__c shipment = new MSD_CORE_HEQ_ShipmentList__c();
            shipment.MSD_CORE_CarrierCode__c = responseShipment.carrierCode;
            shipment.MSD_CORE_CartonId__c = responseShipment.cartonId;
            shipment.MSD_CORE_GrossWgt__c = String.valueOf(responseShipment.grossWgt);
            shipment.MSD_CORE_MeterNum__c = responseShipment.meterNum;
            shipment.MSD_CORE_PackDate__c = responseShipment.packDate;
            shipment.MSD_CORE_PackageType__c = responseShipment.packageType;
            shipment.MSD_CORE_ServiceLevel__c = responseShipment.serviceLevel;
            shipment.MSD_CORE_ShipWgt__c = String.valueOf(responseShipment.shipWgt);
            shipment.MSD_CORE_TotalCharge__c = responseShipment.totalCharge;
            shipment.MSD_CORE_TrackNo__c = responseShipment.trackNo;

            shipmentList.add(shipment);
        }

        return shipmentList;
    }
    
}