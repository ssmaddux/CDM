public class CDM_LeadEmailService {

    public static void sendWelcomeEmail(Lead lead, String calendlyUrl, String fromAddress) {
        String firstName = String.isBlank(lead.FirstName) ? 'there' : lead.FirstName;
        String projectNote = String.isBlank(lead.Description)
            ? 'your project'
            : '"' + lead.Description.left(100) + '"';

        String subject = 'Thanks for reaching out to CDM Coatings!';
        String body = buildEmailBody(firstName, projectNote, calendlyUrl);

        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        email.setToAddresses(new List<String>{ lead.Email });
        email.setReplyTo(fromAddress);
        email.setSenderDisplayName('CDM Coatings');
        email.setSubject(subject);
        email.setHtmlBody(body);
        email.setSaveAsActivity(true);
        email.setTargetObjectId(lead.Id);

        Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ email });
    }

    private static String buildEmailBody(String firstName, String projectNote, String calendlyUrl) {
        return '<p>Hi ' + firstName + ',</p>'
            + '<p>Thank you for contacting CDM Coatings! We received your inquiry about '
            + projectNote + ' and we\'re excited to help.</p>'
            + '<p>To make sure we give you the most accurate quote, could you share a couple quick details?</p>'
            + '<ol>'
            + '<li><strong>Approximate square footage</strong> of the area?</li>'
            + '<li><strong>Current surface condition</strong> — any cracks, stains, or previous coating?</li>'
            + '</ol>'
            + '<p>When you\'re ready to talk through the project, you can book a free consultation here:<br/>'
            + '<a href="' + calendlyUrl + '">Schedule a Call with CDM Coatings</a></p>'
            + '<p>We look forward to transforming your space!</p>'
            + '<p>— The CDM Coatings Team</p>';
    }
}
