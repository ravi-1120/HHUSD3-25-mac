public class VOD_DEMO_CONTROLLER {

    public VOD_DEMO_CONTROLLER(ApexPages.StandardController controller) {
    }

    public VOD_DEMO_CONTROLLER() {
    }
    
    public String getExtraParams() {
		return '';
    }
    
	public static String getTitle() {
		return 'Veeva CRM Online';
	}
    
    public static String getVodUrl () {
        return VOD_Common.VOD_URL;
    }
}