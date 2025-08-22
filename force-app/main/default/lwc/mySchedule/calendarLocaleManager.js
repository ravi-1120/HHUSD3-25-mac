import LOCALE from '@salesforce/i18n/locale';
import LANGUAGE from '@salesforce/i18n/lang';
import TIME_ZONE from '@salesforce/i18n/timeZone';
import { VeevaMessageRequest } from 'c/veevaMessageService';
import VeevaBryntumLocaleBuilder from 'c/veevaBryntumLocaleBuilder';
import { VeevaLocaleHelper, VeevaDateHelper } from 'c/veevaLocalizationHelper';

export default class CalendarLocaleManager {
    AM_DATETIME = new Date(2000, 0, 1, 1);

    userLocale;
    weekendDays;
    sfOrgLocale;
    language;
    orgTimeZone;
    currentLocaleLabels = {};

    constructor(weekendDays = [6, 0]) {
        this.userLocale = VeevaLocaleHelper.getUserLanguageLocale();
        this.weekendDays = weekendDays;
        this.sfOrgLocale = LOCALE;
        this.language = LANGUAGE;
        this.orgTimeZone = TIME_ZONE;
    }

    static async getWeekendDays() {
        return VeevaDateHelper.getWeekendDays();
    }

    getMeridiemForUsersLanguage(beforeNoon = true) {
        return VeevaDateHelper.getMeridiem(beforeNoon);
    }

    getMeridiemPlaceHolderForDateFormatString() {
        return VeevaDateHelper.getMeridiemPlaceHolderForDateFormatString();
    }

    getLocaleTimeFormatString() {
        const localeTimeFormatParts = Intl.DateTimeFormat(this.sfOrgLocale, {timeStyle: 'short' }).formatToParts(this.AM_DATETIME);
        const is12Hour = localeTimeFormatParts.filter(part=> part.type === 'dayPeriod').length > 0;

        let timeFormatStr = ''; // build a format string based on the locale piece by piece specifically for use by bryntum
        for(const part of localeTimeFormatParts) {
            if(part.type === 'dayPeriod') {
                timeFormatStr += this.getMeridiemPlaceHolderForDateFormatString();
            } else if (part.type !== 'literal') {
                const partFormat = part.type[0].repeat(part.value.length);
                timeFormatStr += !is12Hour && part.type === 'hour' ? partFormat.toUpperCase() : partFormat.toLowerCase();
            } else {
                timeFormatStr += part.value;
            }
        }
        return timeFormatStr;
    }

    getLocaleDateString() {
        const dateParts = Intl.DateTimeFormat(this.sfOrgLocale, {weekday: 'long', month: 'long', day: 'numeric'}).formatToParts();
        let dateFormatStr = '';
        let previousPart;
        const alphanumericRegex = /^[A-Za-z]+$/i;
        
        for (const part of dateParts) {
            if (part.type === 'weekday') {
                dateFormatStr += 'dddd';
                previousPart = bryntum.calendar.DateHelper.format(new Date(), 'dddd'); // eslint-disable-line no-undef
            } else if (part.type === 'month') {
                dateFormatStr += 'MMMM';
                previousPart = bryntum.calendar.DateHelper.format(new Date(), 'MMMM'); // eslint-disable-line no-undef
            } else if (part.type === 'day') {
                dateFormatStr += 'DD';
                previousPart = bryntum.calendar.DateHelper.format(new Date(), 'DD'); // eslint-disable-line no-undef
            } else if (previousPart.trim().endsWith(part.value.trim())) {
                dateFormatStr += part.value === part.value.trim() ? '' : ' '
            } else if (part.type === 'literal' && alphanumericRegex.test(part.value.trim())) { // include locale specific words
                dateFormatStr += `{${part.value}}`;
            } else {
                dateFormatStr += part.value;
            }
        }
        
        return dateFormatStr;
    }

    dateIsOnWeekend(givenDate) {
        return this.weekendDays.includes(givenDate.getDay());
    }

    static getFormattedTime(dateTime) {
        return VeevaDateHelper.formatTime(dateTime);
    }

    static getFormattedDate(dateTime) {
        return VeevaDateHelper.formatMonthDay(dateTime);
    }

    static getFormattedDateRange(date1, date2) {
        return VeevaDateHelper.formatDateRange(date1, date2);
    }

    /* 
    *  Bryntum allows us to "add" locales to their calendar by supplying a locale object.
    *  This is supplied with custom labels for every location of text that is written by bryntum with our calendar implementation.
    *  Some labels, such as the month name and days of the week, are translated by Bryntum using Intl via the DateHelper.locale value - there is no way to provide translations for these.
    *  This is the only way we can translate the calendar dynamically in its current state; see https://www.bryntum.com/docs/calendar/guide/Calendar/customization/localization.
    */
    _getCalendarLocale(labelTranslations, calendar) {
        const defaultLocaleConfig = calendar.localeManager.locales.En;
        const localeName = labelTranslations.dayLabel.trim() ? this.userLocale : 'temporary-locale'; // specify distinct locale for blank labels
        return new VeevaBryntumLocaleBuilder()
            .withUserLocale(this.userLocale)
            .withFirstDayOfWeek(calendar.weekStartDay)
            .withNonWorkingDays(calendar.nonWorkingDays)
            .withLabels({ ...labelTranslations, noRecords: labelTranslations.noneLabel })
            .withLocaleConfigName(localeName)
            .withDefaultLocaleConfig(defaultLocaleConfig)
            .build();
    }

    translateCalendar(labelTranslations, calendar) {
        this.currentLocaleLabels = this._getCalendarLocale(labelTranslations, calendar);
        calendar.localeManager.applyLocale(this.currentLocaleLabels);
    }

    static async loadTranslatedLabels(messageService) {
        const msgRequest = new VeevaMessageRequest()
            .addRequest('OK', 'Common', 'OK', 'okLabel')
            .addRequest('Warning', 'Common', 'Warning', 'warningLabel')
            .addRequest('Error', 'Common', 'Error', 'errorLabel')
            .addRequest('CANCEL', 'Common', 'Cancel', 'cancelLabel')
            .addRequest('DATE', 'CALENDAR', 'Date', 'dateLabel')
            .addRequest('Address', 'Callplan', 'Address', 'addressLabel')
            .addRequest('SIGNED', 'TABLET', 'Signed', 'signedMessage')
            .addRequest('SAMPLE_CARD', 'TABLET', 'Sample Card', 'sampleCardMessage')
            .addRequest('OWNER', 'Common', 'Owner', 'ownerLabel')
            .addRequest('DAY', 'TABLET', 'Day', 'dayLabel')
            .addRequest('WEEK', 'TABLET', 'Week', 'weekLabel')
            .addRequest('MONTH', 'TABLET', 'Month', 'monthLabel')
            .addRequest('AGENDA', 'Common', 'Agenda', 'agendaLabel')
            .addRequest('CALL_SCHEDULE_CONFLICT', 'Common', 'Call Schedule Conflict', 'callConflictLabel')
            .addRequest('VIEW_ACCOUNT', 'Common', 'View Account', 'viewAccountLabel')
            .addRequest('SHOW_WEEKEND', 'Common', 'Show Weekend', 'weekendLabel')
            .addRequest('Today', 'Common', 'Today', 'todayLabel')
            .addRequest('ALL_DAY', 'TABLET', 'All Day', 'allDayLabel')
            .addRequest('MORE', 'Common', 'More', 'moreLabel')
            .addRequest('FILTER', 'TABLET', 'Filter', 'filterLabel')
            .addRequest('END', 'CALENDAR', 'End', 'endLabel')
            .addRequest('YEAR', 'TABLET', 'Year', 'yearLabel')
            .addRequest('EVENTS', 'TABLET', 'Events', 'eventsLabel')
            .addRequest('NONE', 'Common', '--None--', 'noneLabel')
            .addRequest('Edit', 'Common', 'Edit', 'editLabel')
            .addRequest('DELETE', 'Common', 'Delete', 'deleteLabel')
            .addRequest('STATUS', 'Common', 'Status', 'statusLabel')
            .addRequest('NEXT', 'View', 'Next', 'nextLabel')
            .addRequest('PREVIOUS', 'View', 'Previous', 'previousLabel')
            .addRequest('PREV_MONTH', 'CALENDAR', 'Previous Month', 'previousMonthLabel')
            .addRequest('NEXT_MONTH', 'CALENDAR', 'Next Month', 'nextMonthLabel')
            .addRequest('PREVIOUS_YEAR', 'COMMON', 'Previous Year', 'previousYearLabel')
            .addRequest('NEXT_YEAR', 'COMMON', 'Next Year', 'nextYearLabel')
            .addRequest('LAST_WEEK', 'Common', 'Last Week', 'lastWeekLabel')
            .addRequest('NEXT_WEEK', 'Common', 'Next Week', 'nextWeekLabel')
            .addRequest('UNASSIGNED_PRESENTATION', 'CLM', 'Unassigned Presentation', 'unassignedPresentationLabel')
            .addRequest('UNAVAILABLE', 'Scheduler', 'Unavailable', 'unavailableTimeLabel')
            .addRequest('REMOTE_MEETING_SCHEDULE_WARNING', 'RemoteMeeting', 'Remote Meeting is not fully scheduled.', 'remoteNotScheduledLabel')
            .addRequest('INVITATIONS_SENT_PARTIAL', 'RemoteMeeting', '{0} of {1} account attendees have not been invited', 'attendeesNotInvitedLabel')
            .addRequest('MORE_DETAILS', 'Common', 'More Details', 'moreDetailsLabel')
            .addRequest('VIEWED_SLIDES', 'Scheduler', 'Viewed Slides', 'viewedSlidesLabel')
            .addRequest('PAST_REQUEST', 'Scheduler', 'Past Request', 'pastRequestLabel')
            .addRequest('MEETING_TYPE_REQUEST', 'Scheduler', 'Meeting Type Request', 'meetingTypeRequestLabel')
            .addRequest('ADD_ITEM', 'Common', 'Add {0}', 'addObjectTypeLabel')
            .addRequest('INVITEE', 'Scheduler', 'Invitee', 'inviteeLabel')
            .addRequest('SLIDE_NO_DESCRIPTION', 'CLM', 'No description', 'noDescriptionLabel')
            .addRequest('SLIDE_INFO_NOT_AVAILABLE', 'CLM', 'Slide information not available.', 'slideInfoNotAvailableLabel')
            .addRequest('NO_SUBJECT', 'ApprovedEmail', '(No Subject)', 'noSubjectLabel')
            .addRequest('CALENDAR', 'TABLET', 'Calendar', 'calendarLabel')
            .addRequest('ADD_CALENDAR', 'Scheduler', 'Add calendar', 'addCalendarLabel')
            .addRequest('MICROSOFT_AUTH_SUCCESS_CLOSE_WINDOW', 'Common', 'Successfully authenticated to Microsoft. Please close window.', 'addCalendarSuccessMsg')
            .addRequest('MICROSOFT_AUTH_FAILURE_CLOSE_WINDOW', 'Common', 'Unable to authenticate. Please close this window and try again.', 'addCalendarFailureMsg')
            .addRequest('REFRESH_TO_VIEW_EXTERNAL_CALENDAR', 'Scheduler', 'Retrieving {0} Calendars. Please refresh in a few minutes.', 'loadingCalendarsMsg')
            .addRequest('CALL_BACKDATE_WARNING', 'CallReport', 'You may not save a call more than {0} days in the past.', 'backdateMsg')      
            .addRequest('ACCOUNT_VIEW', 'Common', 'Account View', 'accountViewLabel')
            .addRequest('LISTS', 'Common', 'Lists', 'listsLabel')
            .addRequest('ACCOUNTS_NUM_PAREN', 'Common', 'Accounts ({0})', 'accountsNumParenLabel')
            .addRequest('ALL_ACCOUNTS', 'MyAccounts', 'All Accounts', 'allAccountsLabel')
            .addRequest('ALL_PERSON_ACCOUNTS', 'iPad', 'All Person Accounts', 'allPersonAccountsLabel')
            .addRequest('ALL_BUSINESS_ACCOUNTS', 'iPad', 'All Business Accounts', 'allBusinessAccountsLabel')
            .addRequest('DRAG_DROP_CREATE_CALL', 'Scheduler', 'Drag and drop to create call', 'dragAndDropSuggestionLabel')
            .addRequest('SCHEDULER', 'TABLET', 'Scheduler', 'schedulerLabel')
            .addRequest('NO_ACCOUNTS', 'Account', 'No accounts to display', 'noAccountsMsg')
            .addRequest('TRY_AGAIN_ERROR', 'Common', 'Looks like something went wrong. Please try again in a moment.', 'systemErrMsg')
            .addRequest('ACCOUNT_RECORD_TYPE_ICON_MAP', 'Common', '', 'recordTypeIconMapString')
            .addRequest('CONVERT_TO_CALL', 'CLM', 'Convert to Call', 'convertToCallLabel')
            .addRequest('DISCARD', 'Common', 'Discard', 'discardLabel')
            .addRequest('DISCARD_CONFIRMATION', 'CLM', 'This will delete the unassigned presentation', 'discardConfirmationMsg')
            .addRequest('DISCARD_EVENT', 'CLM', 'Discard Event', 'discardEventMsg')
            .addRequest('ADD_CALENDAR_ENTRY', 'Scheduler', 'Add Calendar Entry', 'addCalendarEntryLabel')
            .addRequest('VIEW_CHILD_ACCOUNT', 'Common', 'View Child Account', 'childAccountLabel')
            .addRequest('CHILD_ACCOUNT_VIEW', 'Common', 'Child Account View', 'childAccountViewLabel')
            .addRequest('ALL_CHILD_ACCOUNTS', 'Common', 'All Child Accounts', 'allChildAccountsLabel')
            .addRequest('SEND_INVITATIONS_PROMPT', 'RemoteMeeting', 'You have not sent invitations for this remote meeting. Would you like to send invitations now?', 'remoteMeetingInviteLabel')
            .addRequest('Yes', 'Common', 'Yes', 'yesLabel')
            .addRequest('No', 'Common', 'No', 'noLabel')
            .addRequest('ALERT_TO_REMOVE_CALLOBJECTIVE', 'CallReport', 'Selected Call Objectives will be removed from this Call Report.  Would you like to continue?","alert if the date change will remove any selected call objectives', 'callObjectiveWarningLabel')
            .addRequest('SCHEDULING_FAILED_MS_TEAMS', 'RemoteMeeting', 'Microsoft Teams failed to schedule this meeting.', 'scheduleMSTeamsFailedMsg')
            .addRequest('SCHEDULING_FAILED_ENGAGE', 'RemoteMeeting', 'Engage Meeting failed to schedule. Please try again', 'scheduleEngageFailedMsg')
            .addRequest('PRIVATE', 'Scheduler', 'Private', 'privateLabel')
            .addRequest('CALL_CYCLES', 'Common', 'Call Cycles', 'callCyclesLabel')
            .addRequest('APPLY_CALL_CYCLE', 'iPad', 'Apply Call Cycle', 'applyCallCycleLabel')
            .addRequest('PREVIEW_MESSAGE', 'Scheduler', 'Select which call cycle to preview on your calendar', 'previewCallCycleMsgLabel')
            .addRequest('CYCLE_BY_WEEK', 'Scheduler', 'By Week', 'callCycleByWeekLabel')
            .addRequest('CYCLE_BY_DAY', 'Scheduler', 'By Day', 'callCycleByDayLabel')
            .addRequest('WEEK_X', 'Scheduler', 'Week {0}', 'weekXLabel')
            .addRequest('SELECT_DAY_PREVIEW_BY_WEEK', 'Scheduler', '1. Select call cycle day to preview', 'callCyclePreviewLabel')
            .addRequest('SELECT_DAY_PREVIEW_BY_DAY', 'Scheduler', 'Select call cycle day to preview', 'callCyclePreviewByDayLabel')
            .addRequest('SELECT_DAY_APPLY_BY_WEEK', 'Scheduler', '2. Select day to apply to', 'callCycleApplyLabel')
            .addRequest('CALL_CYCLES_MONTH', 'Scheduler', 'Call cycles cannot be applied through month view', 'disableCallCyclesMonthLabel')
            .addRequest('ACCOUNT_NOT_VALIDATED', 'CallReport', 'Account Not Validated', 'msgAccountNotValidated')
            .addRequest('SCHEDULE_ACCOUNT_RESTRICTION_ERROR', 'Callplan', 'This Account could not be scheduled due to configured restrictions by the account types.', 'msgAccountRestriction')
            .addRequest('CALLS_CANNOT_BE_CREATED', 'Scheduler', '{0} Could Not Be Created', 'callsCannotBeCreatedLabel')
            .addRequest('DONE', 'Common', 'Done', 'doneLabel')
            .addRequest('MANAGE_CALL_CYCLES', 'Scheduler', 'Manage Call Cycles', 'manageCallCyclesLabel')
            .addRequest('WEEK_X', 'Scheduler', 'Week {0}', 'weekXLabel')
            .addRequest('X_Y', 'Common', '{0} {1}', 'xOfYLabel')
            .addRequest('NO_CALL_CYCLES_ON_DAY', 'Scheduler', 'No call cycles on this day', 'noCallCyclesLabel')
            .addRequest('ACCEPT', 'TABLET', 'Accept', 'acceptLabel')
            .addRequest('REMOVE', 'Common', 'Remove', 'removeLabel')
            .addRequest('DECLINE', 'Common', 'Decline', 'declineLabel')
            .addRequest('SKIP', 'Common', 'Skip', 'skipLabel')
            .addRequest('REMOVE_REASON', 'Scheduler', 'Remove Reason', 'removeReasonLabel')
            .addRequest('TOAST_FOR_REMOVED_MEETING_REQUEST', 'Common', '{0} has been removed and will not display on the calendar.', 'toastRemoveLabel')
            .addRequest('TOAST_FOR_ACCEPTED_MEETING_REQUEST', 'Common', 'A {0} has already been created for this {1}.', 'toastAcceptLabel')
            .addRequest('MY_CALENDARS', 'Scheduler', 'My Calendars', 'myCalendarsLabel')
            .addRequest('OTHER_CALENDARS', 'Scheduler', 'Other Calendars', 'otherCalendarsLabel')
            .addRequest('ME_IDENTIFIER', 'Scheduler', 'Me', 'myCalendarMeLabel')
            .addRequest('CYCLE_PLANS', 'iPad', 'Cycle Plans', 'cyclePlansLabel')
            .addRequest('ABBR_ACTUAL', 'CyclePlan', 'A', 'actualAbbreviationLabel')
            .addRequest('ABBR_PLANED', 'CyclePlan', 'P', 'plannedAbbreviationLabel')
            .addRequest('ABBR_SCHEDULED', 'CyclePlan', 'S', 'scheduledAbbreviationLabel')
            .addRequest('ABBR_REMAINING', 'CyclePlan', 'R', 'remainingAbbreviationLabel')
            .addRequest('ABBR_REMAINING_SCHEDULE', 'CyclePlan', 'Rs', 'remainingScheduledAbbreviationLabel')
            .addRequest('TOTAL_RS', 'CyclePlan', 'Total Rs: {0}', 'totalRsLabel')
            .addRequest('GENERIC_DELETE_TITLE', 'Common', 'Delete {0}', 'deleteTitleLabel')
            .addRequest('GENERIC_DELETE_BODY', 'Common', 'Are you sure you want to delete this {0}?', 'deleteMessageLabel')
            .addRequest('SIGN_IN_MICROSOFT_CREDENTIALS_OUTLOOK', 'Scheduler', 'You have been signed out. Sign back in to update your calendar.', 'reauthBtnLabel')

        return messageService.getMessageMap(msgRequest);
    }

    static getBlankLabels() {
        return {
            dateLabel : ' ',
            addressLabel : ' ',
            signedMessage : ' ',
            sampleCardMessage : ' ',
            ownerLabel : ' ',
            dayLabel : ' ',
            weekLabel : ' ',
            monthLabel : ' ',
            agendaLabel : ' ',
            callConflictLabel : ' ',
            viewAccountLabel : ' ',
            weekendLabel : ' ', 
            todayLabel : ' ',
            allDayLabel : ' ',
            moreLabel : ' ',
            filterLabel : ' ',
            endLabel : ' ',
            yearLabel : ' ',
            eventsLabel : ' ',
            noneLabel : ' ',
            editLabel : ' ',
            deleteLabel : ' ',
            statusLabel : ' ',
            nextLabel : ' ',
            previousLabel : ' ',
            previousMonthLabel : ' ',
            nextMonthLabel : ' ',
            previousYearLabel : ' ',
            nextYearLabel : ' ',
            lastWeekLabel : ' ',
            nextWeekLabel : ' ',
            unassignedPresentationLabel : ' ',
            unavailableTimeLabel : ' ',
            remoteNotScheduledLabel : ' ',
            attendeesNotInvitedLabel : ' ',
            moreDetailsLabel : ' ',
            viewedSlidesLabel : ' ',
            pastRequestLabel : ' ',
            meetingTypeRequestLabel : ' ',
            addObjectTypeLabel : ' ',
            inviteeLabel : ' ',
            noDescriptionLabel : ' ',
            slideInfoNotAvailableLabel : ' '
        }
    }
}