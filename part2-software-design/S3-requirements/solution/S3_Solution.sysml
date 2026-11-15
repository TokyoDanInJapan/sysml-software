package ParcelHubS3_Solution {
    doc /* Solution for the module S3 exercise. */

    private import ParcelHubContext::*;
    private import ParcelHubRequirements::Templates::*;

    part def ParcelHubSystemV2 specializes ParcelHubSystem {
        attribute bookingResponseTime :> ISQ::duration;
    }

    requirement def <'SN-05'> FastBooking {
        doc /* Carriers want the booking API to answer quickly, so that drivers do not wait at the depot. */
        subject hub : ParcelHubSystemV2;
        stakeholder carrier : CarrierSystem;
    }

    requirement def <'SR-08'> BookingResponseTime specializes MaximumDuration {
        doc /* The Carrier API shall respond to a booking request within 500 milliseconds. */
        subject hub : ParcelHubSystemV2;
        attribute :>> measured = hub.bookingResponseTime;
        attribute :>> limit = 0.5 [SI::s];
    }

    dependency sr08FromSn05 from BookingResponseTime to FastBooking;
}
