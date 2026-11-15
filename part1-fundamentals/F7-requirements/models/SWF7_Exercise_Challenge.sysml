package SWF7_Exercise_Challenge {
    private import ScalarValues::*;
    private import ISQ::*;
    private import SI::*;

    package Specification {
        part def ApiGateway;
    }

    package Templates {
        requirement def UpperLimit {
            doc
            /* The value of {actual} shall not be greater than {limit}. */
            attribute actual;
            attribute limit;
            require constraint {
                actual <= limit
            }
        }
    }

    package Design {
        part def ApiGateway specializes Specification::ApiGateway {
            attribute requestsPerSecondPerClient : Integer = 100;
            attribute upstreamTimeout :> ISQ::duration = 30 [s];

            // TODO 4: Add a satisfy relationship to the system requirement SR-2.
        }
    }

    package UserRequirements {
        // TODO 1: Define <'UR-2'> ProtectBackEnd with the subject
        //         Specification::ApiGateway and a doc comment:
        //         "The gateway shall protect the back-end services from overload."
    }

    package SystemRequirements {
        // TODO 2: Define <'SR-2'> OverloadProtection. It specialises UR-2,
        //         redefines the subject as Design::ApiGateway and contains
        //         SR-2.1 and SR-2.2.
        //
        // TODO 3: Use the UpperLimit template to define:
        //         <'SR-2.1'> RateLimit: at most 200 requests per second per client.
        //         <'SR-2.2'> UpstreamTimeout: an upstream timeout of at most 60 s.
    }

    package Verification {
        // TODO 5: Define <'VC-2'> RateLimitTest that verifies SR-2.1 and
        //         returns a VerdictKind. Import VerificationCases::*.
    }
}
