@IsTest
public class PDSDonationRequestTest {
    @IsTest
    static void testPDSDonationRequest() {
        PDSDonationRequest donationRequest = new PDSDonationRequest();
        
        donationRequest.donationReqId = 'DR001';
        donationRequest.recordTypeName = 'Standard Donation';
        donationRequest.destinationValue = 'USA';
        donationRequest.taxValue = 'Exempt';
        donationRequest.indicationValue = 'Research';
        donationRequest.applicationNumber = 'APP12345';
        donationRequest.doneeId = 'D001';
        donationRequest.donationType = 'Medical Supplies';
        donationRequest.applicantName = 'John Doe';
        donationRequest.applicantIns = 'XYZ Institute';
        donationRequest.approvalDate = '2024-06-10';
        donationRequest.fwdAgent = 'Forwarding Agent';
        donationRequest.addInfoValue = 'Additional Info';
        donationRequest.consignee = 'Consignee Name';
        donationRequest.finalRecipient = 'Final Recipient';
        donationRequest.shipNotify = 'Notification';
        donationRequest.requestSubmitDate = '2024-06-01';
        donationRequest.requestStatus = 'Pending';
        donationRequest.shippingStatus = 'Not Shipped';
        donationRequest.approver = 'Approver Name';
        donationRequest.reviewer = 'Reviewer Name';
        donationRequest.proposalDocument = 'Proposal Document';
        donationRequest.proposalDocName = 'Proposal.pdf';
        donationRequest.approvalLetter = 'Approval Letter';
        donationRequest.approvalLetterName = 'Approval.pdf';
        donationRequest.poNumber = 'PO12345';
        donationRequest.totalValue = 10000.00;
        donationRequest.minExpDate = '2025-06-10';
        donationRequest.updateNotify = 'Update Notification';
        donationRequest.proposalId = 'P001';

    // Entity Donation Fields
        donationRequest.department = 'Health Dept';
        donationRequest.contactPerson = 'Alice Smith';
        donationRequest.contactPersonEmail = 'alice@example.com';
        donationRequest.donationRecepient = 'XYZ Org';
        donationRequest.country = 'USA';
        donationRequest.orgType = 'Non-profit';
        donationRequest.otherOrg = 'Other Org';
        donationRequest.region = 'North America';
        donationRequest.purpose = 'Community Support';
        donationRequest.influenceCheck = 'Checked';
        donationRequest.sponsoringDivisionCheckbox = 'Yes';
        donationRequest.mdApp = 'Yes';
        donationRequest.mdApprover = 'MD Approver';
        donationRequest.legalApp = 'Yes';
        donationRequest.legalApprover = 'Legal Approver';
        donationRequest.comApp = 'Yes';
        donationRequest.compliance = 'Compliant';
        donationRequest.allApprovers = 'MD, Legal, Compliance';
        donationRequest.comments = 'All looks good.';
        donationRequest.mdFile = 'MD File';
        donationRequest.mdFilename = 'md_file.pdf';
        donationRequest.uploadCompliance = 'Compliance File';
        donationRequest.uploadCompliancename = 'compliance.pdf';
        donationRequest.uploadOtherFile = 'Other File';
        donationRequest.uploadOtherFilename = 'other_file.pdf';
        donationRequest.uploadLegal = 'Legal File';
        donationRequest.uploadLegalname = 'legal_file.pdf';
        donationRequest.regionalManager = 'Manager Name';
        donationRequest.regionalManagerEmail = 'manager@example.com';
        donationRequest.dueDiligence = 'Completed';
        donationRequest.pharmaco = 'Pharmaco Info';
        donationRequest.prodHandling = 'Special Handling';
        // Add user details
        donationRequest.userDetails = new PDSDonationRequest.UserDetails();
        donationRequest.userDetails.userEmail = 'testuser@example.com';
        donationRequest.userDetails.userName = 'Test User';

        PDSDonationRequest.ProductLineItem productLineItem = new PDSDonationRequest.ProductLineItem();
        productLineItem.lineItemId = 'LI001';
        productLineItem.productId = 'P001';
        productLineItem.country = 'USA';
        productLineItem.shippingStatus = 'Pending';
        productLineItem.tabletsReq = 500;
        productLineItem.localPartner = 'Local Partner';
        productLineItem.batchNumber = 'B001';
        productLineItem.expDate = '2025-12-31';
        productLineItem.actualproductPrice = 10.00;
        productLineItem.actualSalePrice = 5.00;

        // Entity Product Details
        productLineItem.id = 'PRD001';
        productLineItem.name = 'Medicine A';
        productLineItem.size = '100mg';
        productLineItem.marketValue = '200';
        productLineItem.quantity = '1000';
        productLineItem.expirationDate = '2026-01-01';
        productLineItem.availableQty = '500';
        
        donationRequest.productLineItems = new List<PDSDonationRequest.ProductLineItem>{ productLineItem };
        donationRequest.deletedLineItemIds = new List<Id>{ 'a01XX0000001234' };
        PDSDonationRequest.ProductLineItem pli = donationRequest.productLineItems[0];
        
    }
}