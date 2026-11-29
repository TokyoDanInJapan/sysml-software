package ParcelHubCapstoneSolutionContext {
    doc
    /* Reference solution for the capstone, step 1: the context.
     * This is one design among many. Read it after you hand in your own.
     */

    private import ParcelHubContext::*;
    private import ParcelHubCapstoneSolutionInterfaces::Ports::*;
    private import ParcelHubCapstoneSolutionInterfaces::Interfaces::*;

    part def GroceryChain {
        doc /* The order system of a grocery chain that delivers chilled food to lockers. */
        port bookingClient : ~ChilledCarrierApi;
        port alerts : ~ColdChainAlertPort;
    }

    part def ChilledParcelHubSystem specializes ParcelHubSystem {
        doc
        /* The black box with chilled compartments. 273.15 K is 0 degrees Celsius.
         * A measured time starts when the temperature leaves the range.
         */
        port :>> carrierApi : ChilledCarrierApi;
        port coldChainAlerts : ColdChainAlertPort;

        attribute coldestTemperature :> ISQ::thermodynamicTemperature;
        attribute warmestTemperature :> ISQ::thermodynamicTemperature;
        attribute unsafeAfter :> ISQ::duration;
        attribute unsafeAlertDelay :> ISQ::duration;
    }

    use case def DeliverChilledFood {
        doc /* A grocery chain sends chilled food to a recipient through a locker. */
        subject hub : ChilledParcelHubSystem;
        actor chain : GroceryChain;
        actor courier : Courier;
        objective {
            doc /* The food is in a chilled compartment, between 2 and 8 degrees Celsius until the recipient collects it. */
        }

        action bookChilledCompartment;
        include use case deliver : DeliverParcel {
            actor :>> courier = DeliverChilledFood::courier;
        }

        first start then bookChilledCompartment;
        first bookChilledCompartment then deliver;
        first deliver then done;
    }

    use case def HandleUnsafeFood {
        doc /* The food was outside the range for too long, so nobody may collect it. */
        subject hub : ChilledParcelHubSystem;
        actor chain : GroceryChain;
        actor courier : Courier;
        objective {
            doc /* The grocery chain knows, the locker refuses the code, and the courier has removed the food. */
        }
    }

    part chilledContext {
        part parcelHub : ChilledParcelHubSystem;
        part groceryChains : GroceryChain [1..*];

        interface : ChilledCarrierApiInterface
            connect groceryChains.bookingClient to parcelHub.carrierApi;
        interface : ColdChainAlertInterface
            connect parcelHub.coldChainAlerts to groceryChains.alerts;

        use case deliverChilled : DeliverChilledFood {
            subject :>> hub = parcelHub;
        }
        use case handleUnsafe : HandleUnsafeFood {
            subject :>> hub = parcelHub;
        }
    }
}
