public class CDM_TwilioSMSService {

    private static final String TWILIO_API_BASE = 'https://api.twilio.com/2010-04-01/Accounts/';

    public static void sendSMS(String toPhone, String messageBody, String accountSid, String authToken, String fromNumber) {
        String cleanPhone = normalizePhone(toPhone);
        if (String.isBlank(cleanPhone)) {
            return;
        }

        String endpoint = TWILIO_API_BASE + accountSid + '/Messages.json';
        String body = 'To=' + EncodingUtil.urlEncode(cleanPhone, 'UTF-8')
            + '&From=' + EncodingUtil.urlEncode(fromNumber, 'UTF-8')
            + '&Body=' + EncodingUtil.urlEncode(messageBody, 'UTF-8');

        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        req.setHeader('Authorization', 'Basic ' + EncodingUtil.base64Encode(
            Blob.valueOf(accountSid + ':' + authToken)
        ));
        req.setBody(body);

        Http http = new Http();
        HttpResponse res = http.send(req);

        if (res.getStatusCode() != 201) {
            throw new CDM_TwilioSMSService.TwilioException(
                'Twilio SMS failed. Status: ' + res.getStatusCode() + ' Body: ' + res.getBody()
            );
        }
    }

    public static String buildSMSMessage(String firstName, String calendlyUrl) {
        String name = String.isBlank(firstName) ? 'there' : firstName;
        return 'Hi ' + name + '! This is CDM Coatings. Thanks for reaching out — we\'d love to help with your project. '
            + 'Reply with your sq footage + surface type, or book a free call here: ' + calendlyUrl;
    }

    private static String normalizePhone(String phone) {
        if (String.isBlank(phone)) return null;
        String digits = phone.replaceAll('[^0-9]', '');
        if (digits.length() == 10) return '+1' + digits;
        if (digits.length() == 11 && digits.startsWith('1')) return '+' + digits;
        return null;
    }

    public class TwilioException extends Exception {}
}
