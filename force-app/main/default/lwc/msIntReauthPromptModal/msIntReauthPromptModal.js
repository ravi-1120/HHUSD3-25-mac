import { LightningElement, api } from 'lwc';
import { VeevaMessageRequest } from 'c/veevaMessageService';

export default class MsIntReauthPromptModal extends LightningElement {
    @api
    messageSvc;

    title;
    content;
    loaded;

    async connectedCallback() {
        await this.loadMessages();
        this.loaded = true;
    }

    async loadMessages() {
        const msgRequest = new VeevaMessageRequest();
        msgRequest.addRequest('SIGN_IN_MICROSOFT_365', 'Common', 'Sign In to Microsoft 365', 'signInMicrosoftLabel');
        msgRequest.addRequest('UPDATE_MICROSOFT_CREDENTIALS_OUTLOOK', 'Scheduler', 'You are signed out of Microsoft 365. Sign back in to update your calendar.', 'signedOutMicrosoftText');
        msgRequest.addRequest('LATER', 'Common', 'Later', 'laterBtnLabel');
        msgRequest.addRequest('SIGN_IN', 'Common', 'Sign In', 'signInBtnLabel');

        const msgMap = await this.messageSvc.getMessageMap(msgRequest);
        this.title = msgMap.signInMicrosoftLabel;
        this.content = msgMap.signedOutMicrosoftText;
        this.signInBtnLabel = msgMap.signInBtnLabel;
        this.laterBtnLabel = msgMap.laterBtnLabel;
    }

    handleSignInDeferral() {
        this.dispatchEvent(new CustomEvent('defersignin'));
        this.loaded = false;
    }

    handleSignIn() {
        this.dispatchEvent(new CustomEvent('signin'));
        this.loaded = false;
    }
}