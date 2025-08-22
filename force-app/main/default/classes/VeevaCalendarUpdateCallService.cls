public inherited sharing class VeevaCalendarUpdateCallService {
    public static Map<String, String> updateCallTime(Id recordId, Datetime startDate, Integer duration, Boolean allDay, Boolean hasDateTimePermission, Boolean updateRemoteMeeting) {
        return VeevaCalendarUpdateCallService.updateCallTime(recordId, startDate, duration, allDay, hasDateTimePermission, updateRemoteMeeting, new VeevaRemoteMeetingService(), new VeevaEngageService());
    }

    @TestVisible
    private static Map<String, String> updateCallTime(Id recordId, Datetime startDate, Integer duration, Boolean allDay, Boolean hasDateTimePermission, Boolean updateRemoteMeeting, VeevaRemoteMeetingService remoteMeetingService, VeevaEngageService engageService) {
        // if user does not have FLS for the Call Datetime field, we return a date string without the time component via formatAllDay
        String updatedEventDateTime = hasDateTimePermission && !allDay ? VeevaCalendarEvent.formatHourly(startDate, duration) : VeevaCalendarEvent.formatAllDay(Date.valueOf(startDate), duration);
        Boolean canUpdateEngageRemoteMeetingOnReschedule =  canUpdateEngageRemoteMeetingOnReschedule();
        Boolean canUpdateMSTeamsRemoteMeetingOnReschedule = canUpdateRemoteMeetingOnReschedule('MS_Teams_Remote_Meeting_vod__c');
        Boolean canUpdateZoomRemoteMeetingOnReschedule = canUpdateRemoteMeetingOnReschedule('Zoom_Remote_Meeting_vod__c');

        Map<String, String> result = new Map<String, String>();
        Map<Id, String> remoteMeetingIdToTypeMap = new Map<Id, String>();
        result.put('data', updatedEventDateTime);

        try {
            Id engageRemoteMeetingId;
            Boolean engageUpdateResponseStatus = false;
            String remoteMeetingType;
            List<Call2_vod__c> toUpdateCalls = [SELECT Id, Call_Datetime_vod__c, Remote_Meeting_vod__c, Remote_Meeting_Type_vod__c, MS_Teams_Remote_Meeting_vod__c, Zoom_Remote_Meeting_vod__c, Call_Date_vod__c, Duration_vod__c FROM Call2_vod__c WHERE Id = :recordId or Parent_Call_vod__c = :recordId];
            for (Call2_vod__c call : toUpdateCalls) {
                if (!hasDateTimePermission && call.Call_Datetime_vod__c != null) {
                    result.put('error', 'Can not update calls with populated Call_Datetime_vod__c and missing Call_Datetime_vod__c permissions');
                    return result;
                }
                if (canUpdateEngageRemoteMeetingOnReschedule && String.isNotBlank(call.Remote_Meeting_vod__c) && engageRemoteMeetingId == null) {
                    engageRemoteMeetingId = call.Remote_Meeting_vod__c;
                }
                if (canUpdateMSTeamsRemoteMeetingOnReschedule && call.MS_Teams_Remote_Meeting_vod__c != null) {
                    remoteMeetingIdToTypeMap.put(call.MS_Teams_Remote_Meeting_vod__c, 'msTeamsRemoteMeeting');
                }
                if (canUpdateZoomRemoteMeetingOnReschedule && call.Zoom_Remote_Meeting_vod__c != null) {
                    remoteMeetingIdToTypeMap.put(call.Zoom_Remote_Meeting_vod__c, 'zoomRemoteMeeting');
                }
                remoteMeetingType = call.Remote_Meeting_Type_vod__c;
            }
            result.put('remoteMeetingType', remoteMeetingType);
            if (updateRemoteMeeting && engageRemoteMeetingId != null) {
                engageUpdateResponseStatus = engageService.updateEngageMeetingTimes(engageRemoteMeetingId, startDate, duration);
            }
            updateRemoteMeetingRecords(remoteMeetingIdToTypeMap, startDate, duration, remoteMeetingService, result);
            if (updateRemoteMeeting && engageRemoteMeetingId != null) {
                engageService.updateEngageRemoteMeeting(engageRemoteMeetingId, engageUpdateResponseStatus, result);
            }
            updateCallRecordDatetime(recordId, startDate, duration, hasDateTimePermission, toUpdateCalls);
            updateCallObjectives(recordId, startDate.date());
        } catch (DmlException e) {
            result.put('error', e.getDmlMessage(0));
        }
        return result;
    }

    private static void updateCallObjectives(Id recordId, Date startDate) {
        List<Call_Objective_vod__c> callObjectives = VeevaCalendarCallData.getCallObjectivesOutOfRange(recordId, startDate);
        if (!callObjectives.isEmpty()) {
            for (Call_Objective_vod__c objective : callObjectives) {
                objective.Call2_vod__c = null;
            }
            update callObjectives;
        }
    }

    private static void updateCallRecordDatetime(Id recordId, Datetime startDate, Integer duration, Boolean hasDateTimePermission, List<Call2_vod__c> updatedCalls) {
        for (Call2_vod__c call : updatedCalls) {
            if (hasDateTimePermission && call.Call_Datetime_vod__c != null) {
                call.Call_Datetime_vod__c = startDate;
            }
            call.Call_Date_vod__c = Date.valueOf(startDate);
            call.Duration_vod__c = duration;
        }
        update updatedCalls;
    }

    @TestVisible
    private static void updateRemoteMeetingRecords(Map<Id, String> remoteMeetingIdToTypeMap, Datetime startDate, Integer duration, VeevaRemoteMeetingService remoteMeetingService, Map<String, String> result) {
        if (!remoteMeetingIdToTypeMap.isEmpty()) {
            Set<Id> remoteMeetingIds = remoteMeetingIdToTypeMap.keySet();
            List<Remote_Meeting_vod__c> remoteMeetings = [SELECT Id, Scheduled_DateTime_vod__c, Scheduled_vod__c, VExternal_id_vod__c, Meeting_Name_vod__c from Remote_Meeting_vod__c WHERE Id IN :remoteMeetingIds];
            for (Remote_Meeting_vod__c remoteMeeting : remoteMeetings) {
                String meetingType = remoteMeetingIdToTypeMap.get(remoteMeeting.Id);
                if (remoteMeetingService.updateRemoteMeeting(remoteMeeting, startDate, duration)) {
                    remoteMeeting.Scheduled_DateTime_vod__c = Datetime.now();
                    remoteMeeting.Scheduled_vod__c = true;
                    result.put(meetingType, 'success');
                } else {
                    remoteMeeting.Scheduled_DateTime_vod__c = null;
                    remoteMeeting.Scheduled_vod__c = false;
                    result.put(meetingType, 'error');
                }
            }
            update remoteMeetings;
        }
    }

    @TestVisible
    private static Boolean canUpdateEngageRemoteMeetingOnReschedule() {
        return requiredRemoteMeetingFieldsUpdateable('Remote_Meeting_vod__c');
    }

    @TestVisible
    private static Boolean canUpdateRemoteMeetingOnReschedule(String remoteMeetingName) {
        return requiredRemoteMeetingFieldsUpdateable(remoteMeetingName) && isRemoteMeetingTypeAndMeetingNameAccessible();
    }

    private static Boolean requiredRemoteMeetingFieldsUpdateable(String remoteMeetingName) {
        Boolean hasRemoteCallDescObj = Schema.SObjectType.Call2_vod__c.fields?.getMap()?.get(remoteMeetingName)?.getDescribe()?.isUpdateable();
        Boolean hasRemoteScheduledDateDescObj = Schema.SObjectType.Remote_Meeting_vod__c.fields?.getMap()?.get('Scheduled_DateTime_vod__c')?.getDescribe()?.isUpdateable();
        Boolean hasRemoteScheduledDescObj = Schema.SObjectType.Remote_Meeting_vod__c.fields?.getMap()?.get('Scheduled_vod__c')?.getDescribe()?.isUpdateable();
        return hasRemoteCallDescObj && hasRemoteScheduledDateDescObj && hasRemoteScheduledDescObj;
    }

    private static Boolean isRemoteMeetingTypeAndMeetingNameAccessible() {
        Boolean hasRemoteCallTypeDescObj = Schema.SObjectType.Call2_vod__c.fields?.getMap()?.get('Remote_Meeting_Type_vod__c')?.getDescribe() != null;
        Boolean meetingNameAccessible = VeevaBaseObject.create('Remote_Meeting_vod__c')?.getAccessibleField('Meeting_Name_vod__c', false, false) != null;
        return hasRemoteCallTypeDescObj && meetingNameAccessible;
    }
}