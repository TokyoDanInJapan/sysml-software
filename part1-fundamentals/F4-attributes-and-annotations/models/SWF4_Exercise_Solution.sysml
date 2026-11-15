package SWF4_Exercise_Solution {
    private import ScalarValues::*;
    private import ISQ::*;
    private import SI::*;

    metadata def SoftwareComponent {
        attribute owningTeam : String;
        attribute implementationLanguage : String;
    }

    enum def Role {
        enum customer;
        enum support;
        enum administrator;
    }

    attribute def SessionToken {
        attribute tokenText : String;
        attribute role : Role;
        attribute lifetime :> ISQ::duration;
    }

    part def LoginService {
        @SoftwareComponent {
            owningTeam = "Identity";
            implementationLanguage = "Go";
        }

        doc locale "en_GB"
        /* Checks user credentials and issues session tokens. */

        doc docFr locale "fr_FR"
        /* Vérifie les identifiants et émet des jetons de session. */

        comment timeoutRationale about sessionTimeout
        /* 15 minutes follows the company security policy for idle sessions. */

        attribute sessionTimeout :> ISQ::duration default 15 [SI::minute];
        attribute currentToken : SessionToken [0..1];
    }
}
