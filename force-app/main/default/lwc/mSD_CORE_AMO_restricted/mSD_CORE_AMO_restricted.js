import { LightningElement } from 'lwc';
import staticImage from '@salesforce/resourceUrl/MSD_CORE_restrictedimage';
import restrictionlabel from '@salesforce/label/c.MSD_CORE_AMO_restriction';
import RestrictionHeaderLabel from '@salesforce/label/c.MSD_CORE_ae_RestrictionHeader';
import RestrictionMessageLabel from '@salesforce/label/c.MSD_CORE_ae_RestrictionMessage';

export default class MSD_CORE_AMO_restricted extends LightningElement {
    label=
    {
        restrictionlabel,
        RestrictionHeaderLabel,
        RestrictionMessageLabel
    }
    staticResourceUrl = staticImage;
}