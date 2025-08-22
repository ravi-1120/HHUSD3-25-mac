import { LightningElement, track } from 'lwc';
import USER_ID from '@salesforce/user/Id';
import { NavigationMixin } from 'lightning/navigation';

//Apex Class
import getDownloadHistory from '@salesforce/apex/MSD_CORE_HEQ_DownloadHistory.getDownloadHistory';
import saveDownloadHistory from '@salesforce/apex/MSD_CORE_HEQ_DownloadHistory.saveDownloadHistory';
import customerProfileName from '@salesforce/label/c.MSD_CORE_HEQ_CustomerProfile';
import getUserProfileName from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.getUserProfileName';

//Custom Labels
import recordsperpage from '@salesforce/label/c.MSD_CORE_HEQ_AllResourceRecordPerPage';
import recordperpageoption from '@salesforce/label/c.MSD_CORE_HEQ_AllResourcerecordsPerPageOptions';
import thumbURL from '@salesforce/label/c.MSD_CORE_HEQ_SandboxURL';
import noImage from '@salesforce/resourceUrl/MSD_CORE_HEQ_No_Image';
import sitepath from '@salesforce/label/c.MSD_CORE_HEQ_SitePath_For_Download';
import home from '@salesforce/label/c.MSD_CORE_HEQ_Home';
import downloadHistory from '@salesforce/label/c.MSD_CORE_HEQ_Download_history';
import resourceName from '@salesforce/label/c.MSD_CORE_HEQ_Resource_name';
import collection from '@salesforce/label/c.MSD_CORE_HEQ_Collection';
import dateDownload from '@salesforce/label/c.MSD_CORE_HEQ_Date_downloaded';
import downloadDate from '@salesforce/label/c.MSD_CORE_HEQ_Download_date';
import download from '@salesforce/label/c.MSD_CORE_HEQ_Download';
import NoDownload from '@salesforce/label/c.MSD_CORE_HEQ_No_Download';
import NoResource from '@salesforce/label/c.MSD_CORE_HEQ_Resource_no_longer_available';

export default class MSD_CORE_HEQ_DownloadHistory extends NavigationMixin(LightningElement) {

    @track displayedData = undefined;
    @track showPopup = false;
    @track showSpinner = false;
    @track sortDirection = "asc";
    @track showPagination1 = true;
    @track profileName;

    // Pagination
    @track isPagination = false;
    @track totalRecords = 0;
    @track totalPages = 1;
    @track currentPage = 1;
    @track recordsPerPage = recordsperpage;
    @track recordsPerPageOptions = [];
    @track allRecords = [];
    @track showDownloadButton = true;

    label = {
        home,
        downloadHistory,
        resourceName,
        collection,
        dateDownload,
        downloadDate,
        download,
        NoDownload,
        NoResource
    }
    /**
         * Lifecycle hook that fires when component is inserted into the DOM
         * Initializes download history, user data, pagination options, and zoom level check
         */

    connectedCallback() {
        this.getDownloadHistory();
        this.getUserData();
        this.recordsPerPageOptions = recordperpageoption.split(',').map(option => parseInt(option.trim()));

        this.checkZoomLevel();

    }
    /**
        * Lifecycle hook that fires when component is removed from the DOM
        * Removes the resize event listener to prevent memory leaks
        */

    disconnectedCallback() {
        window.removeEventListener('resize', this.checkZoomLevel.bind(this));
    }

    /**
     * Lifecycle hook that fires after component rendering
     * Ensures displayedData is properly initialized or undefined
     */
    renderedCallback() {
        this.displayedData = this.displayedData?.length ? this.displayedData : undefined;
        console.log('this.displayedData------>' + JSON.stringify(this.displayedData));
    }

    /**
         * Monitors and adjusts UI based on browser zoom level and device orientation
         * Disables download button if zoom level is outside 75-120% range or in portrait mode
         */

    checkZoomLevel() {
        const zoomLevel = Math.round((window.innerWidth / document.documentElement.clientWidth) * 100);

        console.log('Calculated Zoom Level:', zoomLevel);

        if (zoomLevel < 75 || zoomLevel > 120) {
            this.showDownloadButton = false;
            window.addEventListener('resize', this.checkZoomLevel.bind(this));
        } else {
            this.showDownloadButton = true;
            window.addEventListener('resize', this.checkZoomLevel.bind(this));
        }
        console.log('showDownloadButton:', this.showDownloadButton);

        const isPortrait = window.innerWidth >= 768 && window.innerWidth <= 1024 && window.innerHeight > window.innerWidth;
        if (isPortrait) {
            console.log("Portrait Mode Detected");
            this.showDownloadButton = false;
        }

    }
    /**
         * Fetches download history for the current user
         * Processes the response to include thumbnail URLs and download links
         * Updates pagination state based on retrieved data
         */

    getDownloadHistory() {
        this.showSpinner = true;
        console.log('getDownloadHistory Called');
        getDownloadHistory({ userId: USER_ID })
            .then((result) => {
                if (result && result.length > 0) {
                    this.allRecords = result;
                    let updatedURL = this.getThumbnailURL('THUMB');
                    this.allRecords = result.map(item => ({
                        ...item,
                        ThumbnailUrl: item.resourceId ? `${updatedURL}${item.resourceId}` : noImage,
                        collectionName: item.collectionName || '',
                        DownloadURL: sitepath + '/sfc/servlet.shepherd/document/download/' + item.documentId + '?operationContext=S1',
                    })).sort((a, b) => new Date(b.downloadedDate) - new Date(a.downloadedDate));
                    console.log('this.allRecords------>' + JSON.stringify(this.allRecords));
                    this.totalRecords = this.allRecords.length;
                    console.log('this.totalRecords----->' + JSON.stringify(this.totalRecords));
                    if (this.totalRecords > 0) {
                        this.isPagination = true;
                    }
                    this.totalPages = Math.ceil(this.allRecords.length / parseInt(this.recordsPerPage));
                    this.updatePagination();
                }
                console.log('Download History:', result);
                this.showSpinner = false;
            })
            .catch((error) => {
                console.error('Error in getDownloadHistory:', error);
            });

    }
    /**
         * Retrieves the user's profile name from the server
         * Updates the profileName property for authorization checks
         */


    getUserData() {
        getUserProfileName()
            .then(profileName => {
                this.profileName = profileName;
                console.log('Profile Name:', this.profileName);
            })
            .catch(error => console.error('Error getting profile name:', error));
    }
    /**
        * Records a download activity for tracking purposes
        * Updates download history after saving
        * @param {string} id - Resource ID of the downloaded item
        * @param {string} cid - Collection ID associated with the download
        */

    saveDownloadActivity(id, cid) {
        console.log('saveDownloadActivity Called');
        saveDownloadHistory({ resourceId: id, cid: cid })
            .then((result) => {
                console.log('saveDownloadHistory ', result);
                this.getDownloadHistory();
            })
            .catch((error) => {
                console.log('Error in saveDownloadActivity>>>', error);
            })
    }
    /**
         * Resets pagination variables to their default values
         * Used when needing to restart pagination
         */
    resetVariableValue() {
        this.totalRecords = 0;
        this.totalPages = 1;
        this.currentPage = 1;
    }

    // Pagination

    /**
    * Updates the paginated display of download history records
    * Synchronizes multiple pagination components if present
    */
    updatePagination() {
        const startIndex = (this.currentPage - 1) * parseInt(this.recordsPerPage);
        const endIndex = startIndex + parseInt(this.recordsPerPage);
        this.paginatedTopics = this.allRecords.slice(startIndex, endIndex);
        this.displayedData = (this.paginatedTopics.length > 0) ? this.paginatedTopics : this.displayedData;
        // Sync 2 Pagination Components
        let pagination = this.template.querySelectorAll('c-m-s-d_-c-o-r-e_-h-e-q_-pagination');
        for (let index = 0; index < pagination.length; index++) {
            pagination[index].updatecurrentpage(this.currentPage, this.totalRecords, this.totalPages);
        }
    }
    /**
         * Handles changes to the number of records displayed per page
         * Resets to first page and recalculates pagination
         * @param {Event} event - Custom event containing new records per page value
         */

    handlePageOptionChange(event) {
        this.currentPage = 1;
        this.recordsPerPage = event.detail.recordsPerPage;
        this.totalPages = Math.ceil(this.allRecords.length / parseInt(this.recordsPerPage));
        this.updatePagination();
    }
    /**
         * Handles page navigation events
         * Updates current page and recalculates pagination
         * @param {Event} event - Custom event containing new page information
         */

    handlePageChange(event) {
        this.currentPage = event.detail.currentPage;
        this.recordsPerPage = event.detail.recordsPerPage;
        this.totalPages = Math.ceil(this.allRecords.length / parseInt(this.recordsPerPage));
        this.updatePagination();
    }
    /**
        * Generates appropriate thumbnail URL based on file type
        * @param {string} fileType - Type of file (JPG, PNG, PDF, etc.)
        * @returns {string} Modified thumbnail URL for the specific file type
        */

    getThumbnailURL(fileType) {
        console.log('ThumbURL Return ' + fileType);
        let updatedThumbURL;

        switch (fileType.toUpperCase()) {
            case 'JPG':
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=ORIGINAL_Jpg');
                console.log('Updated ThumbURL for JPG:', updatedThumbURL);
                break;
            case 'PNG':
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=ORIGINAL_Png');
                console.log('Updated ThumbURL for PNG:', updatedThumbURL);
                break;
            case 'PDF':
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=SVGZ');
                break;
            default:
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=THUMB720BY480');
        }

        console.log('Updated ThumbURL:', updatedThumbURL);
        return updatedThumbURL;
    }
    /**
        * Handles file download requests
        * Validates user permissions and file status before initiating download
        * Records download activity for customer users
        * @param {Event} event - Click event containing download details
        */

    handleDownload(event) {
        this.showSpinner = true;
        event.preventDefault();
        const { link, title, isexpired, isactive, isapproved, hasaccess, cid, resid } = event.currentTarget.dataset;

        const isExpired = isexpired === 'true';
        const isActive = isactive === 'true';
        const isApproved = isapproved === 'true';
        const hasAccess = hasaccess === 'true';

        console.log('isExpired:', isExpired, 'isActive:', isActive, 'isApproved:', isApproved, hasAccess);

        if (!isExpired && isActive && isApproved && hasAccess) {
            console.log('this.profile###==>>', this.profileName);
            console.log('this.customerProfileName###==>>', customerProfileName);
            // if (this.profileName === customerProfileName) {
                this.saveDownloadActivity(resid, cid);
                // console.log('this.profile==>>', this.profileName);
            // } else {
            //     this.saveAEDownloadActivity(resid, cid);
            // }
            const anchor = document.createElement('a');
            anchor.href = link;
            anchor.target = '_self';
            anchor.download = title;
            document.body.appendChild(anchor);
            anchor.click();
            document.body.removeChild(anchor);
        } else {
            this.showPopup = true;
        }
        this.showSpinner = false;
    }
    /**
         * Getter for sort icon based on current sort direction
         * @returns {string} Lightning utility icon name for sort direction
         */

    get shareSortIcon() {
        return this.sortDirection === 'dsc' ? 'utility:arrowdown' : 'utility:arrowup';
    }
    /**
         * Sorts the displayed records based on download date
         * @param {string} order - Sort direction ('asc' or 'dsc')
         */

    sortRecords(order) {
        this.displayedData.sort((a, b) => {
            const dateA = new Date(a.downloadedDate);
            const dateB = new Date(b.downloadedDate);

            if (order === 'asc') {
                return dateB - dateA;
            } else if (order === 'dsc') {
                return dateA - dateB;
            } else {
                return 0;
            }
        });
    }
    /**
         * Toggles sort direction and triggers record sorting
         */


    handleSort() {
        this.sortDirection = (this.sortDirection == 'asc') ? 'dsc' : 'asc';
        this.sortRecords(this.sortDirection);
    }
    /**
         * Navigates to the home page using NavigationMixin
         */

    redirectToHome() {
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/home'
            }
        });
    }
    /**
        * Closes the confirmation popup modal
        */
    handleCloseConfirmModel() {
        this.showPopup = false;
    }
}