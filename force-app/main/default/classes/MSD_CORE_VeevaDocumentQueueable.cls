public class MSD_CORE_VeevaDocumentQueueable implements Queueable, Database.AllowsCallouts {
    private List<MSD_CORE_VeevaDocumentService.DocumentWrapper> documents; // Holds document IDs to be processed

    // Constructor to accept a list of document IDs
    public MSD_CORE_VeevaDocumentQueueable(List<MSD_CORE_VeevaDocumentService.DocumentWrapper> documents) {
        this.documents = documents;
    }

    // Execute method to process documents one at a time
    public void execute(QueueableContext context) {
        if (documents != null && !documents.isEmpty()) {
            // Process the first document in the list
            MSD_CORE_VeevaDocumentService.DocumentWrapper document = documents.remove(0);

            // Fetch document content
            MSD_CORE_VeevaDocumentService.fetchDocumentContent(document);

            // If there are more documents to process, enqueue the next job
            if (!documents.isEmpty()) {
                System.enqueueJob(new MSD_CORE_VeevaDocumentQueueable(documents));
            }
        }
    }
}