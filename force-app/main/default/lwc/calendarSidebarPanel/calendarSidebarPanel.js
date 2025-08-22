/* eslint-disable @locker/locker/distorted-html-element-blocked-properties */
import ICON_PATH from '@salesforce/resourceUrl/calendarIcons';
import USER_ID from '@salesforce/user/Id';
import ExternalCalendarSetting from 'c/externalCalendarSetting';

export default class CalendarSidebarPanel {
    USER_CALENDAR_ID = 'veevacalendarresourceid';

    translatedLabels;
    sessionService;
    selectedResources;
    constructor(translatedLabels, externalCalendarInfo, settings, sessionService, eventStoreManager, msIntegrationService) {
        this.translatedLabels = translatedLabels;
        this.sessionService = sessionService;
        this.externalCalendarInfos = externalCalendarInfo?.externalCalendars;
        this.externalCalendarSetting = externalCalendarInfo?.externalCalendarSetting;
        this.shouldFetchExternalEvents = (this.externalCalendarSetting === ExternalCalendarSetting.SHOW_EXT_CALENDAR && this.getSelectedResourcesOnPageLoad().length > 0);        
        this.settings = settings;
        this.eventStoreManager = eventStoreManager;
        this.msIntegrationService = msIntegrationService;
    }

    getSidebarPanelItems(subordinatesInfo){
        this.subordinateMap = this.getSubordinatesMap(subordinatesInfo);
        this.isManager = this.subordinateMap !== null && this.subordinateMap?.length > 0;
        return { 
            eventFilter: null,
            datePicker : {
                weight: 100
            },
            msOutlookTitle: this.getCalendarSectionTitle(),
            myCalendarCheckbox: this.getMyCalendarCheckboxCmp(),
            externalCalendarCmp: this.getExternalCalendarCmp(),
            resourceFilter: this.getResourceFilterComponent()
        }
    }

    getMyCalendarCheckboxCmp() {
        return (this.externalCalendarSetting !== ExternalCalendarSetting.SHOW_EXT_CALENDAR && this.isManager) ?
        // eslint-disable-next-line no-undef
        new bryntum.calendar.Checkbox({
            text     : `${this.settings.userName} (${this.translatedLabels.myCalendarMeLabel})`,
            weight : 300,
            checked: true,
            cls : 'veeva-calendar-checkbox', 
            listeners : {
                beforeChange : () => false,
            }
        }) : null;
    }

    getExternalCalendarCmp() {
        if (this.externalCalendarSetting === ExternalCalendarSetting.SHOW_ADD_CALENDAR_BTN){
            return this.getAddCalendarBtnCmp();
        } 
        if (this.externalCalendarSetting === ExternalCalendarSetting.SHOW_REAUTH_CALENDAR_BTN) {
            return this.getReauthCalendarBtnCmp();
        }
        if (this.externalCalendarSetting === ExternalCalendarSetting.LOADING_MSG){
            return this.getLoadingMsgComponent();
        }
        return null;
    }

    getCalendarSectionTitle(){
        const calendarSectionTitle = this.externalCalendarSetting !== ExternalCalendarSetting.SHOW_EXT_CALENDAR ? this.getTitleTextForInternalCals() : this.getTitleTextForExternalCals();
        return {
            type: 'panel',
            title : (this.externalCalendarSetting !== ExternalCalendarSetting.SHOW_EXT_CALENDAR) ? this.getTitleTextForInternalCals() : this.getTitleTextForExternalCals() ,
            weight: 200,
            cls: !calendarSectionTitle ? 'empty-title-section' :  ''
        }
    }

    getTitleTextForInternalCals(){
        if (this.isManager) {
            return this.translatedLabels.myCalendarsLabel;
        }
        return !this.externalCalendarSetting ? '' : this.translatedLabels.msOutlookTranslatedRtLabel;
    }

    getTitleTextForExternalCals(){
        return this.isManager ? '' : this.translatedLabels.msOutlookTranslatedRtLabel;
    }

    getResourceFilterComponent(){        
        return((
            this.isManager 
            || this.externalCalendarSetting === ExternalCalendarSetting.SHOW_EXT_CALENDAR 
            || this.externalCalendarSetting === ExternalCalendarSetting.SHOW_REAUTH_CALENDAR_BTN) 
            ? this.getResourceFilterCmp() 
            : { weight: 500 });
    }

    getLoadingMsgComponent(){
        return {
            style : 'white-space: normal; text-align: left; text-transform: none',
            weight : 400,
            type   : 'label',
            text  : this.translatedLabels.loadingCalendarsMsg,
        };
    }

    getAddCalendarBtnCmp(){
        return {
            weight : 400,
            cls    : 'sidebar-external-calendar-btn',
            style : 'text-transform: none',
            type   : 'button',
            text   : this.translatedLabels.addCalendarLabel,
            icon   : 'b-fa b-fa-plus',
            listeners : {
                click : () => this.handleEnableMsIntegration(),
                args : [undefined]
            }
        };
    }

    getReauthCalendarBtnCmp() {
        return {
            weight : 400,
            cls    : 'reauth-calendar-btn sidebar-external-calendar-btn',
            type   : 'button',
            text   : this.translatedLabels.reauthBtnLabel,
            icon   : 'b-fa b-fa-solid b-fa-triangle-exclamation',
            listeners : {
                click : () => this.handleEnableMsIntegration(),
                args : [undefined]
            }
        };
    }

    getResourceFilterCmp(){
        this.selectedResources = this.getSelectedResourcesOnPageLoad();
        const myCalendarLabel = this.translatedLabels?.myCalendarsLabel;
        const otherCalendarLabel = this.translatedLabels?.otherCalendarsLabel;
        const sortDirection = myCalendarLabel?.localeCompare(otherCalendarLabel) === -1;

        return {
            selected: {
                values: this.getSelectedResourcesOnPageLoad()
            },
            weight: 500,
            store : {
                groupers: 
                this.isManager ? [{ field: 'calendarTypeLabel', ascending: sortDirection }] : [],
                sorters : [],
            },
            collapsibleGroups : true,
            masterFilter : (record) => this.externalCalendarSetting !== ExternalCalendarSetting.SHOW_REAUTH_CALENDAR_BTN
                    || (this.externalCalendarSetting === ExternalCalendarSetting.SHOW_REAUTH_CALENDAR_BTN && (record?.data?.calendarType !== 'My Calendars')),
            itemTpl : (record) => {
                if (record?.data?.calendarType === 'Other Calendars') {
                    const userIdentifierInfo = this.translatedLabels.userIdentifierLabel && record.data?.userIdentifier ? `<b>${this.translatedLabels.userIdentifierLabel ?? ''}</b><br/>${record.data?.userIdentifier}<br/><br/>` : '';
                    const userTerritoryInfo = record.data?.territoryObjLabel ? `<b>${record.data?.territoryObjLabel}</b><br/>${record.data?.territories}` : '';
                    const iconSrc = `${ICON_PATH}/info.svg`;
                    return `<div class="subordinate-cal-info">${record.name}</div> <img class="subordinate-info-icon" src="${iconSrc}" data-btip="${userIdentifierInfo}${userTerritoryInfo}" data-btip-align="l-r"></img>`;
                }
                return record.name;
            },
            allowGroupSelect : false,
            listeners : {
                change : (event) => this.changeSelection(event),
            },
            cls : 'myschedule-resource-filter'
        };
    }

    changeSelection(event) {
        // get a reference to the resource filter
        const resourceFilter = window.calendar.sidebar.items.find(item => item.cls?.contains('myschedule-resource-filter'));
        resourceFilter.collapsibleGroups = true;
        // Ensure that the user's veeva calendar is always selected
        if (!event?.value?.find(selResource => selResource.id === this.USER_CALENDAR_ID)){
            resourceFilter.select(this.USER_CALENDAR_ID);
        }
        if (this.selectedResources?.length > 0) {
            // Ensure only one sudordinate calendar is selected
            const currSubCalIds = event.value?.filter(r => r.calendarType === 'Other Calendars')?.map(r => r.id);            
            if (currSubCalIds?.length > 1) {
                const prevCalId = this.selectedResources.includes(currSubCalIds[0]) ? currSubCalIds[0] : currSubCalIds[1];
                resourceFilter.deselect(prevCalId);
                this.eventStoreManager.setSubordinateUserId(currSubCalIds.find(id => id !== prevCalId));
            } else {
                this.eventStoreManager.setSubordinateUserId(currSubCalIds?.length === 1 ? currSubCalIds[0] : null);
            }
        }
        this.selectedResources = event.value?.map(r => r.id);
    }

    async handleEnableMsIntegration() {
        this.updatePanel();
        const fullAuthUrl = await this.msIntegrationService.enableUser(this.translatedLabels.addCalendarSuccessMsg, this.translatedLabels.addCalendarFailureMsg);
        window.open(fullAuthUrl, "_blank", "width=800, height=500");
    }

   updatePanel() {
        const addCalendarItem = window.calendar.sidebar.items?.find(item => item.text === this.translatedLabels.addCalendarLabel);
        if (addCalendarItem) { window.calendar.sidebar.remove(addCalendarItem); }
        const reauthCalendarItem = window.calendar.sidebar.items?.find(item => item.text === this.translatedLabels.reauthBtnLabel);
        if (reauthCalendarItem) { window.calendar.sidebar.remove(reauthCalendarItem); }
    }

    getSelectedResourcesOnPageLoad() {
        const defaultResources = [this.USER_CALENDAR_ID];
        const userSelectedExternalCalendars = sessionStorage.getItem(`selectedExternalCalendars;${USER_ID}`);
        const resources = (!userSelectedExternalCalendars || userSelectedExternalCalendars === 'undefined' || userSelectedExternalCalendars === '[]') ?
                    [this.externalCalendarInfos.find(externalCalendar => externalCalendar.Is_Default_Calendar_vod__c === true)?.Id] :
                    JSON.parse(userSelectedExternalCalendars);
                    
        if (!resources || resources.length < 1 || !resources[0]) {
            return defaultResources;
        } 
        return resources.includes(this.USER_CALENDAR_ID) ? resources : [this.USER_CALENDAR_ID, ...resources];
    }

    getSubordinatesMap(subordinatesInfo) {
        let subordinateMap = [];
        if (subordinatesInfo) {
            subordinateMap = Object.keys(subordinatesInfo).map((k) => ( {
                'id': k, 'name': subordinatesInfo[k].name,
                'territories' : subordinatesInfo[k].territories,
                'territoryObjLabel' : subordinatesInfo[k].territoryObjLabel,
                'userIdentifier': subordinatesInfo[k].userIdentifier } ));
        }
        return subordinateMap;
    }

    get subordinates() {
        return this.subordinateMap;
    }
}