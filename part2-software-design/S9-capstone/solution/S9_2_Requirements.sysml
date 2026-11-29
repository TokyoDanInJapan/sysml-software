package ParcelHubCapstoneSolutionRequirements {
    doc
    /* Reference solution for the capstone, step 2: the requirements.
     * "Between 2 and 8 degrees Celsius" is two requirements, so that each limit
     * can pass or fail on its own.
     */

    private import ParcelHubRequirements::Templates::*;
    private import ParcelHubCapstoneSolutionContext::*;

    requirement def MinimumTemperature {
        doc /* The value of {measured} must be at least {limit}. */
        attribute measured :> ISQ::thermodynamicTemperature;
        attribute limit :> ISQ::thermodynamicTemperature;
        require constraint { measured >= limit }
    }

    requirement def MaximumTemperature {
        doc /* The value of {measured} must not be more than {limit}. */
        attribute measured :> ISQ::thermodynamicTemperature;
        attribute limit :> ISQ::thermodynamicTemperature;
        require constraint { measured <= limit }
    }

    requirement def <'SN-06'> SafeChilledFood {
        doc /* A grocery chain wants chilled food to stay safe until the recipient collects it, and wants to know when it is not. */
        subject hub : ChilledParcelHubSystem;
        stakeholder chain : GroceryChain;
    }

    requirement def <'SR-09'> LowestTemperature specializes MinimumTemperature {
        doc /* The system shall keep a chilled compartment at 2 degrees Celsius or above. */
        subject hub : ChilledParcelHubSystem;
        attribute :>> measured = hub.coldestTemperature;
        attribute :>> limit = 275.15 [SI::K];
    }

    requirement def <'SR-10'> HighestTemperature specializes MaximumTemperature {
        doc /* The system shall keep a chilled compartment at 8 degrees Celsius or below. */
        subject hub : ChilledParcelHubSystem;
        attribute :>> measured = hub.warmestTemperature;
        attribute :>> limit = 281.15 [SI::K];
    }

    requirement def <'SR-11'> UnsafeParcelRefused specializes MaximumDuration {
        doc /* The system shall refuse the pickup code of a chilled parcel that has been outside the temperature range for 15 minutes. */
        subject hub : ChilledParcelHubSystem;
        attribute :>> measured = hub.unsafeAfter;
        attribute :>> limit = 15 [SI::minute];
    }

    requirement def <'SR-12'> UnsafeParcelAlert specializes MaximumDuration {
        doc
        /* The system shall alert the grocery chain within 5 minutes after a parcel becomes
         * unsafe, if the locker is online, and otherwise within 5 minutes after it is online again.
         */
        subject hub : ChilledParcelHubSystem;
        attribute :>> measured = hub.unsafeAlertDelay;
        attribute :>> limit = 5 [SI::minute];
    }

    requirement def <'SR-13'> ChilledCompartmentOnly {
        doc /* The system shall reserve a refrigerated compartment for a chilled booking, or reject the booking. */
        subject hub : ChilledParcelHubSystem;
        require constraint {
            language "English"
            /* An accepted chilled booking names a compartment that has a cooling unit. */
        }
    }

    dependency sr09FromSn06 from LowestTemperature to SafeChilledFood;
    dependency sr10FromSn06 from HighestTemperature to SafeChilledFood;
    dependency sr11FromSn06 from UnsafeParcelRefused to SafeChilledFood;
    dependency sr12FromSn06 from UnsafeParcelAlert to SafeChilledFood;
    dependency sr13FromSn06 from ChilledCompartmentOnly to SafeChilledFood;
}
