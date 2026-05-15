global class CDM_InboundLeadEmailHandler implements Messaging.InboundEmailHandler {

    global Messaging.InboundEmailResult handleInboundEmail(
        Messaging.InboundEmail email,
        Messaging.InboundEnvelope envelope
    ) {
        Messaging.InboundEmailResult result = new Messaging.InboundEmailResult();

        try {
            String body = email.plainTextBody != null ? email.plainTextBody : '';
            String subject = email.subject != null ? email.subject : '';
            String fromAddress = envelope.fromAddress;
            String fromName = email.fromName != null ? email.fromName : '';

            Lead lead = new Lead();
            lead.LeadSource = 'Email';

            parseName(lead, fromName);
            lead.Email = fromAddress;
            lead.Company = deriveCompany(fromName, fromAddress);

            String fullText = subject + '\n' + body;
            parsePhone(lead, fullText);
            parseAddress(lead, fullText);
            parseProjectDescription(lead, subject, body);

            insert lead;

        } catch (Exception e) {
            result.success = false;
            result.message = e.getMessage();
            return result;
        }

        result.success = true;
        return result;
    }

    private static String deriveCompany(String fromName, String fromAddress) {
        if (String.isNotBlank(fromName)) return fromName.trim();
        if (String.isNotBlank(fromAddress) && fromAddress.contains('@')) {
            String domain = fromAddress.split('@')[1];
            return domain.split('\\.')[0];
        }
        return 'Inbound Lead';
    }

    private static void parseName(Lead lead, String fromName) {
        if (String.isBlank(fromName)) {
            lead.LastName = 'Unknown';
            return;
        }
        List<String> parts = fromName.trim().split('\\s+');
        if (parts.size() >= 2) {
            lead.FirstName = parts[0];
            List<String> lastParts = new List<String>();
            for (Integer i = 1; i < parts.size(); i++) {
                lastParts.add(parts[i]);
            }
            lead.LastName = String.join(lastParts, ' ');
        } else {
            lead.LastName = fromName.trim();
        }
    }

    private static void parsePhone(Lead lead, String text) {
        Pattern phonePattern = Pattern.compile(
            '(?:phone|cell|mobile|tel|call)?[:\\s]*\\+?1?[\\s.-]?\\(?([0-9]{3})\\)?[\\s.-]?([0-9]{3})[\\s.-]?([0-9]{4})'
        );
        Matcher m = phonePattern.matcher(text);
        if (m.find()) {
            lead.Phone = '(' + m.group(1) + ') ' + m.group(2) + '-' + m.group(3);
        }
    }

    private static void parseAddress(Lead lead, String text) {
        // Look for labeled address line first
        Pattern labeledPattern = Pattern.compile(
            '(?i)(?:address|location|property)[:\\s]+([^\\n]{10,80})'
        );
        Matcher m = labeledPattern.matcher(text);
        if (m.find()) {
            lead.Street = m.group(1).trim();
            return;
        }

        // Fallback: look for a street number pattern
        Pattern streetPattern = Pattern.compile(
            '(?m)^\\s*\\d+\\s+[A-Za-z][^\\n]{5,60}$'
        );
        m = streetPattern.matcher(text);
        if (m.find()) {
            lead.Street = m.group(0).trim();
        }
    }

    private static void parseProjectDescription(Lead lead, String subject, String body) {
        // Use subject as the primary project description hint
        String description = '';

        if (String.isNotBlank(subject)) {
            description = subject.trim();
        }

        // Look for labeled project field in body
        Pattern projectPattern = Pattern.compile(
            '(?i)(?:project|job|work|service|request)[:\\s]+([^\\n]{3,200})'
        );
        Matcher m = projectPattern.matcher(body);
        if (m.find()) {
            description = m.group(1).trim();
        } else if (String.isNotBlank(body)) {
            // Use first meaningful line of the body
            for (String line : body.split('\\n')) {
                line = line.trim();
                if (line.length() > 5 && !line.contains('@') && !line.startsWith('http')) {
                    if (String.isBlank(description)) {
                        description = line;
                    }
                    break;
                }
            }
        }

        // Store full body so confirmation links (e.g. Gmail forwarding) are always retrievable
        String fullBody = String.isNotBlank(body) ? body : subject;
        lead.Description = fullBody.left(32000);
    }
}
