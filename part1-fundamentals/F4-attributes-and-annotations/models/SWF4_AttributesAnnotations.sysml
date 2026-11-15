package SWF4_AttributesAnnotations {
    private import ScalarValues::*;
    private import ISQ::*;
    private import SI::*;

    // ------------------------------------------------------------------
    // User-defined metadata: a software "stereotype" with properties
    // ------------------------------------------------------------------
    metadata def SoftwareComponent {
        attribute owningTeam : String;
        attribute implementationLanguage : String;
    }

    // ------------------------------------------------------------------
    // Enumerations
    // ------------------------------------------------------------------
    enum def Currency {
        enum EUR;
        enum GBP;
        enum USD;
    }

    enum def PaymentStatus {
        enum pending;
        enum authorised;
        enum declined;
    }

    // ------------------------------------------------------------------
    // Attribute definitions: value types, similar to data transfer objects
    // ------------------------------------------------------------------
    attribute def Money {
        attribute amount : Real;
        attribute currency : Currency;
    }

    attribute def RetryPolicy {
        attribute maxAttempts : Integer;
        attribute backoff :> ISQ::duration;
    }

    // ------------------------------------------------------------------
    // A component with quantities, documentation, comments and metadata
    // ------------------------------------------------------------------
    part def PaymentGateway {
        @SoftwareComponent {
            owningTeam = "Payments";
            implementationLanguage = "Kotlin";
        }

        doc locale "en_GB"
        /* Sends card payments to the external payment provider
         * and returns the result to the checkout service.
         */

        doc docDe locale "de_DE"
        /* Sendet Kartenzahlungen an den externen Zahlungsanbieter. */

        comment timeoutNote about timeout
        /* Keep the timeout short, so that a slow provider does not block checkout. */

        // Quantities with units from the ISQ and SI libraries
        attribute timeout :> ISQ::duration default 2 [s];
        attribute retry : RetryPolicy default new RetryPolicy(3, 0.5 [s]);
        attribute dailyLimit : Money default new Money(10000.0, Currency::EUR);
        attribute status : PaymentStatus := PaymentStatus::pending;

        // A textual representation embeds code in another language.
        action authorise {
            language "python"
            /* response = provider.authorise(card, amount, timeout=2.0) */
        }
    }

    // ------------------------------------------------------------------
    // An embedded device with physical quantities
    // ------------------------------------------------------------------
    part def CardTerminal {
        @SoftwareComponent {
            owningTeam = "Devices";
            implementationLanguage = "C";
        }

        attribute pollPeriod :> ISQ::duration default 0.1 [s];
        attribute supplyPower :> ISQ::power default 4 [W];
        constant attribute firmwareVersion : String default "1.0.0";
    }
}
