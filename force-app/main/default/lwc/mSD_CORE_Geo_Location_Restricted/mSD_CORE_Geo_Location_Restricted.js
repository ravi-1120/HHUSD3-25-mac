import { LightningElement } from 'lwc';
import RestrictionHeaderLabel from '@salesforce/label/c.MSD_CORE_ae_RestrictionHeader';
import RestrictionMessageLabel from '@salesforce/label/c.MSD_CORE_ae_RestrictionMessage';

export default class MSD_CORE_Geo_Location_Restricted extends LightningElement {
    label=
    {
        RestrictionHeaderLabel,
        RestrictionMessageLabel
    }
}