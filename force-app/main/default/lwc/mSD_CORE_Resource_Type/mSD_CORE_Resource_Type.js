import { LightningElement, track, wire } from 'lwc';
import USER_ID from "@salesforce/user/Id";

import arrowiconimage from '@salesforce/resourceUrl/arrowicon';
import virusshieldimage from '@salesforce/resourceUrl/virusshield';
import dnaimage from '@salesforce/resourceUrl/dna';
import searchimage from '@salesforce/resourceUrl/search';
import documentimage from '@salesforce/resourceUrl/document';
import mirarrow from '@salesforce/resourceUrl/MSD_CORE_MIR_arrow';
import mheedomain from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';
import arrowhovericonimage from '@salesforce/resourceUrl/arrowhovericon';
import MHEEImages from '@salesforce/resourceUrl/MHEEImages';

import resourceTypes from '@salesforce/label/c.MSD_CORE_MHEE_Resource_Types';
import diseaseStateDecks from '@salesforce/label/c.MSD_CORE_MHEE_Disease_State_Decks';
import diseaseDecksDescription from '@salesforce/label/c.MSD_CORE_MHEE_Disease_Decks_Description';
import pipelineInformation from '@salesforce/label/c.MSD_CORE_MHEE_Pipeline_Information';
import pipelineDescription from '@salesforce/label/c.MSD_CORE_MHEE_Pipeline_Description';
import mirSearch from '@salesforce/label/c.MSD_CORE_MHEE_MIR_Search';
import mirSearchDescription from '@salesforce/label/c.MSD_CORE_MHEE_MIR_Search_Description';
import amcpDossiers from '@salesforce/label/c.MSD_CORE_MHEE_AMCP_Dossiers';
import amcpDescription from '@salesforce/label/c.MSD_CORE_MHEE_AMCP_Description';
import diseaseInformationEndpoint from '@salesforce/label/c.MSD_CORE_MHEE_Disease_Information_Endpoint';
import pipelineEndpoint from '@salesforce/label/c.MSD_CORE_MHEE_Pipeline';
import mirSearchUrl from '@salesforce/label/c.MSD_CORE_MedicalInfo_Url';
import amcpDossiersEndpoint from '@salesforce/label/c.MSD_CORE_MHEE_AMCP_Dossiers_URL';
import httpProtocol from '@salesforce/label/c.MSD_CORE_MHEE_Http_Protocol';
import MSD_CORE_MHEE_Recently_Added from '@salesforce/label/c.MSD_CORE_MHEE_Recently_Added';
import MHEE_Disease_info from '@salesforce/label/c.MHEE_Disease_info';
import getAllConfigurations from '@salesforce/apex/MSD_CORE_Dashboard.getAllConfigurations';
import getdieseaseforRecent from '@salesforce/apex/MSD_CORE_RequestController.getdieseaseforRecent';
import getContactRole from '@salesforce/apex/MSD_CORE_ProductList.getContactRole';
import medicalInformation from '@salesforce/label/c.MSD_CORE_Medical_information_Caps';
import MheemenuDiseaseinfo from '@salesforce/label/c.MSD_CORE_Disease_information_Caps';
import MSD_Core_MHEE_Publications from '@salesforce/label/c.MSD_Core_MHEE_Publications';
import MSD_Core_MHEE_Congress_Presentations from '@salesforce/label/c.MSD_Core_MHEE_Congress_Presentations';
import MSD_Core_MHEE_Congress_Presentations_Page_URL from '@salesforce/label/c.MSD_Core_MHEE_Congress_Presentations_Page_URL';

export default class ResourceTypes extends LightningElement {
    virusshieldimage = virusshieldimage;
    dnaimage = dnaimage;
    searchimage = searchimage;
    documentimage = documentimage;
    mirarrow = mirarrow;
    arrowiconimage = arrowiconimage;
    arrowhovericonimage = arrowhovericonimage;
    mheedomain = mheedomain;
    mirSearchUrl = mirSearchUrl;
    MHEE_Disease_info = MHEE_Disease_info;
    medicalInformation = medicalInformation;
    MheemenuDiseaseinfo = MheemenuDiseaseinfo;
    resourceTypes = resourceTypes;
    diseaseStateDecks = diseaseStateDecks;
    diseaseDecksDescription = diseaseDecksDescription;
    pipelineInformation = pipelineInformation;
    pipelineDescription = pipelineDescription;
    mirSearch = mirSearch;
    mirSearchDescription = mirSearchDescription;
    amcpDossiers = amcpDossiers;
    amcpDescription = amcpDescription;
    recentleyAdded = MSD_CORE_MHEE_Recently_Added;
    MSD_Core_MHEE_Publications = MSD_Core_MHEE_Publications;
    MSD_Core_MHEE_Congress_Presentations = MSD_Core_MHEE_Congress_Presentations;
    MSD_Core_MHEE_Congress_Presentations_Page_URL = MSD_Core_MHEE_Congress_Presentations_Page_URL

    @track configurations = [];
    @track contactrole = '';

    navigateToDiseaseStateDecks() {
        this.navigateToUrl(diseaseInformationEndpoint, false);
    }

    navigateToPipelineInformation() {
        this.navigateToUrl(pipelineEndpoint, false);
    }

    navigateToMirSearch() {
        this.fireDataLayerEvent('link', '', 'Medical Information', '', 'All Resources', '/all-resources');
        //this.navigateToUrl(mirSearchUrl, false); 
        window.location.href = this.mheedomain + this.mirSearchUrl;
        //window.location.href = this.mirSearchUrl;
    }

    navigateToAmcpDossiers() {
        this.navigateToUrl(amcpDossiersEndpoint, false);
    }

    navigateToUrl(endpoint, openInNewTab) {
        const url = endpoint.startsWith(httpProtocol) ? endpoint : `${this.mheedomain}${endpoint}`;

        if (openInNewTab) {
            // Open the URL in a new tab
            const a = document.createElement('a');
            a.href = url;
            a.target = '_blank';
            a.rel = 'noopener noreferrer';
            a.click();
        } else {
            // Open the URL in the same tab
            window.location.href = url;
        }
    }

    handleMouseOver(event) {
        const arrowIcon = event.currentTarget.querySelector('img.arrow');
        if (arrowIcon) {
            arrowIcon.classList.add('hidden');
            arrowIcon.nextElementSibling.classList.remove('hidden');
        }
    }

    handleMouseOut(event) {
        const arrowIcon = event.currentTarget.querySelector('img.arrow');
        if (arrowIcon) {
            arrowIcon.classList.remove('hidden');
            arrowIcon.nextElementSibling.classList.add('hidden');
        }
    }

    /* Recently Added */
    @track titlelist = ['Disease state decks title', 'Dossiers title', 'IPP title'];
    @track myList = {
                        resourcename: "Disease state decks title",
                        title: "Description text Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do ",
                        content: "Antibacterial/Antifungal"
                    };
    @track mydiseasedata = [];

    @wire(getContactRole, { userId: USER_ID })
    wiredgetContactRole(value) {
        console.log({ value });
        const { data, error } = value;
        if (data) {
            console.log({ data });
            this.contactrole = data;
        }
        if (error) {
            console.log({ error });
        }
    }


    @wire(getdieseaseforRecent)
    wiredData({ error, data }) {
        if (data) {
            this.mydiseasedata = data;
            console.log('mydiseasedata>>' + JSON.stringify(this.mydiseasedata));
        } else if (error) {
            console.error('Error fetching data', error);

        }
    }

    @wire(getAllConfigurations)
    wiredConfigurations({ error, data }) {
        if (data) {
            this.configurations = data;
            this.configurations = data.map(config => {
                return {
                    ...config,
                    imagelink: `${MHEEImages}/MHEE images/${config.MSD_Core_MHEE_Resource_Type_Image_Link__c}`,
                    isNotMirSearch: config.MSD_Core_MHEE_Explore_header__c !== 'Medical Information',
                    exploreHeader: config.MSD_Core_MHEE_Explore_header__c === 'Disease Information' ? this.MheemenuDiseaseinfo : config.MSD_Core_MHEE_Explore_header__c
                };
            });
            console.log('Updated configurations:', JSON.stringify(this.configurations));
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.configurations = undefined;
        }
    }

    handleViewresource(event){
        let tabname = event.currentTarget.dataset.name;
        console.log('tabname>>' + this.tabname);   	
        if (tabname == 'PIE Act Presentation Request'){
            this.fireDataLayerEvent('link', '', 'Pipeline Information Request', '', 'All Resources', '/all-resources');
            window.location.href = this.mheedomain + '/pipeline';
        } else if (tabname == this.MheemenuDiseaseinfo) {
            this.fireDataLayerEvent('link', '', 'Disease State Decks', '', 'All Resources', '/all-resources');
            window.location.href = this.mheedomain + '/disease-information';
        } else if (tabname == this.amcpDossiers){
            this.fireDataLayerEvent('link', '', 'AMCP Dossiers', '', 'Home', 'All Resources', '/all-resources');
            window.location.href = this.mheedomain + '/amcp-dossiers'; 
        } else if (tabname == this.medicalInformation){
            this.fireDataLayerEvent('link', '', 'Medical Information', '', 'All Resources', '/all-resources');
            //window.open(this.mirSearchUrl);
            window.location.href = this.mheedomain + this.mirSearchUrl;
        } else if (tabname == this.MSD_Core_MHEE_Publications) {
            this.fireDataLayerEvent('link', '', 'publications', 'publications', 'All Resources', '/all-resources');
            window.location.href = this.mheedomain + '/publication';
        } else if (tabname == this.MSD_Core_MHEE_Congress_Presentations) {
            this.fireDataLayerEvent('link', '', 'congress presentations', 'congress presentations', 'All Resources', '/all-resources');
            window.location.href = this.mheedomain + this.MSD_Core_MHEE_Congress_Presentations_Page_URL;
            
        }
    }

    // Analytics Events
    fireDataLayerEvent(category, action, label, module, linkedtext, linkedurl) {
        this.dispatchEvent(new CustomEvent('datalayereventmodule', {

            detail: {
                data_design_category: category,
                data_design_action: action,
                data_design_label: label,
                data_design_module: module,
                page_type: 'all resources',
                page_purpose: 'all resources',
                page_audience: 'payor',
                page_marketname: 'united_states',
                page_region: 'us',
                page_contentclassification: 'non-commercial',
                link_text: linkedtext,
                link_url: linkedurl,
                content_count: '',
                content_saved: '',
                content_appointments: '',
                content_requests: '',
                content_name: '',
                page_localproductname: '',
                sfmc_id: USER_ID,
                sfmc_audience: this.contactrole,
                page_url: location.href,
                page_title: 'all resources',

            },
            bubbles: true,
            composed: true
        }));
    }

    //Google Analytics Event
    fireOnLoadEvent() {
        console.log('EVENT TRIGGERED');
        this.dispatchEvent(new CustomEvent('fireOnLoadEvent', {
            detail: {
                data_design_category: '',
                data_design_action: '',
                data_design_label: '',
                data_design_module: '',
                page_type: 'all resources',
                page_purpose: 'all resources',
                page_audience: 'payor',
                page_marketname: 'united_states',
                page_region: 'us',
                page_contentclassification: 'non-commercial',
                link_text: 'Home',
                link_url: '/merckmhee',
                content_saved: '',
                content_appointments: '',
                content_requests: '',
                content_name: '',
                page_localproductname: '',
                content_count: '',
                sfmc_id: USER_ID,
                sfmc_audience: this.contactrole,
                page_url: location.href,
                page_title: 'all resources',
            },
            bubbles: true,
            composed: true
        }));
    } //  

    
}