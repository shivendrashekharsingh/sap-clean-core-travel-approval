import com.sap.gateway.ip.core.customdev.util.Message
import groovy.json.JsonOutput
import groovy.json.JsonSlurper

// Run after a splitter has supplied one RAP request object as JSON.
def Message processData(Message message) {
    def record = new JsonSlurper().parseText(message.getBody(String))
    if (!(record instanceof Map) || record.Status != 'A') {
        throw new IllegalArgumentException('Expected one approved request')
    }
    def required = ['RequestUUID', 'TravelerRef', 'StartDate', 'EndDate']
    if (required.any { !record[it] }) {
        throw new IllegalArgumentException('Missing required request fields')
    }
    def outbound = [
        requestId: record.RequestUUID.toString().toLowerCase(Locale.ROOT),
        travelerRef: record.TravelerRef,
        startDate: record.StartDate,
        endDate: record.EndDate,
        status: 'APPROVED'
    ]
    message.setBody(JsonOutput.toJson(outbound))
    message.setHeader('Content-Type', 'application/json')
    return message
}
