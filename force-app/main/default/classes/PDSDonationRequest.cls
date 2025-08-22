/*
* Class: PDSDonationRequest
* Author: Gopi Chintamaneni
* Created On: 04/22/2024
* Last Modified: 04/22/2024
*/
public class PDSDonationRequest {
    @AuraEnabled
    public String donationReqId {get;set;}
    @AuraEnabled
    public String recordTypeName {get;set;}
    @AuraEnabled
    public String destinationValue {get;set;}
    @AuraEnabled
    public String taxValue {get;set;}
    @AuraEnabled
    public String indicationValue {get;set;}
    @AuraEnabled
    public String applicationNumber {get;set;}
    @AuraEnabled
    public String doneeId {get;set;}
    @AuraEnabled
    public String donationType {get;set;}
    @AuraEnabled
    public String applicantName {get;set;}
    @AuraEnabled
    public String applicantIns {get;set;}
    @AuraEnabled
    public String approvalDate {get;set;}
    @AuraEnabled
    public String fwdAgent {get;set;}
    @AuraEnabled
    public String addInfoValue {get;set;}
    @AuraEnabled
    public String consignee {get;set;}
    @AuraEnabled
    public String finalRecipient {get;set;}
    @AuraEnabled
    public String shipNotify {get;set;}
    @AuraEnabled
    public String requestSubmitDate {get;set;}
    @AuraEnabled
    public String requestStatus {get;set;}
    @AuraEnabled
    public String shippingStatus {get;set;}
    @AuraEnabled
    public String approver {get;set;}
    @AuraEnabled
    public String reviewer {get;set;}
    @AuraEnabled
    public List<ProductLineItem> productLineItems {get;set;}
    @AuraEnabled
    public List<Id> deletedLineItemIds { get; set; }
    @AuraEnabled
    public String proposalDocument {get;set;}
    @AuraEnabled
    public String proposalDocName {get;set;}
    @AuraEnabled
    public String approvalLetter {get;set;}
    @AuraEnabled
    public String approvalLetterName {get;set;}
    @AuraEnabled
    public String poNumber {get;set;}
    @AuraEnabled
    public Decimal totalValue {get;set;}
    @AuraEnabled
    public String minExpDate {get;set;}
    @AuraEnabled
    public String updateNotify {get;set;}
    @AuraEnabled
    public String proposalId {get;set;}
    //Entity Donataion -->
    @AuraEnabled
    public String department{get;set;}
    @AuraEnabled
    public String contactPerson{get;set;}
    @AuraEnabled
    public String contactPersonEmail{get;set;}
    @AuraEnabled
    public String donationRecepient{get;set;}
    @AuraEnabled
    public String country{get;set;}
    @AuraEnabled
    public String orgType{get;set;}
    @AuraEnabled
    public String otherOrg{get;set;}
    @AuraEnabled
    public String region{get;set;}
    @AuraEnabled
    public String purpose{get;set;}
    @AuraEnabled
    public String influenceCheck{get;set;}
    @AuraEnabled
    public String sponsoringDivisionCheckbox{get;set;}
    @AuraEnabled
    public String mdApp{get;set;}
    @AuraEnabled
    public String mdApprover{get;set;}
    @AuraEnabled
    public String legalApp{get;set;}
    @AuraEnabled
    public String legalApprover{get;set;}
    @AuraEnabled
    public String comApp{get;set;}
    @AuraEnabled
    public String compliance{get;set;}
    @AuraEnabled
    public String allApprovers{get;set;}
    @AuraEnabled
    public String comments{get;set;}
    @AuraEnabled
    public String mdFile{get;set;}
    @AuraEnabled
    public String mdFilename{get;set;}
    @AuraEnabled
    public String uploadCompliance{get;set;}
    @AuraEnabled
    public String uploadCompliancename{get;set;}
    @AuraEnabled
    public String uploadOtherFile{get;set;}
    @AuraEnabled
    public String uploadOtherFilename{get;set;}
    @AuraEnabled
    public String uploadLegal{get;set;}
    @AuraEnabled
    public String uploadLegalname{get;set;}
    @AuraEnabled
    public String regionalManager{get;set;}
    @AuraEnabled
    public String regionalManagerEmail{get;set;}
    @AuraEnabled
    public String dueDiligence{get;set;}
    @AuraEnabled
    public String pharmaco{get;set;}
    @AuraEnabled
    public UserDetails userDetails{get;set;}
    @AuraEnabled
    public String prodHandling{get;set;}
    @AuraEnabled
    public Boolean hasChanges{get;set;}


    public class ProductLineItem{
            @AuraEnabled
            public  String lineItemId {get;set;}
            @AuraEnabled
            public  String productId {get;set;}
            @AuraEnabled
            public  String country {get;set;}
            @AuraEnabled
            public  String shippingStatus {get;set;}
            @AuraEnabled
            public  Decimal tabletsReq {get;set;}
            @AuraEnabled
            public  String localPartner {get;set;}
            @AuraEnabled
            public  String batchNumber {get;set;}
            @AuraEnabled
            public  String expDate {get;set;}
            @AuraEnabled
            public  Decimal actualproductPrice {get;set;}
            @AuraEnabled
            public  Decimal actualSalePrice {get;set;} 
            //Entity Donation-->
            @AuraEnabled
            public  String id {get;set;}
            @AuraEnabled
            public  String name {get;set;}
            @AuraEnabled
            public  String size {get;set;}
            @AuraEnabled
            public  String marketValue {get;set;}
            @AuraEnabled
            public  String quantity {get;set;}
            @AuraEnabled
            public  String expirationDate {get;set;}
            @AuraEnabled
            public  String availableQty {get;set;}
            @AuraEnabled
            public Decimal totalOriginalQty{get;set;}

    }
     public class UserDetails {
        @AuraEnabled
        public String userEmail {get;set;}
        @AuraEnabled
        public String userName {get;set;}
    }

}