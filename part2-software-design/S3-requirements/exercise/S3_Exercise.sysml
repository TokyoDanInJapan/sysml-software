package ParcelHubS3_Exercise {
    doc /* Exercise for module S3. Add a booking response-time requirement. */

    private import ParcelHubContext::*;
    private import ParcelHubRequirements::Templates::*;

    part def ParcelHubSystemV2 specializes ParcelHubSystem {
        // TODO 2: Add the attribute bookingResponseTime as an ISQ::duration.
    }

    // TODO 1: Add the stakeholder need <'SN-05'> FastBooking.

    // TODO 3: Add <'SR-08'> BookingResponseTime. Specialise MaximumDuration
    //         and set the limit to 0.5 seconds.

    // TODO 4: Add a dependency from SR-08 to SN-05.
}
