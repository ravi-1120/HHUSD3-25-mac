import BaseCallService from 'c/baseCallService';

export default class DeleteCallService extends BaseCallService {
    async deleteCallResult(id, viewType) {
        const result = await this.ctrl.pageCtrl.deleteCall(id, viewType);
        return { success: result.success ?? false, errorMessage: this._parseErrorMessage(result.error) };
    }
     
    _parseErrorMessage(error) {
        let formattedError = error;
        if (typeof error === 'string') {
            // Extract message property from error string
            const messageMatch = error.match(/message='([^']*?)'/);
            const messageSuffix = messageMatch?.[1] ? `: ${messageMatch?.[1].replace(/\n/g, '').trim()}` : '';
        
            formattedError = `${this.translatedLabels.errorLabel}${messageSuffix}`;
        }
        return formattedError;
    }

}