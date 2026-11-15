package ParcelHubS2_Solution {
    doc /* Solution for the module S2 exercise. */

    private import ParcelHubContext::*;

    use case def CancelBooking {
        doc /* A carrier system cancels a booking before the courier deposits the parcel. */
        subject hub : ParcelHubSystem;
        actor carrier : CarrierSystem;
        objective {
            doc /* The compartment is available again and no pickup code exists for the booking. */
        }

        action requestCancellation;
        action releaseCompartment;
        action confirmCancellation;

        first start then requestCancellation;
        first requestCancellation then releaseCompartment;
        first releaseCompartment then confirmCancellation;
        first confirmCancellation then done;
    }

    part def BuildingManager {
        doc /* A person who manages a building that hosts ParcelHub lockers. */
    }

    use case def ViewLockerStatus {
        doc /* A building manager checks how full the lockers in the building are. */
        subject hub : ParcelHubSystem;
        actor manager : BuildingManager;
        objective {
            doc /* The manager knows the number of free and occupied compartments in each locker. */
        }
    }

    part extendedContext {
        part parcelHub : ParcelHubSystem;
        part carrierSystems : CarrierSystem [1..*];
        part buildingManagers : BuildingManager [*];

        connect carrierSystems.bookingClient to parcelHub.carrierApi;
        connect buildingManagers to parcelHub;

        use case cancel : CancelBooking {
            subject :>> hub = parcelHub;
        }
        use case viewStatus : ViewLockerStatus {
            subject :>> hub = parcelHub;
        }
    }
}
