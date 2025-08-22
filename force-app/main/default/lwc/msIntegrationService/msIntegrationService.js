export default class MsIntegrationService {
    vodInfo;
    settings;
    translatedLabels;
    addCalendarSuccessMsg;
    addCalendarFailureMsg;
    
    constructor(vodInfo, settings) {
        this.vodInfo = vodInfo;
        this.settings = settings;
    }

    async enableUser(addCalendarSuccessMsg, addCalendarFailureMsg) {
        if (this.settings.microsoftAuthServerURL) {
            const preAuthResponse = await this.preAuthorizeUser(this.getPreAuthorizationInfo());
            const authorizeUrl = `${this.settings.microsoftAuthServerURL}/authorize`;

            const baseParamJson = {
                "successMsg": addCalendarSuccessMsg,
                "failureMsg": addCalendarFailureMsg,
                "activationType": "OUTLOOK",
            };

            let fullAuthUrl;
            const { nonce } = preAuthResponse.data || {};
            if (nonce) {
                fullAuthUrl = this.getAuthUrlWithNonce(authorizeUrl, baseParamJson, nonce);
            } else {
                // If pre-authorization fails, we will fallback to the "plaintext" token msauth endpoint for as long as it's available.
                fullAuthUrl = this.getAuthUrlFallback(authorizeUrl, baseParamJson, {
                    "orgId": this.vodInfo.orgId,
                    "userId": this.settings.userId,
                    "userName": this.settings.loginUserName,
                    "endpointUrl": window.location.protocol.concat("//").concat(new URL(this.vodInfo.sfEndpoint).hostname),
                    "isProduction": (this.vodInfo.isSandbox === 'false'),    
                });
            }

            return fullAuthUrl;
        }
        return null;
    }
    
    async preAuthorizeUser(preAuthorizationInfo) {
        if (this.settings.microsoftAuthServerURL) {
            const response = await fetch(`${this.settings.microsoftAuthServerURL}/pre-authorize`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify(preAuthorizationInfo)
            });
            return response.json();
        }
        return {
            status: "FAILURE",
            data: null
        };
    }

    getAuthUrlWithNonce(baseAuthUrl, baseParamJson, nonce) {
        const token = this.encodeJson(baseParamJson);
        return `${baseAuthUrl}?token=${token}&nonce=${encodeURIComponent(nonce)}`;
    }

    getAuthUrlFallback(baseAuthUrl, baseParamJson, userInfo) {
        const token = this.encodeJson({
            ...userInfo,
            ...baseParamJson,
        });
        return `${baseAuthUrl}?token=${token}&redirect`;
    }

    encodeJson(json) {
        let encoded = new TextEncoder().encode(JSON.stringify(json))
        encoded = Array.from(encoded, (x) => String.fromCodePoint(x)).join("");
        return encodeURIComponent(btoa(encoded));
    }

    async getUserAuthorized() {
        if (this.settings.microsoftAuthServerURL) {
            const response = await fetch(`${this.settings.microsoftAuthServerURL}/user-authorized`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify(this.getPreAuthorizationInfo())
            });
            return response.json();
        }
        return {
            status: "FAILURE",
            data: null
        };
    }

    getPreAuthorizationInfo() {
        return { sfSession: this.vodInfo?.sfSession, isProduction: (this.vodInfo?.isSandbox === 'false')};
    }
}