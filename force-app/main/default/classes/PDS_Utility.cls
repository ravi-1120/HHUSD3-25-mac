/*
* Class: PDS_Utility
* Description: Utility class to store PDS reusable methods
* Author: Raghvendra Rathore (Focal CXM)
* Created On: 04/18/2024
* Version: Initial
*/
public without sharing class PDS_Utility {
    @AuraEnabled
    public static List<Map<String, String>> getPicklistValues(String objectApiName, String fieldApiName) {
        List<Map<String, String>> picklistValuesList = new List<Map<String, String>>();
        
        try {
            Schema.DescribeSObjectResult describeResult = Schema.getGlobalDescribe().get(objectApiName).getDescribe();
            Schema.DescribeFieldResult fieldDescribe = describeResult.fields.getMap().get(fieldApiName).getDescribe();
            List<Schema.PicklistEntry> picklistValues = fieldDescribe.getPicklistValues();
       
            for (Schema.PicklistEntry entry : picklistValues) {
                if (entry.isActive()) {
                    Map<String, String> picklistValue = new Map<String, String>();
                    picklistValue.put('label', entry.getLabel());
                    picklistValue.put('value', entry.getValue());
                    picklistValuesList.add(picklistValue);
                }
            }
        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage());
        }
        
        return picklistValuesList;
    }

    //This method is used to attach given files to the record
    public static String attachRecordDocuments(String recordId, String base64String, String fileName, String fileType) {
        String result = 'Failure';

        try {
            List<ContentVersion> existingVersions = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Title = :fileName LIMIT 1];

            if (!existingVersions.isEmpty()) {
                Id contentDocumentId = existingVersions[0].ContentDocumentId;

                List<ContentDocumentLink> existingLinks = [SELECT Id FROM ContentDocumentLink WHERE LinkedEntityId = :recordId AND ContentDocumentId = :contentDocumentId];

                if (!existingLinks.isEmpty()) {
                    delete existingLinks;
                }

                delete new ContentDocument(Id = contentDocumentId);
            }

            // Create a new ContentVersion
            ContentVersion cv = new ContentVersion();
            cv.Title = fileName;
            cv.VersionData = EncodingUtil.base64Decode(base64String);
            cv.PathOnClient = fileName + '.' + fileType;
            insert cv;

            // Link ContentDocument to recordId
            ContentDocumentLink contentDocumentLink = new ContentDocumentLink();
            contentDocumentLink.ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id].ContentDocumentId;
            contentDocumentLink.LinkedEntityId = recordId;
            contentDocumentLink.Visibility = 'AllUsers';
            insert contentDocumentLink;

            result = 'Success';

        } catch (Exception e) {
            System.debug('attachRecordDocuments Error: ' + e.getMessage());
        }
        return result;
    }



    public static String attachRecordListOfDocuments(String recordId, List<Map<String, String>> documents) {
        String result = 'Failure';

        try {
            List<ContentDocumentLink> linksToDelete = new List<ContentDocumentLink>();
            List<ContentDocument> docsToDelete = new List<ContentDocument>();
            List<ContentVersion> newContentVersions = new List<ContentVersion>();
            List<ContentDocumentLink> newLinks = new List<ContentDocumentLink>();

            Map<String, Id> existingContentMap = new Map<String, Id>();

            for (Map<String, String> doc : documents) {
                String fileName = doc.get('fileLabel');

                List<ContentVersion> existingVersions = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Title = :fileName LIMIT 1];

                if (!existingVersions.isEmpty()) {
                    Id contentDocumentId = existingVersions[0].ContentDocumentId;

                    List<ContentDocumentLink> existingLinks = [SELECT Id FROM ContentDocumentLink WHERE LinkedEntityId = :recordId AND ContentDocumentId = :contentDocumentId];

                    if (!existingLinks.isEmpty()) {
                        linksToDelete.addAll(existingLinks);
                    }

                    docsToDelete.add(new ContentDocument(Id = contentDocumentId));
                }

                ContentVersion cv = new ContentVersion();
                cv.Title = fileName;
                cv.VersionData = EncodingUtil.base64Decode(doc.get('fileContent'));
                // cv.PathOnClient = fileName + '.' + doc.get('fileName').split('\\.')[1];
                cv.PathOnClient = fileName + '.' + doc.get('fileName').substringAfterLast('.');

                newContentVersions.add(cv);
            }

            if (!linksToDelete.isEmpty()) {
                delete linksToDelete;
            }
            if (!docsToDelete.isEmpty()) {
                delete docsToDelete;
            }
            if (!newContentVersions.isEmpty()) {
                insert newContentVersions;
            }

            for (ContentVersion cv : newContentVersions) {
                newLinks.add(new ContentDocumentLink(
                    ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id].ContentDocumentId,
                    LinkedEntityId = recordId,
                    Visibility = 'AllUsers'
                ));
            }

            if (!newLinks.isEmpty()) {
                insert newLinks;
            }

            result = 'Success';

        } catch (Exception e) {
            System.debug('attachRecordDocuments Error: ' + e.getMessage());
        }
        return result;
    }


public class FileAttachmentResult {
    @AuraEnabled public String fileName;
    @AuraEnabled public String status;
    @AuraEnabled public String message;
}

@AuraEnabled
public static List<FileAttachmentResult> attachMultipleRecordDocuments(
    String recordId,
    List<Map<String, String>> files
) {
    List<FileAttachmentResult> results = new List<FileAttachmentResult>();

    if (String.isBlank(recordId)) {
        results.add(createErrorResult('', 'Record ID is required'));
        return results;
    }

    if (files == null || files.isEmpty()) {
        results.add(createErrorResult('', 'No files provided'));
        return results;
    }

    List<ContentVersion> cvsToInsert = new List<ContentVersion>();
    List<Integer> validFileIndexes = new List<Integer>();
    Map<Integer, FileAttachmentResult> indexToResult = new Map<Integer, FileAttachmentResult>();

    for (Integer i = 0; i < files.size(); i++) {
        Map<String, String> fileMap = files[i];
        FileAttachmentResult res = new FileAttachmentResult();
        res.fileName = fileMap?.get('originalFileName') ?? '';

        try {
            if (fileMap == null) {
                throw new CustomException('File data is missing');
            }

            String base64String = fileMap.get('fileContent');
            String fileTitle = fileMap.get('fileTitle');
            String originalFileName = fileMap.get('originalFileName');
            String fileType = fileMap.get('fileType');

            if (String.isBlank(base64String)) {
                throw new CustomException('Empty file content');
            }

            if (fileType != null) {
                fileType = fileType.trim();
                if (fileType.startsWith('.')) {
                    fileType = fileType.substring(1);
                }
            } else {
                fileType = '';
            }

            if (String.isNotBlank(fileTitle) && fileTitle.contains('.')) {
                fileTitle = fileTitle.substring(0, fileTitle.lastIndexOf('.'));
            }

            if (String.isBlank(fileTitle)) {
                throw new CustomException('Missing file title');
            }

            String baseName = String.isNotBlank(fileTitle) ? fileTitle : originalFileName;
            if (String.isBlank(baseName)) {
                throw new CustomException('Missing file title and original file name');
            }

            if (String.isNotBlank(fileType) && !baseName.toLowerCase().endsWith('.' + fileType.toLowerCase())) {
                baseName += '.' + fileType.toLowerCase();
            }

            Blob fileBody;
            try {
                fileBody = EncodingUtil.base64Decode(base64String);
            } catch (Exception e) {
                throw new CustomException('Invalid base64 content');
            }

            ContentVersion cv = new ContentVersion(
                Title = fileTitle,
                PathOnClient = baseName,
                VersionData = fileBody,
                // Origin = 'H',
                // OwnerId = UserInfo.getUserId(),
                // CreatedById = UserInfo.getUserId()
                FirstPublishLocationId = recordId
            );

            cvsToInsert.add(cv);
            validFileIndexes.add(i);
            res.status = 'Pending';
        } catch (Exception e) {
            res.status = 'Error';
            res.message = e.getMessage();
        }

        indexToResult.put(i, res);
    }

    if (!cvsToInsert.isEmpty()) {
        try {
            insert cvsToInsert;
        } catch (DmlException e) {
            for (Integer i : validFileIndexes) {
                FileAttachmentResult res = indexToResult.get(i);
                res.status = 'Error';
                res.message = 'ContentVersion insert failed: ' + e.getMessage();
            }
        }
    }

    // Map<Id, Integer> cvIdToIndex = new Map<Id, Integer>();
    // for (Integer i = 0; i < cvsToInsert.size(); i++) {
    //     cvIdToIndex.put(cvsToInsert[i].Id, validFileIndexes[i]);
    // }

    // Map<Id, Id> cvIdToContentDocId = new Map<Id, Id>();
    // if (!cvsToInsert.isEmpty()) {
    //     for (ContentVersion cv : [
    //         SELECT Id, ContentDocumentId
    //         FROM ContentVersion
    //         WHERE Id IN :cvIdToIndex.keySet()
    //     ]) {
    //         cvIdToContentDocId.put(cv.Id, cv.ContentDocumentId);
    //     }
    // }

    // List<ContentDocumentLink> linksToInsert = new List<ContentDocumentLink>();
    // for (ContentVersion cv : cvsToInsert) {
    //     Id contentDocId = cvIdToContentDocId.get(cv.Id);
    //     if (contentDocId != null) {
    //         linksToInsert.add(new ContentDocumentLink(
    //             ContentDocumentId = contentDocId,
    //             LinkedEntityId = recordId,
    //             ShareType = 'V',
    //             Visibility = 'AllUsers'
    //         ));
    //     } else {
    //         Integer fileIndex = cvIdToIndex.get(cv.Id);
    //         FileAttachmentResult res = indexToResult.get(fileIndex);
    //         res.status = 'Error';
    //         res.message = 'Failed to get ContentDocumentId';
    //     }
    // }

    // if (!linksToInsert.isEmpty()) {
    //     try {
    //         insert linksToInsert;
    //     } catch (DmlException e) {
    //         for (ContentDocumentLink link : linksToInsert) {
    //             Id contentDocId = link.ContentDocumentId;
    //             Integer fileIndex;
    //             for (Id cvId : cvIdToContentDocId.keySet()) {
    //                 if (cvIdToContentDocId.get(cvId) == contentDocId) {
    //                     fileIndex = cvIdToIndex.get(cvId);
    //                     break;
    //                 }
    //             }
    //             if (fileIndex != null) {
    //                 FileAttachmentResult res = indexToResult.get(fileIndex);
    //                 res.status = 'Error';
    //                 res.message = 'ContentDocumentLink insert failed: ' + e.getMessage();
    //             }
    //         }
    //     }
    // }

    for (Integer i : validFileIndexes) {
        FileAttachmentResult res = indexToResult.get(i);
        if (res.status == 'Pending') {
            res.status = 'Success';
            res.message = 'File uploaded successfully';
        }
    }

    results.addAll(indexToResult.values());
    return results;
}

private static FileAttachmentResult createErrorResult(String fileName, String message) {
    FileAttachmentResult res = new FileAttachmentResult();
    res.fileName = fileName;
    res.status = 'Error';
    res.message = message;
    return res;
}

public class CustomException extends Exception {}


    /** Method to fetch and format copyright label for footer */
    @AuraEnabled
    public static String getCopyrightLabel(){
        List<String> params = new List<String>{String.valueOf(System.today().year())};
        String result = String.format(System.label.PDS_Footer_Copyright, params);
        return result;
    }

}