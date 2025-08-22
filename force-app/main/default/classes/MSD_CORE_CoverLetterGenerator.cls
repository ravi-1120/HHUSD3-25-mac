public class MSD_CORE_CoverLetterGenerator {
    
    public static boolean stopTrigger = false;
    
    /**
     * Generates a PDF from the Visualforce page, saves it to Salesforce Files, 
     * and creates a content distribution link.
     */
    public static Map<String, String> generateAndSavePDF(String currentDate, String productName, String searchedTerm, String type) {
        try {
            MSD_CORE_CoverLetterGenerator.stopTrigger = true;
            
            Map<String, String> pdfMap = new Map<String, String>();
            
            // Generate PDF Blob from the Visualforce page
            PageReference pdfPage = Page.MSD_CORE_CoverLetter; // Update with your VF Page Name
            pdfPage.getParameters().put('currentDate ', currentDate);  // Pass recordId if needed
            pdfPage.getParameters().put('productName', productName);  // Pass recordId if needed
            pdfPage.getParameters().put('searchedTerm', searchedTerm);  // Pass recordId if needed
            pdfPage.getParameters().put('type', type);
            
            Blob pdfBlob = pdfPage.getContent();

            // Define File Name
            String fileName = 'Pipeline_Report_' + System.today().format() + '.pdf';
            
            String accountId = [SELECT Id, Contact.AccountId FROM User WHERE Id =: UserInfo.getUserId()].Contact.AccountId;

            // Create a ContentVersion record (Salesforce Files)
            ContentVersion cv = new ContentVersion();
            cv.Title = fileName;
            cv.PathOnClient = fileName;
            cv.VersionData = pdfBlob;
            cv.IsMajorVersion = true;
            cv.FirstPublishLocationId = accountId ;//UserInfo.getUserId();
            insert cv;

            // Fetch ContentDocumentId from newly created ContentVersion
            ContentVersion insertedCV = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];
            String contentDocumentId = insertedCV.ContentDocumentId;

            /*// Link the file to the record (ContentDocumentLink)
            ContentDocumentLink cdl = new ContentDocumentLink();
            cdl.ContentDocumentId = contentDocumentId;
            cdl.LinkedEntityId = UserInfo.getUserId();
            cdl.ShareType = 'I'; // Viewer access
            cdl.Visibility = 'AllUsers'; // Visible to all users
            insert cdl;*/
            
            System.debug('generatedLink.DistributionPublicUrl ::::: ' + insertedCV.Id);

            // Create ContentDistribution (Public Download Link)
            ContentDistribution cd = new ContentDistribution();
            cd.Name = fileName;
            cd.ContentVersionId = insertedCV.Id;
            cd.RelatedRecordId = accountId;
            cd.PreferencesAllowViewInBrowser = true; // Allows users to view in browser
            cd.PreferencesAllowOriginalDownload = true; // Allows users to download the file
            cd.PreferencesPasswordRequired = false; // No password required
            cd.PreferencesNotifyOnVisit = false; // No email notification on access
            cd.PreferencesLinkLatestVersion = true; // Always link to the latest version
            cd.ExpiryDate = null;
            cd.PreferencesAllowPDFDownload = true;
            cd.PreferencesExpires = false;
            insert cd;

            // Fetch and return the public URL
            ContentDistribution generatedLink = [SELECT Id, PdfDownloadUrl FROM ContentDistribution WHERE Id = :cd.Id LIMIT 1];
            
            System.debug('generatedLink.DistributionPublicUrl ::::: ' + generatedLink.PdfDownloadUrl);
            pdfMap.put(contentDocumentId, generatedLink.PdfDownloadUrl);
            
            return pdfMap; // Returns the public URL

        } catch (Exception e) {
            System.debug('Error generating PDF: ' + e.getMessage());
            return null;
        }
    }
}