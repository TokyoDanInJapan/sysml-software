package SWF4_Exercise_Challenge {
    private import ScalarValues::*;
    private import ISQ::*;
    private import SI::*;

    metadata def SoftwareComponent {
        attribute owningTeam : String;
        attribute implementationLanguage : String;
    }

    // TODO 1: Define an enumeration "Role" with the literals
    //         "customer", "support" and "administrator".

    // TODO 2: Define an attribute def "SessionToken" with:
    //         - "tokenText" : String
    //         - "role" : Role
    //         - "lifetime", a duration quantity

    part def LoginService {
        // TODO 3: Annotate LoginService with SoftwareComponent metadata.
        //         The owning team is "Identity" and the language is "Go".

        // TODO 4: Add a doc comment in English (locale "en_GB") and in
        //         one other language of your choice.

        // TODO 5: Add an attribute "sessionTimeout" with the default 15 minutes.
        //         Add a named comment about it that explains the choice.

        // TODO 6: Add an attribute "currentToken" of type SessionToken [0..1].
    }
}
