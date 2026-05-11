/**
 * SendWhatsAppConfirmationAction
 * ─────────────────────────────────────────────────────────────────────────────
 * Apex action that constructs and sends a WhatsApp booking confirmation message.
 * Handles variable interpolation and sends via TwilioSMSService.
 */
public without sharing class SendWhatsAppConfirmationAction {

    @InvocableMethod(
        label='Send WhatsApp Booking Confirmation'
        description='Sends a WhatsApp booking confirmation with all test drive details'
    )
    public static List<ConfirmationResponse> sendConfirmation(List<ConfirmationRequest> requests) {
        List<ConfirmationResponse> responses = new List<ConfirmationResponse>();
        
        for (ConfirmationRequest req : requests) {
            ConfirmationResponse resp = new ConfirmationResponse();
            
            try {
                if (String.isBlank(req.toPhone)) {
                    resp.success = false;
                    resp.message = 'Phone number is required';
                    responses.add(resp);
                    continue;
                }
                
                // Construct the WhatsApp message with all booking details
                String messageBody = constructConfirmationMessage(
                    req.model,
                    req.testDriveDate,
                    req.timeSlot,
                    req.dealerName,
                    req.serviceRepName,
                    req.serviceRepPhone
                );
                
                // Send via TwilioSMSService
                TwilioSMSService.sendMessage(req.toPhone, messageBody, 'WhatsApp');
                
                resp.success = true;
                resp.message = 'WhatsApp confirmation sent successfully to ' + req.toPhone;
                resp.messageBody = messageBody;
            } catch (Exception e) {
                resp.success = false;
                resp.message = 'Error sending WhatsApp: ' + e.getMessage();
                System.debug('SendWhatsAppConfirmationAction error: ' + e.getMessage());
            }
            
            responses.add(resp);
        }
        
        return responses;
    }
    
    /**
     * Constructs the WhatsApp confirmation message with booking details
     */
    private static String constructConfirmationMessage(
        String model,
        String testDriveDate,
        String timeSlot,
        String dealerName,
        String serviceRepName,
        String serviceRepPhone
    ) {
        String message = '🎉 Your Electra test drive is confirmed! 🚗⚡\n\n';
        message += 'Model: ' + (String.isNotBlank(model) ? model : 'N/A') + '\n';
        message += 'Date: ' + (String.isNotBlank(testDriveDate) ? testDriveDate : 'N/A') + '\n';
        message += 'Time: ' + (String.isNotBlank(timeSlot) ? timeSlot : 'N/A') + '\n';
        message += 'Showroom: ' + (String.isNotBlank(dealerName) ? dealerName : 'N/A') + '\n\n';
        message += 'Your guide: ' + (String.isNotBlank(serviceRepName) ? serviceRepName : 'N/A') + '\n';
        message += 'Contact: ' + (String.isNotBlank(serviceRepPhone) ? serviceRepPhone : 'N/A') + '\n\n';
        message += 'We can\'t wait to see you there! 💨';
        
        return message;
    }
    
    public class ConfirmationRequest {
        @InvocableVariable(label='To Phone' required=true
            description='Recipient phone number e.g. +919513215412 or 9513215412')
        public String toPhone;
        
        @InvocableVariable(label='Model' required=true
            description='Vehicle model e.g. Electra Apex')
        public String model;
        
        @InvocableVariable(label='Test Drive Date' required=true
            description='Date in YYYY-MM-DD format')
        public String testDriveDate;
        
        @InvocableVariable(label='Time Slot' required=true
            description='Time slot e.g. 10:00 - 11:00')
        public String timeSlot;
        
        @InvocableVariable(label='Dealer Name' required=true
            description='Name of the showroom/dealer')
        public String dealerName;
        
        @InvocableVariable(label='Service Rep Name' required=false
            description='Name of the assigned service representative')
        public String serviceRepName;
        
        @InvocableVariable(label='Service Rep Phone' required=false
            description='Phone number of the service representative')
        public String serviceRepPhone;
    }
    
    public class ConfirmationResponse {
        @InvocableVariable(label='Success')
        public Boolean success;
        
        @InvocableVariable(label='Message')
        public String message;
        
        @InvocableVariable(label='Message Body')
        public String messageBody;
    }
}
