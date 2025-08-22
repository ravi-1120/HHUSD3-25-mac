/**
 * Queueable class to handle PDF generation asynchronously
 * This ensures script answers are fully committed before PDF generation
 */
public class MSD_CORE_PQC_PDFGenerationQueueable implements Queueable, Database.AllowsCallouts {
    
    private Map<String, Object> pdfParameters; 
    
    /**
     * @description Constructor that accepts PDF generation parameters
     * @param pdfParams Map containing all necessary parameters for PDF generation
     */
    public MSD_CORE_PQC_PDFGenerationQueueable(Map<String, Object> pdfParams) {
        this.pdfParameters = pdfParams;
    }
    
    public void execute(QueueableContext context) {
        try {
             System.debug('Starting PDF generation in queueable context');
            System.debug('PDF Parameters: ' + pdfParameters);
            
            // Extract parameters
            String caseId = (String) pdfParameters.get('caseId');
            String scriptId = (String) pdfParameters.get('scriptId');
            String productType = (String) pdfParameters.get('productType');
            String scriptType = (String) pdfParameters.get('scriptType');
            String caseNumber = (String) pdfParameters.get('caseNumber');
            String caseScriptId = (String) pdfParameters.get('caseScriptId');
            List<Id> answerIds = (List<Id>) pdfParameters.get('answerIds');
            
			// Validate required parameters
            if (String.isBlank(caseId) || String.isBlank(caseScriptId)) {
                System.debug('ERROR: Missing required parameters - caseId: ' + caseId + ', caseScriptId: ' + caseScriptId);
                return;
            }


			 // Generate and attach PDF
            MSD_CORE_PQC_PDFGeneration.generateAndAttachPDF(caseId, scriptId, productType, scriptType, caseNumber, caseScriptId);
            System.debug('PDF generation completed successfully');
            
        } catch (Exception e) {
            System.debug('Error in PDFGenerationQueueable: ' + e.getMessage());          
            throw e;  
        }
    }  
    @AuraEnabled(cacheable=false)
    public static String checkJobStatus(Id jobId) {
        if (String.isBlank(jobId)) {
            throw new AuraHandledException('Job Id is required');
        }

        List<AsyncApexJob> jobs = [SELECT Id, JobType, ApexClass.Name, Status FROM AsyncApexJob WHERE JobType = 'Queueable' AND ApexClass.Name = 'MSD_CORE_PQC_PDFGenerationQueueable' AND Id = :jobId LIMIT 1];
            String jobStatus = '';

            if (!jobs.isEmpty()) {
                AsyncApexJob job = jobs[0];
                jobStatus = job.Status;
            }

        return jobStatus; // Queued, Processing, Completed, Failed, Aborted
    }     
}