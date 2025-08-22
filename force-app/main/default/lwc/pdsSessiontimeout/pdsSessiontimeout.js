import { LightningElement } from 'lwc';
import getApplicationSettings from '@salesforce/apex/PDS_CustomMetadataHandler.getApplicationSettings';
import { NavigationMixin } from 'lightning/navigation';
import communityPath from '@salesforce/community/basePath';

export default class PdsSessiontimeout extends NavigationMixin(LightningElement) {
    sessionTimeout;

    async connectedCallback() {
        await this.mdpAppSettingsMethod();
        this.startSessionTimeout();
    }

    async mdpAppSettingsMethod() {
        console.log('mdpAppSettingsMethod Called');
        try {
            const data = await getApplicationSettings({ flowDeveloperName: 'MDP_Flow_Settings' });
            if (data) {
                this.appSettings = data;
                console.log('appSettingsResult ' + JSON.stringify(data));
                const timeoutInMinutes = parseInt(this.appSettings.pds_session_timeout__c, 10);
                this.sessionTimeoutDuration = isNaN(timeoutInMinutes) ? 30 * 60 * 1000 : timeoutInMinutes * 60 * 1000;
                console.log('Session Timeout Duration (ms):', this.sessionTimeoutDuration);
            }
        } catch (error) {
            console.error({ error });
        }
    }

    startSessionTimeout() {
        console.log('Session timeout started.');
        const timeout = this.sessionTimeoutDuration || 30 * 60 * 1000;

        if (this.sessionTimeout) {
            clearTimeout(this.sessionTimeout);
        }

        this.sessionTimeout = setTimeout(() => {
            console.log('Session expired, redirecting to login.');
            this.redirectToLogin();
        }, timeout);
    }

    // redirectToLogin() {
    //     this[NavigationMixin.Navigate]({
    //         type: 'standard__webPage',
    //         attributes: {
    //             url: '/login'
    //         }
    //     });
    // }
    redirectToLogin() {
        this.url = communityPath+ '/secur/logout.jsp?retUrl=%2FMEDs%2Flogin';
        window.location.replace(this.url);
    }

}