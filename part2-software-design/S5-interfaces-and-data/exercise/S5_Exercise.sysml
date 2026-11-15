package ParcelHubS5_Exercise {
    doc /* Exercise for module S5. Add booking cancellation to the Carrier API. */

    private import ScalarValues::*;
    private import ParcelHubFoundation::*;
    private import ParcelHubInterfaces::Messages::*;
    private import ParcelHubInterfaces::Ports::*;

    // TODO 1: Add item def CancellationRequest with attribute bookingId : String.
    //         Add item def CancellationResponse with bookingId : String and cancelled : Boolean.

    // TODO 2: Add port def CarrierApiV2 that specializes CarrierApi.
    //         Write the directions from the provider side.

    // TODO 3: Add interface def CarrierApiV2Interface with ends client : ~CarrierApiV2
    //         and provider : CarrierApiV2, and the four flows.

    // TODO 4: Add the Protocol metadata to the interface definition.
}
