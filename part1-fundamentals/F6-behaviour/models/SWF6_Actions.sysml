package SWF6_Actions {
    private import ScalarValues::*;

    item def Order {
        attribute orderId : String;
    }
    item def Receipt;

    // ------------------------------------------------------------------
    // Action definitions with parameters: like function signatures
    // ------------------------------------------------------------------
    action def ValidateOrder {
        in item order : Order;
        out attribute accepted : Boolean;
    }
    action def ReserveStock {
        in item order : Order;
    }
    action def ChargeCard {
        in item order : Order;
        out item receipt : Receipt;
    }
    action def SendConfirmation {
        in item receipt : Receipt;
    }
    action def RejectOrder {
        in item order : Order;
    }

    // ------------------------------------------------------------------
    // Fork and join: reserve stock and charge the card in parallel
    // ------------------------------------------------------------------
    action def FulfilOrder {
        in item orderToFulfil : Order;

        first start;
        then fork;
            then reserve;
            then charge;

        action reserve : ReserveStock {
            in item redefines order = orderToFulfil;
        }
            then j;
        action charge : ChargeCard {
            in item redefines order = orderToFulfil;
        }
            then j;
        join j;

        then action confirm : SendConfirmation {
            in item redefines receipt = charge.receipt;
        }
    }

    // ------------------------------------------------------------------
    // Decision: fulfil a valid order, reject an invalid one
    // ------------------------------------------------------------------
    action def ProcessOrder {
        in item customerOrder : Order;

        first start;
        then action validate : ValidateOrder {
            in item redefines order = customerOrder;
        }
        then if validate.accepted {
            action fulfil : FulfilOrder {
                in item redefines orderToFulfil = customerOrder;
            }
        } else {
            action reject : RejectOrder {
                in item redefines order = customerOrder;
            }
        }
        then action recordAudit;
    }

    // ------------------------------------------------------------------
    // Loop and assignment: a nightly batch job
    // ------------------------------------------------------------------
    action def NightlyInvoiceRun {
        in item orders : Order [*];

        first start;
        then for o in orders {
            ref item lastReceipt : Receipt;
            action charge : ChargeCard {
                in item redefines order = o;
            }
            then assign lastReceipt := charge.receipt;
        }
        then action sendSummary;
    }
}
