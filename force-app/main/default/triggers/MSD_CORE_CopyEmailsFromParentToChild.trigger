trigger MSD_CORE_CopyEmailsFromParentToChild on Case (after insert) {
    // Collect Child Case IDs and Parent Case IDs
    Set<Id> childCaseIds = new Set<Id>();
    Set<Id> parentCaseIds = new Set<Id>(); // To store unique Parent Case IDs

    for (Case childCase : Trigger.new) {
        // Check if the case has a parent and its origin is Email
        if (childCase.ParentId != null && childCase.Origin == 'Email') {
            childCaseIds.add(childCase.Id);
            parentCaseIds.add(childCase.ParentId); // Collect Parent IDs
        }
    }

    // Prepare new Attachment records for Child Cases
    List<Attachment> attachmentsToInsert = new List<Attachment>(); // For Attachments

    if (!parentCaseIds.isEmpty()) {
        // Query Attachments for the Parent Cases
        List<Attachment> parentAttachments = [
            SELECT Id, Name, Body, ContentType, ParentId
            FROM Attachment
            WHERE ParentId IN :parentCaseIds
        ];

        // Prepare new Attachment records for Child Cases
        for (Case childCase : Trigger.new) {
            if (childCase.ParentId != null && childCase.Origin == 'Email') {
                for (Attachment parentAttachment : parentAttachments) {
                    if (parentAttachment.ParentId == childCase.ParentId) {
                        Attachment newAttachment = parentAttachment.clone();
                        newAttachment.ParentId = childCase.Id; // Set the child case as the parent
                        attachmentsToInsert.add(newAttachment);
                    }
                }
            }
        }
    }

    // Insert the new Attachment records
    if (!attachmentsToInsert.isEmpty()) {
        insert attachmentsToInsert;
    }
}