package ParcelHubS2_Exercise {
    doc
    /* Exercise for module S2. Extend the ParcelHub context.
     * The types below come from the case study model.
     */

    private import ParcelHubContext::*;

    // TODO 1: Add a use case definition CancelBooking.
    //         The subject is a ParcelHubSystem and the actor is a CarrierSystem.
    //         Write an objective that states the result of a successful cancellation.

    // TODO 2: Add a part definition BuildingManager and a use case
    //         definition ViewLockerStatus for that actor.

    part extendedContext {
        part parcelHub : ParcelHubSystem;
        part carrierSystems : CarrierSystem [1..*];

        // TODO 3: Add the building managers and use cases from TODO 1 and TODO 2.
    }
}
